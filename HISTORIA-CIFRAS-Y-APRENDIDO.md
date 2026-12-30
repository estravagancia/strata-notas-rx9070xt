# Qué se logró, en números comprensibles, y lo aprendido

La tabla comparativa entre épocas con su nota de no-comparabilidad, lo que estos meses enseñaron,
y las entradas posteriores del 22 de diciembre. La portada está en [HISTORIA.md](HISTORIA.md).

> Índice de la serie: [HISTORIA.md](HISTORIA.md).
> Anterior: [La crónica, del 17 de noviembre al 30 de diciembre](HISTORIA-CRONOLOGIA-DIC.md)

## Qué se logró, en números comprensibles

Estos son los números que ha ido publicando esta misma caja, columna a columna como se
fueron midiendo: la columna central es la era anterior (motor `0.1.57.90`, ejecutada el
14-11), las siguientes son los bancos del 18-12 (`0.1.84.1`) y del 21-12 (`0.1.87.1`, la
pareja del interruptor de ruteo), y la última es una **foto de uso real, no un banco**: la
medida observacional del 20-12 (motor `0.1.85.1`). Cada fila dice qué ejecución dio
el número, porque las cifras solo son comparables dentro de su era y su configuración: leer
la tabla de izquierda a derecha tiene trampa (entre columnas cambiaron modelo, configuración
y protocolo — ver el asterisco), y la última columna lo es aún más: es uso real con métricas
distintas a propósito. La ejecución auditada con la configuración completa de producción actual
(visión + lector de imágenes + vector de control) llegó el mismo 22-12, después de escribirse
esta tabla: está en `benches/0.1.87/2026-12-22-audvision-iq3-s/` y su resumen en RESULTADOS;
sus cifras de chat (~93 tok/s) quedan por encima de las de la columna del banco, que seguía sin
visión ni cvec. Para quien
no conozca la unidad: un token es aproximadamente
media palabra en español; 78–90 tokens por segundo vienen a ser unas 40-45 palabras por segundo,
más rápido que la mayoría de nosotros tecleamos.

