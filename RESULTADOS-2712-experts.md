# Experts en VRAM y presupuesto de adaptación

> Índice de la serie (con el método completo): [RESULTADOS.md](RESULTADOS.md).
> Anterior: [Qwen4 al día con la receta completa (geometría `q4_lite`)](RESULTADOS-2312-qwen4.md) · Siguiente: [Histórico — era 0.1.57.x (publicado hasta el 17-11)](RESULTADOS-HISTORICO.md)

## Experts en VRAM y presupuesto de adaptación (27-12, motor `0.1.93.2`)

Medidas observacionales del registro de producción y un A/B en ventana limpia; ninguna de estas
cifras es una serie publicada de banco, y la pareja A/B tiene sus muestras en la fuente, **no
publicadas aquí**.

- **Calentamiento:** desaparecido en producción — d0 **76,65 %** frente a **76,31 %** de media del
  resto (78 informes, 40,0 M lookups). Lo cerró la cadena del perfil aprendido (el serve sustituye
  la base por el perfil aprendido si encaja, `engines.py:999`, y el motor rellena el nivel entero
  desde él), no un cambio de ranking; una semilla derivada de prompts de OpenCode no aporta señal
  nueva.
- **Capacidad: zona plana** (pendiente observacional sobre 159 arranques del brazo con ≥15 informes
  y ≥200k lookups; confusores declarados: versión del motor y carga):

| nivel (runs) | acierto global h |
|---|---|
| 2.969 slots (Q6_PACKED ON) | 62–65 % |
| 3.959–3.976 (`=0`) | 75,20 % |
| 4.043–4.111 (`0.1.87.2`) | 79,40 % |
| 4.255–4.397 (`0.1.84.1`) | 73,20 % |

  Rodilla por debajo de ~3,5k slots y plana por encima de ~3,9k (16,1 % de los 24.576 pares):
  bajar `--vram-reserve-mib 1280` para ganar ~850 slots no se espera que mueva nada y esa reserva
  es el hueco de `strata-vision` → no se toca.
- **Coste de cada fallo** (21.990 ventanas del run vivo): **35,91 ms/ventana**, de los que **10,06
  ms = 28,0 %** son CPU calculando experts fuera de VRAM; reparto por layer-ventana: VRAM 22,71 ·
  CPU 4,87 · PCIe 0,92 (h por cómputo 79,7 %). Proyección **[I]** (lineal, no medición): h 85 % ⇒
  +7,9 % tok/s; h 90 % ⇒ +16,6 %.
- **A/B del presupuesto de adaptación** (`--adapt-every 1 --adapt-swaps 384` vs `every 2`/`192`,
  ventana limpia, ambos con `chunk=16384`, anillo 96, tabla 100500, 4.040 slots): acierto global
  77,25 % → 78,78 % (**+1,53 pp**), d0 69,72 % → 74,95 % (**+5,23 pp**); velocidad run2: **chat
  −2,89 % · 4K_dec −7,53 % · 16K_dec −10,40 % · 4K_prompt −1,42 % · 16K_prompt −4,52 % · agente
  −5,22 %** → no adoptar (ADR-U17, entrada en [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md)).

