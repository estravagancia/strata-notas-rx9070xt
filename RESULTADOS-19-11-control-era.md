# Serie del 19-11: control de la era y comparación de compiladores

> Índice de la serie (con el método completo): [RESULTADOS.md](RESULTADOS.md).
> Anterior: [el método (arriba)](RESULTADOS.md) · Siguiente: [Series del 22-11 al 14-12: la cadena de rebases y sus A/B](RESULTADOS-2211-1412-cadena.md)

## Serie 19-11 (IQ3_S e IQ3_XXS, contexto 94.000, sin visión): control de la era y comparación de compiladores

Cinco ejecuciones con su muestra completa en
[`benches/0.1.62.9x/muestras/`](benches/0.1.62.9x/muestras/) (motivo del corte:
[CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md)). Los dos motores son **el mismo commit** (`4a7d49cb9`:
v0.2.16 + CacheKV + IL-mmvq); lo único que cambia es el compilador — `0.1.62.90` con el
ROCm del sistema (apt 7.2.1), `0.1.62.91` con el SDK ROCm 10.3 del bundle. Chat = mediana de
los 9 requests; prefill y agente = medianas de sus pasadas.

| Ejecución | Motor | chunk prompt | chat tok/s | 4K tok/s | 16K tok/s | Qué era |
|---|---|---|---|---|---|---|
| `ctrl90-…-iq3-s` (19-11) | 0.1.62.90 | 16.384 | 81,3 | 2.469,9 | 3.476,4 | control de la era con IQ3_S |
| `p5-91b-…-iq3-s` (19-11) | **0.1.62.91** | 16.384 | **84,5** | 2.468,5 | **3.522,5** | pareja del control con el motor nuevo |
| `ctrl90-…-iq3-xxs` (19-11) | 0.1.62.90 | 16.384 | 89,2 | 2.605,7 | 3.531,2 | control con IQ3_XXS |
| `p5-91b-…-iq3-xxs` (19-11) | **0.1.62.91** | 16.384 | **92,7** | **2.650,0** | **3.577,6** | pareja del control con el motor nuevo |
| `p5-91-…-iq3-s` (19-11) | 0.1.62.91 | 8.192 | 82,6 | 2.469,9 | 3.245,8 | primera pasada del brazo nuevo; **no comparable** con las de arriba (chunk distinto) |

Lecturas honestas:

- **.91 contra .90 (misma suite y chunk)**: en chat el `.91` gana en los dos modelos
  (+3,9 % IQ3_S, +3,9 % IQ3_XXS) con aceptación de borradores idéntica (75,9 % vs 75,7 % y
  85,7 % vs 85,5 %), así que la diferencia viene del token por sí mismo, no de los borradores.
  En prefill: +1,3 % en 16K en ambos, −0,1 %/+1,7 % en 4K (ruido). En agente el resultado es
  **desigual**: mediana agrupada de decode −5,2 % con IQ3_S (84,1 → 79,7) y +10,5 % con
  IQ3_XXS (86,7 → 95,8), movida por la aceptación de borradores del agente (61,7→56,9 y
  67,7→71,4 %). Con una sola pareja de ejecuciones **no podemos atribuir ni ganancias ni
  pérdidas**: lo que queda medido es que no hay una caída sistemática en todas las métricas.
- Decisión derivada (allí, ADR-U02): quedarse con el `.91` (SDK 10.3, el entorno real de la
  caja) y conservar el `.90` instalado como vuelta atrás. La verificación que sí fue dura es
  la de paridad: mismo commit compilado de dos formas pasa el control de paridad bit a bit IL.
- **Configuración de estas medidas**: pack del borrador antiguo (`dflash2.q4_0.pack`) y
  temperature 0 del bench. La producción cambió después de pack y muestreo; hasta que no haya
  una serie con esa configuración, estas cifras describen cómo se construyó y validó la era,
  no lo que rinde hoy la producción.