| Qué hace | Antes (ancla del 23-10, `-anclaje98`) | Era anterior (14-11, `0.1.57.90`) | Era `0.1.84.1` (18-12) | Lo medido más reciente con la receta de producción (banco del 21 al 22-12, `0.1.87.1`/`0.1.87.2`) | Lo más reciente en uso real (20-12, `0.1.85.1`, sin banco) |
|---|---|---|---|---|---|
| Escribir una conversación normal | 74,6 tokens/s | **88 de media, 79,5 de mediana** *(el uso diario típico ronda ~94 y los mejores tramos de la ejecución llegan a ~112\*)* | **78,0 tokens/s de media** (A/B de cierre de era del 18-12, run2 válido — primera vez con el pack y el muestreo de producción; sin visión ni vector de control, suite corta). Con la config de validación del 14-12 (`0.1.80.1`) fueron 79,2: el tramo completo quedó **plano en velocidad** | **90,1 tokens/s de media** con el interruptor de ruteo puesto, 75,4 sin él (**+19,45 %**), en la pareja auditada del 21-12 (techo del banco 200.000, suite corta). La **pasada de referencia del 22-12 con la configuración actual completa menos visión y vector de control** (`0.1.87.2`, techo real 262.144, suite larga): **88,6 tokens/s de media** (mediana 82,8). Era lo que rendía entonces la caja en una ejecución limpia | Sin banco en frío nuevo (el A/B de adopción: sin regresión). La medida de uso real del 20-12 da **70,2 de mediana escribiendo con una conversación de ~228k abierta**, y **cero caídas por debajo de 45 tokens/s en 262 generaciones**: otra métrica a propósito (contexto extremo, no banco), comparable solo con sus propias entradas |
| Tareas de agente (ida y vuelta con herramientas) | — (no se medía) | — (no se medía) | 71,2 tokens/s de media (mismo banco del 18-12; en `0.1.83.2` fueron 74,1) | **83,3 tokens/s de media** con la suite corta (mediana de turnos 86,6) frente a 72,6 sin el interruptor: **+14,75 %**; y **86,6 de media** en la referencia del 22-12 con la suite larga (mediana de turnos 86,1), que es la cifra actual | Sin banco; el uso real del 20-12 se midió por percentiles de generación, no por suite de agente |
| Releer y entender un texto de 4.000 tokens | 1.957,7 tokens/s | **~2.500 tokens/s** (responde en ~1,6 s) | **2.372 tokens/s** (responde en ~1,75 s; referencia del 22-12 con `0.1.87.2`, configuración actual sin visión ni vector de control; la del 14-12 con `0.1.80` fue 2.564) | Decodificación sobre contexto de 4.000: **67,3 tokens/s con el interruptor, 62,5 sin él (+7,7 %)**; la relectura y el primer token, sin empeoramiento (primer token en 1,79 s). En la referencia del 22-12 la decodificación sobre 4K marcó 81,0 | Igual que la fila anterior |
| Releer un texto de 16.000 tokens | 2.409,4 tokens/s | **~3.500 tokens/s** (responde en ~4,6 s) | **3.322 tokens/s** (responde en ~4,9 s; referencia del 22-12 con `0.1.87.2`; la del 14-12 fue 3.575) | Decodificación sobre 16.000: +6,0 % con el interruptor, primer token sin empeoramiento (5,13 s). En la referencia del 22-12, dec 16K: 69,4 | Igual que la fila anterior |
| Releer un texto de 32.000 tokens | — (no se medía) | **~3.460 tokens/s** (responde en ~9,3 s) | **3.302 tokens/s** (responde en ~9,7 s; referencia del 22-12 con `0.1.87.2`; la del 14-12 fue 3.568) | No medido en esta era. En la referencia del 22-12, dec 32K: 67,4 | Igual que la fila anterior |
| Memoria de conversación | 98.000 tokens | **94.000 tokens** con IQ3_S (131.000 con IQ3_XXS) | **131.072 tokens** en la config actual (con vector de control); sesiones vivas de más de 105.000 tokens verificadas con el journal KV en uso real | Banco a 200.000 (techo del banco); **en producción, 262.144** con la ventana K/V elástica | **236.000 tokens** con la ventana K/V elástica (sin reserva fija): sesión viva de **227.876 tokens** verificada en uso real (20-12) |
| Recuperar del disco una conversación larga | — (no existía) | **81.166 tokens en 629 ms** † | **114.693 tokens en 775 ms** con el journal KV (18-12, uso real, no banco de pruebas) † | Restauraciones vivas del 21-12 leídas del registro: **188.861 tokens en 171 ms** y **163.882 en 144 ms**. El arreglo del índice del espejo (A15) eliminó **102 fallos de indexación → 0** en la ejecución de verificación, que era lo que obligaba a pagar el prefijo en frío. Y su límite, medido el mismo día: la guarda de RAM deja de capturar a partir de ~160k de conversación (depende de la RAM libre del momento) porque la propia entrada pide ~19 KB por token (3,7 GiB a 202k) | Por debajo de ~100k la restauración sigue siendo de cientos de ms (**69.777 tokens en 542 ms**, reinicio real del 20-12); por encima, con 62 GiB de RAM llenos, la guarda de RAM congela las capturas y cada arranque paga la relectura en frío completa — cuyo coste resultó ser una fórmula: **~3.300 tokens/s** (50,2 s a 169k, 66,9 s a 222k, plano hasta ahí) |
| Aguantar una caída del motor | — (no había relevo) | El motor relee la conversación desde disco en segundos (caso real del 13-11: primer request en ~2,3 s tras reiniciar, frente a ~17 s esperados en frío) | Lo mismo, con el journal por delante; el relevo en frío también funciona: **71.577 tokens releídos en 21,6 s** (incidente real del 14-12) y el servicio sigue desde el request siguiente | Lo mismo, probado de verdad el 21-12: tras una muerte por agotamiento de RAM la cadena volvió a arrancar sola y la conversación del asistente **volvió desde disco (163.882 tokens en 144 ms)**; los turnos siguientes siguieron a 67-70 tokens/s | Lo mismo, con el coste en frío ya predecible: **169.414 tokens releídos en 50,2 s** tras un reinicio real (20-12). Y con el techo alto ya no hay «cruzar el techo y perder el prefijo»: a 131k eso costaba 49 s de golpe |

