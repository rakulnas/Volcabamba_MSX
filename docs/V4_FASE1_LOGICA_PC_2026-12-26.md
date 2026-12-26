# V4 — núcleo 1:1 con el PC (Fase 1)

- `src/v4/`: lógica del original de PC (HSP) en ensamblador Z80 (pasmo): motor de sprites (es_*, 16.16, 150 registros), arrays en_*, mapa/pokes, jugador, disparos, enemigos de la Fase 1 y el Kraken.
- Oráculo: `tools/oracle/build_oracle.sh` (FIX23 compilado en host) → `out/oracle STAGE TICKS INV INMODE`.
- Comparación: `tools/v4/check_s1.sh` (5 escenarios de entrada). Resultado: idéntico tick a tick en los 5.
- `roms/V4/VOLCABAMBA_V4_LOGICTEST_S1.rom`: ROM de prueba sin vídeo (solo lógica), ASCII16.
- Pendiente: rendimiento en Z80 (~188k ciclos/tick, presupuesto ~107k), dibujado, fases 2-6.
- Herramientas: `tools/v4/{trace,diff_trace,perf,split,cost,iprof,count,dbg}_v4.py`.
