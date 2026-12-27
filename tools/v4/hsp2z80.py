#!/usr/bin/env python3
"""hsp2z80: compile the machine-generated FIX23 stage code (C subset produced from the
original HSP: statics, if/else, switch, calls, 16-bit arithmetic) into pasmo Z80 assembly
for the v4 stage modules.

usage: hsp2z80.py STAGE OUT.asm
The generated code keeps the original label_* names (prefix h<stage>_) and calls the v4
page-1 primitives (es_*, spawn349, poke, off346 ...). Arithmetic is 16-bit like the
original values; comparisons of (expr * const) against a constant are rewritten exactly.
"""
import re, subprocess, sys
from pathlib import Path
from pycparser import c_parser, c_ast

ROOT = Path(__file__).resolve().parents[2]
FIX = ROOT / 'reference' / 'fix23_src'

PRE = """typedef short s16; typedef unsigned short u16; typedef int s32; typedef unsigned int u32;
typedef unsigned char u8; typedef signed char s8; typedef int bool;
#define TRUE 1
#define FALSE 0
"""

# C global -> v4 RAM symbol
GLOBALS = {n: 'v_' + n for n in (
    'scroll_col scroll_sub scroll_speed pl_x pl_y pl_state boss_mode boss_timer boss_death_t boss_pat boss_pat_t '
    'anim8 anim16 stage stage_clear script_end fx_timer music_fade water_y loop_off map_anim8 map_anim16 '
    'reverse_scroll stone_popup lives score stage6_timer background_offset stones_glow').split()}
ARRAYS = {'en_state': 'en_state', 'en_type': 'en_type', 'en_hp': 'en_hp', 'en_param': 'en_param', 'en_score': 'en_score',
          'star_x': 'v_star_x'}
IGNORED_CALLS = {'se', 'se_vol', 'AUD_stopMusic', 'AUD_playMusic', 'AUD_setMusicVolume', 'AUD_stopAll'}