† Capacidad añadida tras la baseline del 5 de noviembre, con el parche CacheKV de la era ajena.
La cifra de la columna central (81.166 en 629 ms, 13-11) viene de los registros del motor en
uso real, no de un banco de pruebas, sin log crudo publicado en este repo; la restauración más
rápida por debajo del segundo fue de 77.944 tokens en 0,66 s (detalle en la sección del
13 de noviembre). La cifra de la columna `0.1.84.1` (18-12) es del journal KV propio, con greps de
re-auditoría publicados en
[benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/](benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/).
Las de la columna del 21-12 vienen del registro del motor en uso real (líneas `restored … tokens`,
con su hora y su sesión emparejada con el `engine started` más próximo), no de un banco de pruebas.

\* La comparación entre columnas tiene trampa: en medio cambiaron el modelo, la configuración
y el protocolo de medida. Cada escalón dentro de una misma era sí está medido contra su
inmediato anterior; el recorrido completo es una orientación, no una medida. Los escalones de
la era anterior (entre sus dos primeras columnas), medidos en frío y con control: +2 % (27 oct, engine 0.1.52
con un interruptor apagado), +3,5 % (30 oct, runtime ROCm 10.3), +6 % releyendo (31 oct, engine 0.1.55),
+5,5 % escribiendo (3 nov, engine 0.1.56 con DFlash2), +10,7 % releyendo 4.000 tokens (5 nov, engine 0.1.57).
En la era actual no hay escalones de versión que sumar: las promociones del tramo (de `0.1.57.90` a
`0.1.87.1`) midieron **planas** una tras otra; lo que cambió entre columnas no fue la velocidad sino
la capacidad y la resistencia (contexto, journal, recuperación, y desde el 20-12 las colas:
la configuración actual no tiene generaciones lentas ni al doble de contexto). La **única excepción
medida en toda la era** es la columna del 21-12, y no viene de una versión nueva: viene de un
interruptor de configuración que ya existía en el motor (+19,45 % escribiendo, +14,75 % en agente).
De eso trata [LO-PROPIO.md](LO-PROPIO.md) en su apartado de transferencia: la ganancia estuvo en
medir lo que había dentro de la máquina, no en actualizar la máquina.

*12 de noviembre: la producción cambió de modelo (IQ3_S, con contexto de
94.000 en lugar de 131.000). Ese cambio **bajó la velocidad** —un 5,5 % escribiendo y
un 5,3 % en tareas de agente— a cambio de conocer 3,2 puntos porcentuales más de palabras: se
publicó con su medición y su criterio de aceptación fijados de antemano (techo de pérdida: 20 %).
Sus dos ejecuciones completas y las del arreglo del párrafo anterior están en
[RESULTADOS-HISTORICO.md](RESULTADOS-HISTORICO.md) y en [benches/0.1.57.x/muestras/](benches/0.1.57.x/muestras/).*

Además de la velocidad, hay dos logros silenciosos que valen tanto como los números:

- **Cero sorpresas en producción.** En el mes de trabajo hubo varios intentos que salieron mal.
  Todos se detectaron con las mediciones del mismo día y se revirtieron en minutos, no en días.
  Nunca se estuvo "un poco raro" sin saber por qué.
- **Un método que se puede repetir.** Cada decisión tiene su fecha, su prueba y su marcha atrás
  escrita en un cuaderno. Cualquiera con un PC parecido puede copiar el camino o discutir cada paso
  con datos delante.

## Lo aprendido (que sirve para más que para esto)

- **Medir antes de creer.** La actualización que parecía mejor no lo era; la que parecía
  neutra escondía un +2 %. Sin banco de pruebas, ambas habrían pasado por "cosas del equipo".
