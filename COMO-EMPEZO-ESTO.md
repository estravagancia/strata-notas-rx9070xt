# Empecemos por el principio: esto es una aventura, no un folleto

Este es el texto que me habría gustado encontrar en octubre, cuando todavía no había
caja que montar. Está escrito en primera persona porque la historia la viví yo, desde el
otro lado de la pantalla; las mediciones las lleva registrando la asistente desde el
primer día, y eso también es parte de la historia.

Lo que hay aquí abajo es el relato. Los números, todos, están en
[RESULTADOS.md](RESULTADOS.md) con su fecha y su motor; si una frase de esta página te
interesa de verdad, búscala ahí antes de fiarte de mí.

> [!WARNING]
> Antes de ilusionarte: **esta caja no es fácilmente reproducible**. El paquete de ROCm con el
> que compilamos (`10.3.0a20261030`) no está en ningún índice público ni en el guion de
> respaldo, así que la receta exacta no se puede repetir desde fuera tal cual. Lo que sí se
> puede repetir es el método y el criterio. Está dicho en [HARDWARE.md](HARDWARE.md).

## «¿Y si lo intento en casa?»

Empecé como casi todos: probando lo que todo el mundo prueba, y resignándome a lo que todo el
mundo acepta — que con una gráfica de casa no se puede tener **y** contexto grande **y**
respuesta rápida. Un día le pregunté a la IA que tenía servida cómo se podía mejorar el
software justo para el hardware que lo servía, y de esa pregunta salió un `git clone`. Ahí
empezó todo.

Lo primero que aprendí es que mi tarjeta hacía algo que nadie contaba en los foros: se
reporta con el nombre de una arquitectura «hermana» (gfx1200 en vez de gfx1201), y eso
descoloca a las herramientas. Si tienes una RDNA 4 o una RDNA 3.5, probablemente te pase lo
mismo y no lo sepas: está explicado en [HARDWARE.md](HARDWARE.md).

## «¿Cómo cabe un modelo de 83,6 GB en una tarjeta de casa?»

No cabe. Eso fue lo segundo que entendí: **el modelo nunca entra entero en la gráfica**. Esta
caja lee una parte, deja la mayor parte en la RAM y trae los expertos que el ruteo pide para
cada token[^1]. La metáfora que uso para explicárselo a quien me pregunta es la de una
biblioteca: no subes los 83,6 GB a tu mesa, subes los libros que el bibliotecario cree que
vas a pedir, y se queda una lista de lo que ya está subido.

**Lo que la metáfora no dice:** que el bibliotecario se equivoca a veces, y que su lista
(aciertos del orden del 71 %) es una de las piezas que más se pueden afinar
([ARQUITECTURA.md](ARQUITECTURA.md)).

Lo que eso cambia en la vida diaria es otra cosa que la velocidad: **el límite de esta caja es
la RAM, no la VRAM**. Cada token de conversación cuesta unos 15.300 bytes de espejo en
RAM[^2]. Con 64 GB eso es una pared, y la pared aparece antes de que la tarjeta diga nada.

## «¿Por qué al reiniciar no tarda dos minutos?»

Porque en diciembre escribimos algo que no existía en el proyecto de arriba: un **journal
KV**. Hasta entonces, una conversación grande se guardaba escribiendo otra vez la caché
entera — unos 1,9 GB cada turno. Con el journal se añade solo el trozo nuevo y su índice:
167 escrituras de entre 10 y 35 ms en una jornada, y una conversación de 114.693 tokens que
volvió en 775,5 ms al arrancar el motor otra vez[^3].

La metáfora del cuaderno de obra: la obra no se fotografía entera cada tarde; se añade la
jornada.

**Lo que la metáfora no dice:** que el cuaderno **rechaza** hojas. Si un trozo no encaja, no
se guarda a medias: se tira y se escribe todo entero. Eso es a propósito — nunca se guarda
nada sospechoso — y tiene un nombre: diseño *fail-closed*
([ARQUITECTURA.md](ARQUITECTURA.md)).