class Gen:
    def __init__(self, stage, prefix):
        self.st = stage; self.p = prefix
        self.out = []; self.data = []; self.n = 0
        self.vars = {}            # C static -> asm symbol
        self.consts = {}          # static const arrays -> label
        self.funcs = set()
        self.adir_used = set()
        self.extra_vars = set()
        self.need = set()

    def lab(self, k='l'):
        self.n += 1
        return f'{self.p}{k}{self.n}'

    def emit(self, s):
        self.out.append(s)

    def sym(self, name):
        if name in GLOBALS: return GLOBALS[name]
        if name in self.vars: return self.vars[name]
        raise KeyError(name)

    # ---------------------------------------------------------------- expressions -> HL
    def const(self, node):
        if isinstance(node, c_ast.Constant):
            v = node.value.rstrip('uUlL')
            return int(v, 0) if not v.startswith("'") else ord(v[1])
        if isinstance(node, c_ast.UnaryOp) and node.op == '-' and self.isconst(node.expr):
            return -self.const(node.expr)
        if isinstance(node, c_ast.BinaryOp) and self.isconst(node.left) and self.isconst(node.right):
            a, b = self.const(node.left), self.const(node.right)
            return {'+': a + b, '-': a - b, '*': a * b, '/': int(a / b) if b else 0, '%': a - b * int(a / b) if b else 0,
                    '<<': a << b, '>>': a >> b, '&': a & b, '|': a | b}[node.op]
        if isinstance(node, c_ast.Cast):
            return self.const(node.expr)
        raise ValueError

    def isconst(self, node):
        try:
            self.const(node); return True
        except Exception:
            return False

    def simple(self, node):
        return self.isconst(node) or (isinstance(node, c_ast.ID) and (node.name in GLOBALS or node.name in self.vars))

    def ld_simple(self, reg, node):
        if self.isconst(node): self.emit(f'        ld {reg},{self.const(node) & 0xFFFF}')
        else: self.emit(f'        ld {reg},({self.sym(node.name)})')

    def arr_idx_var(self, node):
        """en_X[var] -> (arrayname, varsym) or None"""
        if isinstance(node, c_ast.ArrayRef) and node.name.name in ARRAYS and isinstance(node.subscript, c_ast.ID):
            return node.name.name, self.sym(node.subscript.name)
        return None

    def addr(self, node):
        """lvalue address -> HL (or return ('sym', name))"""
        if isinstance(node, c_ast.ID):
            return ('sym', self.sym(node.name))
        if isinstance(node, c_ast.ArrayRef):
            base = node.name.name
            arr = ARRAYS.get(base) or self.vars.get(base)
            if arr is None: raise KeyError(base)
            if self.isconst(node.subscript):
                return ('sym', f'{arr}+{2 * self.const(node.subscript)}')
            if base in ARRAYS and isinstance(node.subscript, c_ast.ID):
                self.emit(f'        ld hl,({self.sym(node.subscript.name)})'); self.emit(f'        call ada_{base}'); self.need.add(base)
                return ('hl', None)
            self.expr(node.subscript)
            self.emit('        add hl,hl')
            self.emit(f'        ld de,{arr}')
            self.emit('        add hl,de')
            return ('hl', None)
        raise NotImplementedError(f'lvalue {node}')

    def load_lv(self, a):
        if a[0] == 'sym':
            self.emit(f'        ld hl,({a[1]})')
        else:
            self.emit('        ld a,(hl)'); self.emit('        inc hl'); self.emit('        ld h,(hl)'); self.emit('        ld l,a')

    def expr(self, node):
        if self.isconst(node):
            self.emit(f'        ld hl,{self.const(node) & 0xFFFF}'); return
        t = type(node)
        if t is c_ast.ID:
            self.emit(f'        ld hl,({self.sym(node.name)})'); return
        if t is c_ast.ArrayRef:
            base = node.name.name
            if base in self.consts:
                lab = self.consts[base]
                self.expr(node.subscript)
                self.emit('        add hl,hl'); self.emit(f'        ld de,{lab}'); self.emit('        add hl,de')
                self.emit('        ld a,(hl)'); self.emit('        inc hl'); self.emit('        ld h,(hl)'); self.emit('        ld l,a')
                return
            if base in ('hebi_x', 'hebi_y'):
                self.expr(node.subscript)
                self.emit(f'        call far_{base}'); return
            av = self.arr_idx_var(node)
            if av:
                self.emit(f'        ld hl,({av[1]})'); self.emit(f'        call lda_{av[0]}'); self.need.add(av[0]); return
            a = self.addr(node); self.load_lv(a); return
        if t is c_ast.Cast:
            self.expr(node.expr); return
        if t is c_ast.UnaryOp:
            if node.op in ('p++', 'p--', '++', '--'):
                self.incdec(node.expr, 1 if '+' in node.op else -1)
                if node.op.startswith('p'):
                    self.emit(f'        {"dec" if "+" in node.op else "inc"} hl')
                return
            if node.op == '-':
                self.expr(node.expr); self.emit('        call neg_hl'); return
            if node.op == '!':
                self.expr(node.expr); lt = self.lab()
                self.emit('        ld a,h'); self.emit('        or l'); self.emit('        ld hl,0')
                self.emit(f'        jp nz,{lt}'); self.emit('        inc l'); self.emit(f'{lt}:'); return
            raise NotImplementedError(node.op)
        if t is c_ast.BinaryOp:
            if node.op in ('<', '<=', '>', '>=', '==', '!=', '&&', '||'):
                lf, le = self.lab(), self.lab()
                self.cond(node, lf)
                self.emit('        ld hl,1'); self.emit(f'        jp {le}')
                self.emit(f'{lf}:'); self.emit('        ld hl,0'); self.emit(f'{le}:'); return
            if self.isconst(node.right):
                self.expr(node.left); k = self.const(node.right)
                self.binop_k(node.op, k); return
            self.expr(node.right); self.emit('        push hl')
            self.expr(node.left); self.emit('        pop de')
            self.binop(node.op); return
        if t is c_ast.FuncCall:
            self.call(node, want=True); return
        if t is c_ast.Assignment:
            self.assign(node); return
        if t is c_ast.TernaryOp:
            lf, le = self.lab(), self.lab()
            self.cond(node.cond, lf); self.expr(node.iftrue); self.emit(f'        jp {le}')
            self.emit(f'{lf}:'); self.expr(node.iffalse); self.emit(f'{le}:'); return
        if t is c_ast.StructRef and isinstance(node.name, c_ast.ArrayRef) and node.name.name.name == 'es':
            off = {'chr': 20, 'flag': 22, 'type': 24}[node.field.name]
            self.expr(node.name.subscript); self.emit('        call es_ptr')
            self.emit(f'        ld l,(ix+{off})'); self.emit(f'        ld h,(ix+{off + 1})'); return
        raise NotImplementedError(f'expr {t.__name__}')

    def binop_k(self, op, k):
        if op == '+':
            if k == 1: self.emit('        inc hl')
            elif k == 2: self.emit('        inc hl'); self.emit('        inc hl')
            elif k == -1: self.emit('        dec hl')
            else: self.emit(f'        ld de,{k & 0xFFFF}'); self.emit('        add hl,de')
            return
        if op == '-':
            self.binop_k('+', -k); return
        self.emit(f'        ld de,{k & 0xFFFF}'); self.binop(op)

    def binop(self, op):
        if op == '+': self.emit('        add hl,de')
        elif op == '-': self.emit('        or a'); self.emit('        sbc hl,de')
        elif op == '*': self.emit('        call mul16s')
        elif op == '/': self.emit('        call div16s')
        elif op == '%': self.emit('        call mod16s')
        elif op in ('&', '|', '^'):
            ins = {'&': 'and', '|': 'or', '^': 'xor'}[op]
            self.emit('        ld a,l'); self.emit(f'        {ins} e'); self.emit('        ld l,a')
            self.emit('        ld a,h'); self.emit(f'        {ins} d'); self.emit('        ld h,a')
        else: raise NotImplementedError(op)

    def incdec(self, lv, d):
        a = self.addr(lv)
        if a[0] == 'sym':
            self.emit(f'        ld hl,({a[1]})'); self.emit(f'        {"inc" if d > 0 else "dec"} hl'); self.emit(f'        ld ({a[1]}),hl')
        else:
            self.emit(f'        call {"incw" if d > 0 else "decw"}'); self.need.add('incdec')
            return
            self.emit('        push hl'); self.load_lv(a); self.emit(f'        {"inc" if d > 0 else "dec"} hl')
            self.emit('        ex de,hl'); self.emit('        pop hl'); self.emit('        ld (hl),e'); self.emit('        inc hl'); self.emit('        ld (hl),d')
            self.emit('        ex de,hl')

    def assign(self, node):
        op = node.op
        lv = node.lvalue
        if op == '=':
            simple = isinstance(lv, c_ast.ID) or (isinstance(lv, c_ast.ArrayRef) and self.isconst(lv.subscript))
            if simple:
                self.expr(node.rvalue); a = self.addr(lv); self.emit(f'        ld ({a[1]}),hl'); return
            if self.isconst(node.rvalue):
                a = self.addr(lv); k = self.const(node.rvalue) & 0xFFFF
                self.emit(f'        ld (hl),{k & 255}'); self.emit('        inc hl'); self.emit(f'        ld (hl),{k >> 8}')
                return
            self.expr(node.rvalue); self.emit('        push hl')
            a = self.addr(lv)
            self.emit('        pop de'); self.emit('        ld (hl),e'); self.emit('        inc hl'); self.emit('        ld (hl),d'); self.emit('        ex de,hl')
            return
        bop = op[:-1]
        fake = c_ast.Assignment('=', lv, c_ast.BinaryOp(bop, lv, node.rvalue))
        self.assign(fake)

    # ---------------------------------------------------------------- conditions: jump to F when false
    def cmp_mul_rewrite(self, node):
        """(e * c) OP K  with c > 0 constants -> e OP' K' (exact integer rewrite)"""
        l, r, op = node.left, node.right, node.op
        flip = {'<': '>', '<=': '>=', '>': '<', '>=': '<=', '==': '==', '!=': '!='}
        if isinstance(r, c_ast.BinaryOp) and r.op == '*' and self.isconst(l):
            l, r, op = r, l, flip[op]
        if not (isinstance(l, c_ast.BinaryOp) and l.op == '*' and self.isconst(r)): return None
        if self.isconst(l.right): e, c = l.left, self.const(l.right)
        elif self.isconst(l.left): e, c = l.right, self.const(l.left)
        else: return None
        K = self.const(r)
        if c <= 0: return None
        import math
        if op == '<': return c_ast.BinaryOp('<', e, c_ast.Constant('int', str(math.ceil(K / c))))
        if op == '>=': return c_ast.BinaryOp('>=', e, c_ast.Constant('int', str(math.ceil(K / c))))
        if op == '<=': return c_ast.BinaryOp('<=', e, c_ast.Constant('int', str(math.floor(K / c))))
        if op == '>': return c_ast.BinaryOp('>', e, c_ast.Constant('int', str(math.floor(K / c))))
        if op in ('==', '!='):
            if K % c: return c_ast.Constant('int', '0' if op == '==' else '1')
            return c_ast.BinaryOp(op, e, c_ast.Constant('int', str(K // c)))
        return None

    def cond(self, node, F):
        if self.isconst(node):
            if not self.const(node): self.emit(f'        jp {F}')
            return
        if isinstance(node, c_ast.BinaryOp):
            if node.op == '&&':
                self.cond(node.left, F); self.cond(node.right, F); return
            if node.op == '||':
                T = self.lab('t'); F2 = self.lab()
                self.cond(node.left, F2); self.emit(f'        jp {T}')
                self.emit(f'{F2}:'); self.cond(node.right, F); self.emit(f'{T}:'); return
            if node.op in ('<', '<=', '>', '>=', '==', '!='):
                rw = self.cmp_mul_rewrite(node)
                if rw is not None:
                    self.cond(rw, F); return
                op, l, r = node.op, node.left, node.right
                if op in ('<=', '>') and self.isconst(r) and self.const(r) < 32767:
                    r = c_ast.Constant('int', str(self.const(r) + 1)); op = '<' if op == '<=' else '>='
                if op in ('<=', '>'):          # a <= b  <=>  !(b < a)
                    l, r = r, l; op = {'<=': '>=', '>': '<'}[op]
                if self.isconst(r):
                    self.expr(l); self.emit(f'        ld de,{self.const(r) & 0xFFFF}')
                else:
                    self.expr(r); self.emit('        push hl'); self.expr(l); self.emit('        pop de')
                if op in ('==', '!='):
                    self.emit('        or a'); self.emit('        sbc hl,de')
                    self.emit(f'        jp {"nz" if op == "==" else "z"},{F}'); return
                self.emit('        call scmp')
                self.emit(f'        jp {"nc" if op == "<" else "c"},{F}'); return
        if isinstance(node, c_ast.UnaryOp) and node.op == '!':
            T = self.lab('t')
            self.cond(node.expr, T); self.emit(f'        jp {F}'); self.emit(f'{T}:'); return
        self.expr(node); self.emit('        ld a,h'); self.emit('        or l'); self.emit(f'        jp z,{F}')

    # ---------------------------------------------------------------- calls
    def args(self, node):
        return node.args.exprs if node.args else []

    def to_ram(self, e, sym):
        self.expr(e); self.emit(f'        ld ({sym}),hl')

    def es_ix(self, e):
        if self.isconst(e):
            n = self.const(e)
            phys = n if n < 140 else 140 + n - 300
            self.emit(f'        ld ix,ES_BASE+{phys}*32')
        else:
            self.expr(e); self.emit('        call es_ptr')

    def call(self, node, want=False):
        name = node.name.name; a = self.args(node)
        if name in IGNORED_CALLS: return
        if name.startswith('hsp') and '_label_' in name:
            self.emit(f'        @CALL {self.fn(name)}'); return
        if name == 'es_set' and all(self.simple(e) for e in a[1:]):
            self.es_ix(a[0]); self.ld_simple('hl', a[1]); self.ld_simple('de', a[2]); self.ld_simple('bc', a[3])
            self.emit('        call es_set'); return
        if name in ('es_type', 'es_flag') and self.simple(a[1]):
            self.es_ix(a[0]); self.ld_simple('de', a[1]); self.emit(f'        call {name}'); return
        if name == 'es_set':
            self.to_ram(a[1], 'h_t0'); self.to_ram(a[2], 'h_t1'); self.to_ram(a[3], 'h_t2')
            self.es_ix(a[0])
            self.emit('        ld hl,(h_t0)'); self.emit('        ld de,(h_t1)'); self.emit('        ld bc,(h_t2)'); self.emit('        call es_set'); return
        if name in ('es_type', 'es_flag'):
            self.to_ram(a[1], 'h_t0'); self.es_ix(a[0]); self.emit('        ld de,(h_t0)'); self.emit(f'        call {name}'); return
        if name == 'es_gravity':
            self.to_ram(a[1], 'h_t0'); self.es_ix(a[0]); self.emit('        ld de,(h_t0)'); self.emit('        call es_gravity'); return
        if name == 'es_kill':
            self.es_ix(a[0]); self.emit('        call es_kill'); return
        if name in ('es_getx', 'es_gety'):
            self.es_ix(a[0]); self.emit(f'        call {name}'); return
        if name == 'es_adir' and not self.isconst(a[2]):
            self.to_ram(a[1], 'h_t0'); self.to_ram(a[2], 'h_t1'); self.es_ix(a[0])
            self.emit('        ld a,(h_t0)'); self.emit('        ld hl,(h_t1)'); self.emit('        call es_adirv'); return
        if name == 'es_adir':
            vel = self.const(a[2]); self.adir_used.add(vel)
            self.to_ram(a[1], 'h_t0'); self.es_ix(a[0])
            self.emit('        ld a,(h_t0)'); self.emit(f'        ld hl,adir_{vel}'); self.emit('        call es_adir'); return
        if name == 'es_aim' and not self.isconst(a[3]):
            self.to_ram(a[1], 'h_t0'); self.to_ram(a[2], 'h_t1'); self.expr(a[3]); self.emit('        call aimk_set')
            self.es_ix(a[0]); self.emit('        ld hl,(h_t0)'); self.emit('        ld de,(h_t1)'); self.emit('        call es_aim'); return
        if name == 'es_aim':
            vel = self.const(a[3]); assert vel % 100 == 0
            self.to_ram(a[1], 'h_t0'); self.to_ram(a[2], 'h_t1'); self.es_ix(a[0])
            self.emit('        ld hl,0'); self.emit('        ld (aim_k),hl'); self.emit(f'        ld hl,{vel // 100}'); self.emit('        ld (aim_k+2),hl')
            self.emit('        ld hl,(h_t0)'); self.emit('        ld de,(h_t1)'); self.emit('        call es_aim'); return
        if name == 'es_new':
            self.expr(a[0]); self.emit('        call es_new'); return
        if name == 'es_find':
            self.to_ram(a[0], 'h_t0'); self.expr(a[1]); self.emit('        ld de,(h_t0)'); self.emit('        call es_find'); return
        if name in ('off346', 'off347', 'off348'):
            self.to_ram(a[2], 'v_cur_x'); self.to_ram(a[3], 'v_cur_y'); self.to_ram(a[1], 'v_cur_i')
            self.es_ix(a[0]); self.emit(f'        call {name}'); self.emit('        ld hl,0'); self.emit('        rl l'); return
        if name == 'spawn349':
            for e, s in zip(a, ('sp_id', 'sp_x', 'sp_y', 'sp_sc', 'sp_hp', 'sp_param')):
                if self.simple(e): self.ld_simple('hl', e); self.emit(f'        ld ({s}),hl')
                else: self.to_ram(e, s)
            self.emit('        call spawn349'); return
        if name == 'random':
            self.emit('        call hsp_rand'); return
        if name in ('switch605', 'switch606'):
            self.emit(f'        call {name}'); return
        if name == 'add_copy':
            self.to_ram(a[0], 'h_t0'); self.to_ram(a[2], 'h_t1'); self.expr(a[1])
            self.emit('        ld bc,(h_t0)'); self.emit('        ld de,(h_t1)'); self.emit('        call add_copy'); return
        if name == 'view_attr':
            self.to_ram(a[1], 'h_t0'); self.expr(a[0]); self.emit('        ld de,(h_t0)'); self.emit('        call view_attr')
            self.emit('        ld l,a'); self.emit('        ld h,0'); return
        if name == 'poke':
            self.to_ram(a[1], 'h_t0'); self.to_ram(a[2], 'h_t1'); self.expr(a[0])
            self.emit('        ld de,(h_t0)'); self.emit('        ld bc,(h_t1)'); self.emit('        call poke'); return
        if name.endswith('_poke_text') and not self.isconst(a[0]):
            self.to_ram(a[1], 'h_t1'); self.expr(a[0]); self.emit('        ld bc,(h_t1)'); self.emit('        call h_poke_text'); return
        if name.endswith('_poke_text'):
            off = self.const(a[0]) & 0xFFFF; col, row = off // 89, (off % 89) // 4
            self.to_ram(a[1], 'h_t1'); self.emit(f'        ld hl,{col}'); self.emit(f'        ld de,{row}')
            self.emit('        ld bc,(h_t1)'); self.emit('        call poke'); return
        if name == 'bullet352':
            self.to_ram(a[0], 'v_cur_x'); self.to_ram(a[1], 'v_cur_y'); self.to_ram(a[2], 'h_t0'); self.to_ram(a[3], 'h_t1')
            self.emit('        ld bc,(h_t0)'); self.emit('        ld de,(h_t1)'); self.emit('        call bullet352'); return
        if name.endswith('_bullet'):
            for e, s in zip(a, ('h_t2', 'h_t0', 'h_t1', 'h_t3', 'h_t4')): self.to_ram(e, s)
            self.emit(f'        ld a,{self.const(a[4]) // 100}'); self.emit('        call h_bullet'); return
        if name == 'tile351':
            self.to_ram(a[0], 'v_cur_x'); self.to_ram(a[1], 'v_cur_y'); self.to_ram(a[2], 'h_t0'); self.expr(a[3])
            self.emit('        ex de,hl'); self.emit('        ld bc,(h_t0)'); self.emit('        call tile351')
            self.emit('        ld l,a'); self.emit('        ld h,0'); return
        raise NotImplementedError(f'call {name}')

    def fn(self, name):
        return self.p + name.split('_label_')[1] if '_label_' in name else self.p + name

    # ---------------------------------------------------------------- statements
    def stmt(self, node, ret_label):
        t = type(node)
        if t is c_ast.Compound:
            for s in node.block_items or []: self.stmt(s, ret_label)
        elif t is c_ast.If:
            F = self.lab()
            self.cond(node.cond, F)
            self.stmt(node.iftrue, ret_label)
            if node.iffalse:
                E = self.lab(); self.emit(f'        jp {E}'); self.emit(f'{F}:')
                self.stmt(node.iffalse, ret_label); self.emit(f'{E}:')
            else:
                self.emit(f'{F}:')
        elif t is c_ast.Return:
            if node.expr is not None:
                if isinstance(node.expr, c_ast.FuncCall): self.call(node.expr)
                else: self.expr(node.expr)
            self.emit('        ret')
        elif t is c_ast.FuncCall:
            self.call(node)
        elif t is c_ast.Assignment:
            self.assign(node)
        elif t is c_ast.UnaryOp:
            self.incdec(node.expr, 1 if '+' in node.op else -1)
        elif t is c_ast.Switch:
            self.switch(node, ret_label)
        elif t is c_ast.EmptyStatement:
            pass
        elif t is c_ast.For:
            if node.init is not None:
                if isinstance(node.init, c_ast.DeclList):
                    for d in node.init.decls: self.local_decl(d)
                else: self.stmt(node.init, ret_label)
            top, end = self.lab('f'), self.lab('e')
            self.emit(f'{top}:')
            if node.cond is not None: self.cond(node.cond, end)
            old = getattr(self, 'brk', None); self.brk = end
            self.stmt(node.stmt, ret_label)
            self.brk = old
            if node.next is not None: self.stmt(node.next, ret_label)
            self.emit(f'        jp {top}'); self.emit(f'{end}:')
        elif t is c_ast.Break:
            self.emit(f'        jp {self.brk}')
        elif t is c_ast.Cast:
            if isinstance(node.expr, c_ast.FuncCall): self.call(node.expr)
            elif not isinstance(node.expr, (c_ast.ID, c_ast.Constant)): self.expr(node.expr)
        elif t is c_ast.Decl:
            self.local_decl(node)
        else:
            raise NotImplementedError(f'stmt {t.__name__}')

    def switch(self, node, ret_label):
        end = self.lab('e')
        self.expr(node.cond); self.emit('        ld (h_sw),hl')
        cases = []
        for item in node.stmt.block_items:
            if isinstance(item, (c_ast.Case, c_ast.Default)):
                cases.append([item, []])
            else:
                cases[-1][1].append(item)
        labels = [self.lab('c') for _ in cases]
        default = None
        for (c, _), L in zip(cases, labels):
            if isinstance(c, c_ast.Default): default = L
        vals = [(self.const(c.expr) & 0xFFFF, L) for (c, _), L in zip(cases, labels) if not isinstance(c, c_ast.Default)]
        if len(vals) >= 5 and len(vals) < 256:
            tb = self.lab('w')
            self.emit('        ld hl,(h_sw)'); self.emit(f'        ld de,{tb}'); self.emit('        jp sw_jump')
            self.emit(f'; swtab {",".join([L for _, L in vals] + [default or end])}')
            self.emit(f'{tb}:'); self.emit(f'        db {len(vals)}')
            for v, L in vals: self.emit(f'        dw {v},{L}')
            self.emit(f'        dw {default or end}')
        else:
            for v, L in vals:
                self.emit('        ld hl,(h_sw)'); self.emit(f'        ld de,{v}')
                self.emit('        or a'); self.emit('        sbc hl,de'); self.emit(f'        jp z,{L}')
            self.emit(f'        jp {default or end}')
        self.brk = end
        for (c, body), L in zip(cases, labels):
            self.emit(f'{L}:')
            stmts = list(c.stmts or []) + body
            for s in stmts:
                if isinstance(s, c_ast.Break): self.emit(f'        jp {end}')
                else: self.stmt(s, ret_label)
        self.emit(f'{end}:')

    def local_decl(self, d):
        # locals live in static RAM (the generated code is never re-entered)
        self.vars[d.name] = f'{self.p}loc_{d.name}'
        self.extra_vars.add(self.vars[d.name])
        if d.init is not None:
            self.assign(c_ast.Assignment('=', c_ast.ID(d.name), d.init))

    def func(self, f):
        name = f.decl.name
        saved = dict(self.vars)
        self.cur_start = len(self.out)
        self.emit(f'{self.fn(name)}:')
        params = f.decl.type.args.params if f.decl.type.args else []
        params = [q for q in params if getattr(q, 'name', None)]
        for k, q in enumerate(params):
            sym = f'{self.p}a{k}_{q.name}'
            self.vars[q.name] = sym
            self.extra_vars.add(sym)
        if params:
            assert len(params) == 1, name
            self.emit(f'        ld ({self.vars[params[0].name]}),hl     ; argument in HL')
        self.stmt(f.body, None)
        self.emit('        ret')
        self.vars = saved


ENTRY = {3: ['scroll055', 'events587', 'stage3_enemy', 'stage3_reset'],
         4: ['scroll056', 'events588', 'stage4_enemy', 'stage4_reset'],
         56: ['scroll057', 'scroll058', 'events589', 'events590', 'background_tick', 'stage56_enemy', 'stage56_reset']}
BUDGET_A = {3: 6300, 4: 5000, 56: 5000}
BUDGET_X = 12300


IX_SAFE = {'es_set', 'es_type', 'es_flag', 'es_kill', 'es_getx', 'es_gety', 'scmp', 'mul16s', 'div16s', 'mod16s',
           'udiv16', 'hsp_rand', 'view_attr', 'incw', 'decw', 'h_poke_text', 'far_hebi_x', 'far_hebi_y'}


IX_ENTRY = {'h3_stage3_enemy:': 'h3_a0_i+100', 'h4_stage4_enemy:': 'h4_a0_i+100', 'h56_stage56_enemy:': 'h56_a0_i+100'}   # s3_enemy calls it right after enemy_load (IX = record cur_i+100)


def simplepeep(lines):
    """store/load elimination; signed compare with a constant inlined (only carry is used after scmp)"""
    import re
    out = []
    for ln in lines:
        t = ln.strip()
        if out:
            p = out[-1].strip()
            m = re.match(r'ld \((\w+)\),hl$', p)
            if m and t == f'ld hl,({m.group(1)})':
                continue
            m = re.match(r'ld de,(\d+)$', p)
            if m and t == 'call scmp':
                k = int(m.group(1)) & 0xFFFF
                simplepeep.n += 1; q = f'{simplepeep.pfx}q{simplepeep.n}'
                out[-1] = '        ld a,h'
                out += ['        xor 128', f'        cp {((k >> 8) ^ 0x80) & 255}', f'        jp nz,{q}', '        ld a,l', f'        cp {k & 255}', f'{q}:']
                continue
        out.append(ln)
    return out


simplepeep.n = 0
simplepeep.pfx = 'h_'


def ixpeep(lines, external=()):
    """drop 'call es_ptr' when IX already points at the record of the same value.
    Symbolic HL tracking inside straight-line code + dataflow of the IX key across jumps and calls (fixed point)."""
    import re
    labels = {}; srcs = {}
    for i, ln in enumerate(lines):
        t = ln.strip()
        if t.endswith(':') and not t.startswith(';'): labels[t[:-1]] = i
    ext = set(external) | {k[:-1] for k in IX_ENTRY}
    intab = False
    for i, ln in enumerate(lines):
        t = ln.strip()
        m = re.match(r'(jp|call) (?:\w+,)?(\w+)$', t)
        if t.startswith('; swtab '):
            for L in t[8:].split(','): srcs.setdefault(L, set()).add(i)
            intab = True; continue
        if intab and (t.startswith('db ') or t.startswith('dw ') or t.endswith(':')): continue
        intab = False
        if m and m.group(2) in labels:
            srcs.setdefault(m.group(2), set()).add(i)
        else:
            for w in re.findall(r'\b(h\d_\w+)', t):
                if w in labels and not t.endswith(':'): ext.add(w)
    E = frozenset()
    def run(prev, emit):
        new = {}; out = []; cur = E; hl = de = None; alias = {}; fall = True
        def canon(e):
            v, _, k = e.partition('+'); v = alias.get(v, v)
            if not k: return v
            if '+' in v:
                v0, _, k0 = v.partition('+'); return f'{v0}+{int(k0) + int(k)}'
            return f'{v}+{k}'
        def kill(var):
            nonlocal cur
            for k in [k for k, v in alias.items() if k == var or v.split('+')[0] == var]: del alias[k]
            cur = frozenset(e for e in cur if e.split('+')[0] != var)
        def state():
            return cur | frozenset(v for v, a in alias.items() if a in cur)
        pending = None; swst = E
        for i, ln in enumerate(lines):
            t = ln.strip()
            if t.startswith('; swtab '):
                for L in t[8:].split(','): new[(L, i)] = swst
                out.append(ln); continue
            if not t or t.startswith(';'):
                out.append(ln); continue
            if t.endswith(':'):
                L = t[:-1]; ins = []
                if fall: ins.append(state())
                if L in ext: ins.append(E)
                for sidx in srcs.get(L, ()):
                    ins.append(new.get((L, sidx), prev.get((L, sidx), E)))
                cur = frozenset.intersection(*ins) if ins else E
                pending = IX_ENTRY.get(t)
                hl = de = None; alias = {}; fall = True
                out.append(ln); continue
            if pending and re.match(r'ld \(h\d_a0_i\),hl', t):
                out.append(ln); cur = frozenset([pending]); pending = None; continue
            pending = None
            m = re.match(r'ld hl,\((\w+)\)$', t)
            if m:
                hl = canon(m.group(1)); out.append(ln); continue
            m = re.match(r'ld de,(\d+)$', t)
            if m:
                de = int(m.group(1)); out.append(ln); continue
            if t == 'add hl,de':
                hl = canon(f'{hl}+{de}') if hl is not None and de is not None and '+' not in hl else None
                out.append(ln); continue
            if t == 'call es_ptr':
                if hl is not None and hl in state(): continue
                cur = frozenset([hl]) if hl is not None else E
                out.append(ln); continue
            m = re.match(r'ld \((\w+)\),hl$', t)
            if m:
                v = m.group(1); kill(v)
                if hl is not None and hl.split('+')[0] != v: alias[v] = hl
                out.append(ln); continue
            m = re.match(r'ld \((\w+)\),', t)
            if m:
                kill(m.group(1)); out.append(ln); continue
            m = re.match(r'(jp|call) (?:(\w+),)?(\w+)$', t)
            if m:
                op, cc, tgt = m.groups()
                if tgt == 'sw_jump': swst = state()
                if tgt in labels: new[(tgt, i)] = state()
                if op == 'jp':
                    if cc is None: fall = False
                else:
                    if not (tgt in IX_SAFE or tgt.startswith('lda_') or tgt.startswith('ada_')):
                        cur = E; alias = {}
                    hl = de = None
                out.append(ln); continue
            if t == 'ret' or t.startswith('jp (') or t == 'reti':
                fall = False; out.append(ln); continue
            if 'ix' in t: cur = E
            first = t.split(',')[0]
            if 'hl' in first or t.startswith('ex') or t.startswith('pop hl'): hl = None
            if 'de' in first or t.startswith('ex'): de = None
            out.append(ln)
        return new, out
    prev = {}
    for _ in range(30):
        new, out = run(prev, False)
        if new == prev: return out
        prev = new
    print('ixpeep: no fixed point, left unchanged'); return lines


def est_size(code):
    n = 0
    for ln in code:
        t = ln.strip()
        if not t or t.endswith(':') or t.startswith(';'): continue
        op = t.split()[0]
        if op in ('ld',):
            n += 4 if '(' in t and ('hl' not in t.split(',')[0] or 'ix' in t) else 3
        elif op in ('call', 'jp'): n += 3
        elif op == '@CALL': n += 6
        elif op in ('add', 'or', 'and', 'xor', 'inc', 'dec', 'ret', 'push', 'pop', 'ex', 'sbc', 'adc', 'sub'): n += 1 if 'sbc' not in op else 2
        else: n += 2
    return n


def preprocess(stage):
    if stage == 3:
        bridge = (FIX / 'gameplay' / 'stage3_bridge.inc').read_text()
        orig = (FIX / 'gameplay' / 'stage3_original.inc').read_text()
        hebi = (FIX / 'gen' / 'stage3_hebi.h').read_text()
        hebi = re.sub(r'static const s16 hebi_[xy]\[\]=\{.*?\};', '', hebi, flags=re.S)
        bridge = bridge.replace('#include "gen/stage3_hebi.h"', hebi).replace('#include "stage3_original.inc"', orig)
        src = PRE + bridge
    elif stage == 4:
        bridge = (FIX / 'gameplay' / 'stage4_bridge.inc').read_text()
        orig = (FIX / 'gameplay' / 'stage4_original.inc').read_text()
        src = PRE + bridge.replace('#include "stage4_original.inc"', orig)
    elif stage == 56:
        bridge = (FIX / 'gameplay' / 'stage56_bridge.inc').read_text()
        orig = (FIX / 'gameplay' / 'stage56_original.inc').read_text()
        src = PRE + 'static const u8 star_fast[21] = {0,1,0,0,1,1,0,1,0,0,1,0,1,1,0,0,1,0,1,0,1};\n' + bridge.replace('#include "stage56_original.inc"', orig)
    else:
        raise SystemExit('stage not supported yet')
    src = re.sub(r'static volatile u16 dbg_\w+(\[\d+\])?;', '', src)
    src = re.sub(r'\bdbg_\w+[^;]*;', ';', src)
    r = subprocess.run(['gcc', '-E', '-P', '-x', 'c', '-'], input=src, capture_output=True, text=True)
    if r.returncode: sys.exit(r.stderr)
    return r.stdout


def compile_stage(stage, out):
    src = preprocess(stage)
    ast = c_parser.CParser().parse(src)
    g = Gen(stage, f'h{stage}_')
    skip = {'off346', 'off347', 'off348', 'stage3_poke_text', 'stage3_bullet', 'stage4_poke_text', 'stage56_poke_text'}
    for ext in ast.ext:
        if isinstance(ext, c_ast.Decl) and not isinstance(ext.type, c_ast.FuncDecl):
            nm = ext.name
            if isinstance(ext.type, c_ast.ArrayDecl) and ext.init is not None:
                lab = f'{g.p}t_{nm}'; g.consts[nm] = lab
                vals = [g.const(e) & 0xFFFF for e in ext.init.exprs]
                g.data.append(f'{lab}: dw ' + ','.join(map(str, vals)))
            else:
                g.vars[nm] = f'{g.p}v_{nm}'
    for ext in ast.ext:
        if isinstance(ext, c_ast.FuncDef) and ext.decl.name not in skip:
            g.funcs.add(ext.decl.name)
    chunks = []
    for ext in ast.ext:
        if isinstance(ext, c_ast.FuncDef) and ext.decl.name not in skip:
            g.func(ext)
            chunks.append((g.fn(ext.decl.name), g.out[g.cur_start:]))
    g.chunks = chunks
    hdr = [f'; generated by tools/v4/hsp2z80.py from FIX23 stage {stage} (do not edit)']
    # RAM: compiler temporaries + stage statics at 0xDF80..0xDFFF
    ram = ['h_t0', 'h_t1', 'h_t2', 'h_t3', 'h_t4', 'h_sw'] + sorted(set(g.vars.values()) | g.extra_vars)
    assert len(ram) * 2 <= 128, len(ram)
    varinc = hdr + [f'{v} equ 0x{0xDF80 + 2 * k:04X}' for k, v in enumerate(ram)]
    (out.parent / f'h{stage}_vars.inc').write_text('\n'.join(varinc) + '\n')
    # bank split: entry points (called from the module) stay in bank A, the rest is packed in source order
    entries = {g.fn(n) for n in ENTRY[stage]}
    sizes = {name: est_size(code) for name, code in g.chunks}
    LET = 'ABCDEFGH'
    bank_of = {}; used = {'A': 0}
    for name, code in g.chunks:
        if name in entries: bank_of[name] = 'A'; used['A'] += sizes[name]
    cur = 'A'
    for name, code in g.chunks:
        if name in bank_of: continue
        while used[cur] + sizes[name] > (BUDGET_A[stage] if cur == 'A' else BUDGET_X):
            cur = LET[LET.index(cur) + 1]; used.setdefault(cur, 0)
        bank_of[name] = cur; used[cur] += sizes[name]
    banks = [k for k in LET if k in used]
    xs = {k: [] for k in banks}     # per bank: functions called from other banks (fixed jump table)
    def render(bank):
        L = []
        for name, code in g.chunks:
            if bank_of[name] != bank: continue
            for ln in code:
                if ln.strip().startswith('@CALL '):
                    tgt = ln.split()[1]
                    tb = bank_of.get(tgt, bank)
                    if tb == bank: L.append(f'        call {tgt}')
                    else:
                        if tgt not in xs[tb]: xs[tb].append(tgt)
                        L += ['        call farcall', f'        db BANK_CODE{tb}', f'        dw FAR{tb}_{tgt}']
                else:
                    L.append(ln)
        return L
    def helpers():
        H = []
        for arr in sorted(g.need - {'incdec'}):
            base = ARRAYS[arr]
            H += [f'ada_{arr}:', '        add hl,hl', f'        ld de,{base}', '        add hl,de', '        ret',
                  f'lda_{arr}:', f'        call ada_{arr}', '        ld a,(hl)', '        inc hl', '        ld h,(hl)', '        ld l,a', '        ret']
        if 'incdec' in g.need:
            H += ['incw:', '        ld e,(hl)', '        inc hl', '        ld d,(hl)', '        inc de', '        ld (hl),d', '        dec hl', '        ld (hl),e', '        ex de,hl', '        ret',
                  'decw:', '        ld e,(hl)', '        inc hl', '        ld d,(hl)', '        dec de', '        ld (hl),d', '        dec hl', '        ld (hl),e', '        ex de,hl', '        ret']
        return H
    simplepeep.pfx = g.p
    rend = {k: simplepeep(render(k)) for k in banks}
    farext = set(n for k in banks for n in xs[k]) | entries
    far = []
    for k in banks:
        base = 'STG_JT+36' if k == 'A' else 'STG_JT'
        far += [f'FAR{k}_{n} equ {base}+{3 * i}' for i, n in enumerate(xs[k])]
        (out.parent / f'h{stage}_tab{k.lower()}.asm').write_text('\n'.join(hdr + [f'        jp {n}' for n in xs[k]]) + '\n')
        code = hdr + ixpeep(rend[k], farext) + g.data + helpers()
        fn = out if k == 'A' else out.parent / f'{out.stem}_{k.lower()}.asm'
        fn.write_text('\n'.join(code) + '\n')
        if k != 'A':
            (out.parent / f'h{stage}_bank{k.lower()}.asm').write_text('\n'.join(hdr + [
                f'; ---- stage {stage} code bank {k} (page 2): chrdef copy, far table at STG_JT, compiled code',
                '        ds STG_JT-$,0', f'        include "gen/h{stage}_tab{k.lower()}.asm"', f'        include "s{stage}_common.asm"',
                f'        include "gen/h{stage}_far.inc"', f'        include "gen/{fn.name}"']) + '\n')
    (out.parent / f'h{stage}_far.inc').write_text('\n'.join(hdr + far) + '\n')
    (out.parent / f'h{stage}_banks.txt').write_text(''.join(banks) + '\n')
    g.split = {k: used[k] for k in banks}
    return g

if __name__ == '__main__':
    st = int(sys.argv[1]); g = compile_stage(st, Path(sys.argv[2]))
    print('split', g.split)
    print('vars', len(g.vars), 'funcs', len(g.funcs), 'lines', len(g.out), 'adir', sorted(g.adir_used))
    print(' '.join(f'{v}' for v in g.vars.values()))