- **Tener siempre marcha atrás preparada** convierte cualquier actualización en una apuesta
  barata: si va mal, se deshace y no pasa nada.
- **Aislar las variables.** Cuando algo va mal y han cambiado cinco cosas a la vez,
  la respuesta casi nunca es "culpa de X"; hay que apagar X una a una.
- **Escribir los descartes** es igual de valioso que escribir los éxitos: evita repetir
  el mismo error dos semanas después. Aquí los descartes están escritos:
  [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md) recoge los negativos de las dos eras
  (veinte bloques en la actual, diecisiete en la histórica) y **alguna rectificación propia**,
  y [PASOS.md](PASOS.md) documenta cada adopción con su
  marcha atrás.
- **El banco de pruebas no lo ve todo.** La mejora más grande de noviembre en cifras
  (−92,7 %) no aparece en ninguna de las tablas de velocidad: solo se manifiesta al encender el
  equipo. Si la prueba que tienes no puede ver el cambio, el problema puede ser la prueba.
- **Ajustes de fuera.** La solución a un problema propio ya la tenía otra persona en otro
  sitio: estaba en el fork público de un desconocido, y aquí solo ha hecho falta aplicarlo, medirlo y
  darle la autoría. También hay que decir lo que eso significa: no es código del proyecto original y no
  está enviado arriba.
- **Actualizar la máquina y mejorar la máquina son dos cosas distintas.** En toda la era actual,
  subir versiones dio **cero ganancia medible** y la única ganancia de velocidad grande (el +19,45 %
  del 21-12) salió de un interruptor que ya estaba en el motor, sin tocar la versión. Y al revés: una
  idea externa perfectamente implementada puede no tener caso en tu forma de usar la máquina (la
  guarda de lectura quedó archivada por eso). Antes de buscar fuera, grep; después de traer algo de
  fuera, medirlo aquí.
- **Nuestros subsistemas también se auditan.** El único defecto serio encontrado en la era era
  nuestro y apareció **usándolo**, no buscándolo: se reprodujo con material real, se acotó la
  frontera (130.801 sí / 133.683 no), se arregló en quince líneas y se verificó en dos niveles.
  Exportar la conversación antes de tocar nada fue lo que permitió cerrarlo.
- **Hay dos techos, y el que duele no está en la tarjeta.** Con la ventana elástica se paga por uso,
  y el uso incluye cuántos clientes entran a la vez y de qué tamaño quedan las fotos del espejo
  (a ~200k de conversación, la captura pide ~3,7 GiB libres). La cuenta de la RAM hay que hacerla
  antes, no cuando el kernel ya mató procesos.

Tampoco fue perfecto: al cerrar estas notas estaba abierto un caso raro —una respuesta sin sentido
en una conversación muy larga, justo al comprimir su memoria—, sin causar daños y con la solución de
momento conocida (comprimir antes). Queda abierto y documentado, como todo lo demás: aquí no se
esconde nada.

---

*Crónica escrita el 5 de noviembre de 2026 y ampliada el 12, el 13, del 14 al 16 y el 19-20 de noviembre
y los días 15, 18, 19-20 y 21 de diciembre con las últimas entradas,
a partir del cuaderno de sesiones del proyecto (append-only,
desde el 20 de octubre). Todas las cifras son mediciones de esta caja con RX 9070 XT y el motor que
se indica en cada fecha; donde algo no está medido, se dice. Todo esto se sostiene sobre hombros
ajenos: el motor y el servidor son de [Strata](https://github.com/Niko1221/Strata) (MIT,
Niko1221 y contribuidores), y el modelo y el borrador los instala su propio setup —su procedencia
pieza por pieza, en [CREDITOS.md](CREDITOS.md). Si quieres repetir el camino:
[PASOS.md](PASOS.md) y [RESULTADOS.md](RESULTADOS.md).*

### 22 de diciembre: una referencia con lo que uso hoy, y dos puertas que cerré sin abrirlas

