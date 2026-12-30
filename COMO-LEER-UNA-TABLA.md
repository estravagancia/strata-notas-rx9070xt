# Cómo leer una tabla de este repo (y cuándo no fiarse de una fila)

Escribí esta página porque casi todo lo que leía sobre rendimiento de modelos en local giraba
sobre números que **no eran comparables entre sí**, y nadie lo decía. Aquí cada tabla declara su
vara; esta página dice qué significa cada declaración.

## Hay dos varas, y no se mezclan

| vara | qué es | para qué sirve | dónde está su método |
|---|---|---|---|
| **Banco** (`strata_bench.py`) | una suite fija, consola fría, producción parada | comparar dos configuraciones entre sí | [RESULTADOS.md](RESULTADOS.md) «El método», [skills/ventana-limpia.md](skills/ventana-limpia.md) |
| **Observacional** (registro del motor) | lo que el motor hizo mientras se usaba de verdad | saber qué se siente al usarlo y dónde aparecen los fallos | [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) |

Un número de una vara **no** se compara con el de la otra, aunque parezca el mismo concepto. Un
banco en frío no ve la concurrencia ni las sesiones de 200.000 tokens; un registro vivo no tiene
suite fija ni pasadas repetidas.

## Qué significa lo que pone debajo de una cifra

- **«run1 / run2»**: cada sesión del banco hace dos ejecuciones completas. `run1` es
  calentamiento y **se descarta**; `run2` es la válida. Cuando una nota dice «run1 daba la
  señal contraria», está diciendo que esa señal no era fiable.
- **«media de los 9 requests»** frente a **«mediana»**: dos estadísticos distintos sobre los
  mismos datos, y a veces bastante separados (una fila publicaba mediana 82,8 y media 88,6
  para la misma ejecución[^1]). Si una tabla no dice cuál usó, la fila no se puede comparar.
- **«n=2»**: dos ejecuciones válidas por brazo. Suficiente para ver una señal que se repite
  con el mismo signo en las dos parejas; **no** suficiente para afirmar que una mejora pequeña
  sea universal. Lo digo explícitamente en las tablas que tienen n=2.
- **«Δ»**: la diferencia **de una pareja** (misma sesión, un solo campo cambiado). Dos Δ de
  dos pares distintos se reportan separadas, no promediadas, precisamente para que se vea si
  la señal se repite.
- **«temperature 0»**: el banco fija temperature 0 en todas sus muestras desde siempre. El
  0,7 que aparece en la configuración de los clientes es del uso real y no entra en ninguna
  tabla del repo[^2].

> [!CAUTION]
> La vara más traicionera es la dispersión. En esta caja la dispersión típica entre pasadas
> de un banco limpio es de ±3 a 5 tokens/s[^3]: una diferencia del 4 % en una sola pasada es,
> con frecuencia, ruido. Por eso cada fila que se publica como señal tiene que traer o bien
> varias parejas con el mismo signo, o bien un control aparte (un control de calidad, un
> contador del propio motor).
>
> **Y desde el 30-12 conozco el suelo de ruido por medida directa, no por costumbre:** puse el
> MISMO ejecutable a compararse consigo mismo dentro de una sola ventana (orden A-B-B-A, mismo
> perfil sembrado) y varió entre sí **±5…10 % en decodificación y ±8 % en chat** con la suite
> corta. Las dos varas no se contradicen: la de ±3–5 tok/s es una medida con la suite larga; esta
> es la suite corta y en porcentaje. Lo que decide cuál usar: **con la suite corta y dos
> ejecuciones por brazo no se resuelven efectos menores de ~10 %**, y la métrica con menos ruido
> propio es **dec 4K (±3 %)**, no 16K ni agente (hasta ±19 % y ±12 %). Un «no hay cambio» solo se
> puede afirmar con controles del mismo día. La cuenta completa, en [RESULTADOS.md](RESULTADOS.md)
> §El método.

## Cómo se puede re-auditar una fila sin fiarse de mí

Cada muestra publicada trae la materia prima:

1. la carpeta de la muestra, con su `run1` y su `run2` en JSON y su `meta.txt` (motor, config
   con su `sha256`, flags reales);
2. el `server.log` auditado: cero prompts ajenos, cero errores;
3. el auditor (`audit-bench.py`) con la tabla que produjo, en texto, junto a la muestra;
4. cuando una fila dice que un mecanismo funcionó, el contador del motor que lo muestra está
   pegado (por ejemplo: `route tail skip: 3471 missed experts skipped`, que solo aparece en la
   cara ON del ensayo[^4]).

Si una afirmación no tiene por dónde re-audirse, en este repo va marcada como inferencia o no
aparece.

<details>
<summary>Cinco modos de leer mal una tabla (casos que pasaron de verdad en esta caja)</summary>

1. **Comparar entre eras.** Dos bases distintas, otro servidor y otros controles: las cifras no
   son comparables ni parecidas. Está declarado arriba de cada bloque de
   [RESULTADOS-2212-referencia.md](RESULTADOS-2212-referencia.md).
2. **Comparar suites distintas.** Una pareja de banco corto y una de banco largo dan relecturas
   que no se pueden poner en la misma columna; lo único comparable es el Δ del A/B.
3. **Sumar jornadas de un mismo registro.** Un `grep` o un `tail` sin acotar mezcla días
   distintos del mismo fichero. La lección está escrita con sus números en
   [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md): una línea de `engine started` acota **un
   proceso**, no una conversación.
4. **Leer un contador de un proceso vivo como si estuviera cerrado.** Sube mientras se escribe
   (191 → 230 → 294 rechazos en la misma jornada). O se espera al cierre, o se publica como
   instantánea con su hora.
5. **Dar por cierto el estadístico nombrado.** Publicar «mediana» cuando la tabla usa la media
   del `run2`. Pasó aquí, y quedó como lección apuntada en la memoria del repo.

</details>

*(Este bloque plegable es además una sonda de formato: hay que comprobar que GitHub lo pliega.)*

## La pregunta útil antes de fiarse de una mejora

No es «¿cuánto subió?», es: **¿qué es lo único que difería entre las dos caras?** Si no está
escrito, el número no prueba nada. En [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A14 hay un
ejemplo de cómo se escribe esa frase: misma imagen, mismo cabezal, mismo perfil de expertos,
misma reserva; el entorno es la única diferencia, y el auditor confirma que los valores
relevantes coinciden campo a campo.

---

[^1]: Fila del 22-12 con la configuración actual: media 88,6 y mediana 82,8 sobre los mismos
  nueve requests. [QUE-ES-ESTE-PROYECTO.md](QUE-ES-ESTE-PROYECTO.md) tabla de referencia y
  [benches/0.1.87/2026-12-22-ref872-iq3-s/](benches/0.1.87/2026-12-22-ref872-iq3-s/).
[^2]: Corrección publicada el 22-12: donde las notas decían que la producción medía a
  temperature 0,7 en el banco, no era exacto: la corrección está en la portada de [RESULTADOS.md](RESULTADOS.md), nota del 22-12.
[^3]: Regla del protocolo de banco limpio del repo: pasadas cinco si la diferencia esperada es
  menor de 5 tokens/s, por la dispersión típica. [skills/ventana-limpia.md](skills/ventana-limpia.md).
[^4]: Auditoría de la pareja del 21-12. [benches/0.1.87/2026-12-21-tailskip-iq3-s/](benches/0.1.87/2026-12-21-tailskip-iq3-s/).