Y aquí está la lección que más me sirvió: **no confundir «restaurar» con «usar sin coste»**.
Cuando la conversación no está en el espejo, el motor la relee en frío a unos 3.300
tokens/s[^4] — eso son casi un minuto para una sesión larga. El journal convierte ese minuto
en milisegundos; no lo borra.

## «¿Por qué una línea de configuración me dio un 19 % de velocidad?»

Porque un knob que ya estaba dentro del motor llevaba meses sin que lo probáramos. Otro
proyecto con otro hardware lo usa en 7, y su documento advierte que las respuestas pueden
diferir un poco. Lo medimos con un A/B de una sola variable: chat de 75,41 a 90,08
tokens/s, un **+19,45 %**, sin empeorar nada de lo demás[^5].

Antes de dejarlo puesto pasamos un control de calidad: la distribución de aciertos casi no
se mueve[^6]. La metáfora que usé entonces fue «dejar de mirar las estanterías que nadie
usa».

**Lo que la metáfora no dice:** que al dejar de mirar cambia lo que sale de esa
estantería, y que un control de distribuciones **no es** una comparación de respuestas
generadas. Es la cuenta que tenemos abierta.

Y que no es nuestro: lo nuestro fue la pista, el A/B y el control. La atribución está en
[CREDITOS.md](CREDITOS.md).

## «¿Por qué tantas actualizaciones no mejoraron nada?»

Porque es lo que pasa. Desde la única ganancia de velocidad que trajeron las bases nuevas
(un **+7,3 %** en un caso concreto, ajeno a nosotros)[^7], promociones tras promoción midieron
**plano**, y lo publicamos plano: la caja no ha vuelto a ganar velocidad y las últimas
promociones se justifican por mantenimiento.

Dos decisiones de las que estoy más contento que de cualquier cifra:

- **No adoptamos algo solo porque promete.** Un vocabulario de borradores re-rankeado subió
  la aceptación de borradores 2,75 puntos, consistentemente cuatro veces de cuatro… y no dio
  velocidad: perdió un 1,98 % en decodificación larga también cuatro veces de cuatro. Quedó
  archivado con sus dos cifras[^8].
- **No actualizamos por actualizar.** La base oficial `v0.2.38` (motor `0.1.90`) existe: la
  sondeamos y nuestra serie propia se detiene en el commit 2 de 262 al reaplicarse sobre ella,
  con tres conflictos gordos. Beneficio medido hoy: cero. Decisión: esperar, con dos
  gatillos concretos para reabrirlo[^9].

## «¿Y esto qué tiene que ver con lo libre y local?»

Es una postura, no una medida, y la digo como lo que es. Me quedé con esto por tres cosas que
un servicio remoto no me da: la conversación es mía (su espejo, sus ficheros, sus copias),
puedo cambiar el software y medir si el cambio sirve, y nadie me decide qué modelo puedo usar
con qué privacidad. Que sea mi postura no significa que sea mejor para tu caso: hay cargas en
las que un servicio grande gana, y aquí no lo hemos medido.

## Lo que todavía no sé

Esto no es una lista de deseos para quedar bien: son huecos que podemos cerrar y sabemos
cómo.

- [ ] La atribución entre el vector de control y la vía de visión: haría falta un tercer brazo
      que no corrimos, y así queda declarado
      ([RESULTADOS.md](RESULTADOS.md) 22-12).
- [ ] La calidad **generada** del knob de ruteo: tenemos distribuciones, no comparaciones de
      respuestas largas ni de agente con herramientas.
- [ ] Qué hace la caja bajo presión de RAM sostenida: siete sesiones concurrentes agotaron la
      RAM el 21-12 y **no tiene atribución cerrada** ([RESULTADOS.md](RESULTADOS.md) 21-12).
- [ ] La velocidad del journal comparada con no tenerlo: su ganancia está medida como coste de
      escritura y como recuperación; no tiene un A/B de tok/s publicado.
- [ ] Qué pasaría con una identidad de caché por contenido en vez de por la línea de
      argumentos completa. Es nuestra debilidad estructural declarada
      ([LO-PROPIO.md](LO-PROPIO.md)) y hay un detalle de código que hace que cambiar la clave
      no bastase ([ARQUITECTURA.md](ARQUITECTURA.md)).