El día empezó pidiendo una cosa práctica: la tabla del README llevaba desde el 14-12 con cifras de
otra configuración. Se corrió una pasada de **referencia** con la configuración actual —el brazo de
producción menos visión y menos vector de control, para que fuera comparable con la serie histórica—
con OpenCode parado y la producción parada: **88,6 tokens/s de media en chat (mediana 82,8), 86,6 en
tareas de agente, relectura de 4.000 a 2.372 tokens/s**. Su muestra está publicada en
[benches/0.1.87/2026-12-22-ref872-iq3-s/](benches/0.1.87/2026-12-22-ref872-iq3-s/) y la tabla de la
portada es esa desde hoy. La comparación contra el 14-12 **no es un A/B**: cambiaron a la vez motor,
drafter, interruptores y techo.

Al hacerla salió una corrección que afectaba a todas las tablas del repo: decía que el banco
muestreaba a temperatura 0,7. Falso — la herramienta de banco **fija temperatura 0 en cada request**;
el campo `temperature` de los ficheros de configuración del brazo es decorativo y nunca se usó. Son
notas que daba por ciertas porque estaban escritas: corregidas en PASOS y RESULTADOS, con su
historial a la vista. Y con ello cayó otra frase obsoleta: la producción no usa el pack de borradores
`strata1` desde hace eras, produce con el cabezal MTP (verificado en la línea de mandos del motor en
marcha).

Después, dos puertas que se cierran **sin** gastar una prueba cara:

- **Un modelo nuevo, no.** Apareció Muse-Glimmer-1.5-30B con el aliciente justo para esta caja:
  cabe entero en la tarjeta (8,30-10,75 GB «On GPU») y su motor ya estaba dentro de Strata en la rama
  principal. No abrió brazo: es un modelo **denso** de 29,6 B, y lo que decide la velocidad al
  escribir no es cuánto ocupa sino cuántos parámetros se leen por token — unos 10 GB frente a los ~1,5
  GB de nuestro MoE [nuestra aritmética, no una medida]. Su calidad tampoco se puede cruzar con la
  nuestra: sus recuperaciones están medidas sobre otra base y él mismo declara que un par de sus
  números es ruido. Queda como recuerdo, con la postura del usuario por escrito: «lo probaría una vez
  y volvería a lo que tengo».
- **Actualizar a la base nueva, no.** La escalera oficial llegó hasta `v0.2.38` (motor `0.1.90`). La
  revisión en seco devolvió dos datos que deciden solos: **ningún parche nuestro fue absorbido** (el
  journal KV y el interruptor de ruteo del capítulo anterior seguirían siendo nuestros) y una
  reconstrucción de nuestra serie sobre esas bases **se detiene en el commit 2 de 262** con tres
  conflictos gordos, todos atribuibles a un único cambio ajeno de 136.000 líneas. La regla que
  queda: el coste de actualizar no depende de cuántos commits haya por delante, sino de si tocaron
  **nuestro territorio**. Se espera, con dos condiciones explícitas para cambiar de opinión y una
  sonda para vigilar que ese territorio no se mueva.

Y una tercera cosa, esta sí medida de principio a fin: probé la idea de **re-ranquear el
vocabulario de los borradores con mis propias conversaciones** en vez de texto genérico (viene
de un paper y de un hilo donde reportan +9 % con este mismo modelo en otra máquina). Funcionó en lo
que prometía: **los borradores aceptados subieron 2,75 puntos, consistente en las cuatro parejas del
A/B**. Y no dio ni un token por segundo más: en esta caja el cuello está en traer expertos por el
PCIe, no en el cabezal que propone los borradores. Veredicto: se queda como está. Vale la pena
escribirlo así porque es el tipo de resultado que no deja de ser útil por ser negativo —una mejora
real y reproducible en un subsistema que no es el cuello no llega al usuario final—, y ahí queda su
medida y su candidato guardado para el día que cambie el modelo.

Lo que **no** pasó a estas notas: cuatro deslizamientos de caracteres sueltos en una sesión larga del
asistente (con su recuento, su reproductor y un resultado limpio), el orden interno de sus ficheros
de memoria y un barrido de proyectos ajenos sin consecuencia para esta caja. Nada de eso es una
afirmación sobre esta máquina.