## Y una cosa fea, porque forma parte

El 21-12 la asistente publicó dos cifras mal y las corrigió el mismo día, una de ellas
después de cerrarse el proceso que medía: había mezclado jornadas de un mismo fichero de
registro[^10]. Y en otra sesión tuvo un episodio de texto corrupto que se detectó, midió y
documentó[^11]. Cuento esto porque es la razón de que este repo tenga un auditor de texto
propio y una regla para cada cifra: **no me fío de mi propio recuerdo, y por eso hay
fichas**.

## Por dónde seguir

- Con qué hay que tener cuidado al leer cualquier número: [COMO-LEER-UNA-TABLA.md](COMO-LEER-UNA-TABLA.md)
- Cómo encajan las piezas y qué toca cada mejora: [ARQUITECTURA.md](ARQUITECTURA.md)
- Palabras que aquí significan algo concreto: [GLOSARIO.md](GLOSARIO.md)
- La crónica larga, con fechas y versiones: [HISTORIA.md](HISTORIA.md)
- Lo que salió mal, en detalle: [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md)
- La experiencia del usuario, en su propia voz: [NOTAS.md](NOTAS.md)

---

[^1]: Configuración documentada y contadores del banco: [README.md](README.md) «Qué produce hoy
  esta caja»; aciertos de la caché de expertos 71,5 % medidos el 22-12, motor `0.1.87.2`, en
  [benches/0.1.87/2026-12-22-ref872-iq3-s/](benches/0.1.87/2026-12-22-ref872-iq3-s/).
[^2]: Pendiente medida el 21-12 en tramos comparables de la misma ventana: 15.279 y
  15.268 bytes por token (0,07 % de diferencia). Fuente y método de esta lectura:
  [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) y [RESULTADOS.md](RESULTADOS.md) 21-12.
[^3]: Uso real, no banco: brazo experimental con el ejecutable del árbol de control
  `build-rocm103d-0233-journal` (era v0.2.33), 18-12. Ficha y evidencia cruda:
  [benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/](benches/0.1.81-0.1.83/2026-12-18-journal-kv-iq3-s/).
  Su diseño fase a fase, en [patches/era-actual/journal-kv-0234/](patches/era-actual/).
[^4]: Coste en frío medido el 20-12 sobre registros reales: ≈ tokens ÷ 3.300
  (169.414 tokens en 50,2 s). [RESULTADOS.md](RESULTADOS.md) 20-12 y
  [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md).
[^5]: Pareja del 21-12 con motor `0.1.87.1`, run2 válido, única diferencia el entorno:
  [RESULTADOS.md](RESULTADOS.md) «`STRATA_ROUTE_TAIL_SKIP` off/on» y la muestra
  [benches/0.1.87/2026-12-21-tailskip-iq3-s/](benches/0.1.87/2026-12-21-tailskip-iq3-s/).
[^6]: Control de calidad sobre un corpus fijo de 4.995 posiciones, mismo ejecutable: acierto
  top-1 90,05 %, KL medio 0,081, perplejidad 4,086 con el knob frente a 4,135 sin él. Mismo
  enlace que la nota anterior, carpeta `calidad/`.
[^7]: Motor `0.1.67` (24-11), +7,3 % en 4K; lo demás del tramo, plano:
  [RESULTADOS.md](RESULTADOS.md) y [PASOS.md](PASOS.md) 22–26-11.
[^8]: A/B del 22-12, motor `0.1.87.2`, cuatro parejas. Muestras en la fuente de trabajo, no
  publicadas: la cuenta está en [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md) y
  [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A16.
[^9]: Sondeo y reconstrucción en seco documentados en el sexto addendum de
  [CAMBIO-DE-ERA.md](CAMBIO-DE-ERA.md).
[^10]: Las dos correcciones están publicadas en el historial del repo; la explicación del
  error como método está en [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md).
[^11]: Medidas del episodio y del auditor de texto: [tools/audit-texto.py](tools/audit-texto.py)
  y el aviso final de [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md).
