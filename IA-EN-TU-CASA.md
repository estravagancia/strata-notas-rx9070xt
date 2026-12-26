# Usar IA en tu casa: qué cambia, qué cuesta y qué no te promete nadie

Documento de entrada en lenguaje llano, en tres niveles. **No trae mediciones nuevas**: explica
qué significan las que hay en este repo y lleva a la ficha de cada cifra. Si aquí aparece un
número, es porque ya tiene su tarjeta con fecha, motor y mando para comprobarlo
([MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) enseña a leer esas tarjetas).

Sirve para dos lectores a la vez: quien está decidiendo si merece la pena tener un modelo en su
propio equipo, y quien ya lo tiene y nota cosas raras pero no sabe qué mirar.

> [!IMPORTANT]
> Todo lo medido aquí es **una sola máquina** (RX 9070 XT de 16 GB, Ryzen 7 9800X3D, 62 GB de
> RAM, Linux). Los valores no son transportables; lo que sí viaja a tu equipo son las decisiones
> y la forma de medir. La tabla del nivel 3 dice cuál es cuál.

---

## Nivel 1 — Lo que nota una persona que usa IA en casa

### Primero: hay tres cosas distintas a las que llamamos «memoria»

| qué es | dónde vive | se pierde al apagar el equipo |
|---|---|---|
| Lo que el modelo **sabe** (su formación) | el fichero grande de pesos, que se lee al arrancar | no |
| Lo que el modelo **ya calculó de tu conversación** (la caché de conversación; en el motor, K/V) | en la RAM y, si se activa, también en el disco | en la RAM sí; en el disco no |
| El **historial de texto** de la aplicación que usas (chat, agente) | ficheros de la aplicación | no |

Todo lo que se habla en este repo de velocidad y de persistencia va de la **segunda fila**. No
cambia lo que el modelo sabe ni lo que guarda tu aplicación. Si alguna de estas tres palabras se
usa en otro sentido, [GLOSARIO.md](GLOSARIO.md) dice qué significa cada una aquí.

### Lo que se nota en el uso, sin abrir ningún registro

- **La primera respuesta de una conversación larga cuesta.** Hay que «leer» el contexto completo.
  La cuenta está publicada: procesar desde cero un prefijo de **221.955 tokens llevó 66,9 s**
  (20-12, motor `0.1.85.1`; ficha en [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) §4).
- **Las respuestas siguientes de esa misma conversación van rápidas**, porque el motor reutiliza
  lo que ya calculó. Esto no es un invento de este repo: es parte de
  [Strata](https://github.com/Niko1221/Strata), el motor que usamos.
- **Sin memoria en disco, apagar te devuelve al primer punto.** La diferencia entre reconstruir
  y recuperar es justo lo que documenta [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md), entrada A11.
- **Con memoria en disco, recuperar es de otro orden de magnitud.** La mayor lectura que dejó
  nuestro registro: **209.242 tokens devueltos del disco en 727,8 ms** (22-12, motor `0.1.87.2`),
  con dos condiciones que van delante del número y no detrás: el journal KV propio encendido y
  RAM de sobra. La misma forma se repitió el 26-12 con el motor actual `0.1.93.2` en una
  conversación real de trabajo: **112.458 tokens en 673,1 ms**, y la petición siguiente ya solo
  necesitó 17 tokens nuevos. Ambas están en la tarjeta de A11 con sus líneas del registro.

Lo mismo en la otra familia de modelos que probamos (Qwen4), con una serie de cuatro reinicios
reales que sube de 25.494 a 174.162 tokens sin saltos en el coste: la relación es lineal con el
tamaño (ficha en [RESULTADOS.md](RESULTADOS.md), «Qwen4 al día con la receta completa»).

### Cinco cosas que conviene saber antes de montarlo en tu casa

1. **Manda tu máquina, no la lista de la compra.** 16 GB de VRAM y 62 GB de RAM deciden qué
   cabe dentro y qué se consulta por otro sitio. Copiar la configuración de otra persona en otra
   tarjeta suele empeorar el resultado. Nuestro caso extremo está contado en
   [HARDWARE.md](HARDWARE.md) y en [COMO-EMPEZO-ESTO.md](COMO-EMPEZO-ESTO.md).
2. **Lo que calculó un modelo no lo puede reutilizar otro modelo.** No es el mismo cálculo. Si
   una sesión la empezó otro modelo, ese arranque no reutiliza nada aunque el disco esté intacto:
   es la razón de que un `0 reused` en el registro no signifique que el subsistema esté roto. El
   mando para distinguirlo, en [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) §6.
3. **Cambiar de versión o de ajustes deja ese recuerdo inservible a propósito, y no lo borra**:
   lo deja en el disco por si se vuelve a la versión que lo escribió. Es lo que evita fiarse de un
   cálculo que ya no corresponde con el programa actual.
4. **Una memoria corrupta es peor que ninguna.** El diseño es cerrado ante la duda: si una entrada
   no verifica, se paga el coste de recalcular o de reescribir entero, en vez de arriesgarse a
   contestar mal. Está dibujada esa rama de rechazo en [ARQUITECTURA.md](ARQUITECTURA.md); la
   decisión está contada en JOURNAL-KV y salió bien usada: un defecto propio nuestro se encontró
   así, leyendo el registro ([LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A15).
5. **La privacidad es una consecuencia, no un reclamo.** Si el modelo y su memoria están en tu
   equipo, la conversación no sale de casa. No hay que confiar en nadie para usarlo.

### Lo que este texto no promete

- Que la primera respuesta de una conversación nueva sea rápida: esa se paga siempre.
- Que la IA local iguale a la de la nube en tamaño o calidad: en 16 GB de VRAM caben modelos
  cuantizados, con sus límites y sus sorpresas de calidad (algunas las documentamos en
  [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md)).
- Que estas cifras valgan para tu tarjeta. Esto es **n=1**, con fecha y versión delante de cada
  número. La fila de la tabla siguiente dice qué parte sí puedes llevarte.

---

## Nivel 2 — La pieza concreta: el journal KV

### La idea, con una comparación doméstica

Llevar la cuenta de una conversación larga es como llevar un cuaderno al día.

- Lo fácil es **fotocopiar el cuaderno entero cada vez** que se añade una página. Funciona, y
  cuesta gigabytes por turno: eso era lo que pasaba antes, ~1,9 GB reescritos en cada turno de
  una sesión de más de 100.000 tokens.
- Lo que hace esto: **una foto completa al principio y luego hojas sueltas solo con lo nuevo**,
  con topes para que recuperar nunca se dispare: como mucho 32 piezas en total, y si las hojas
  superan la mitad de la foto se hace una foto nueva y se empieza de nuevo.
- El resultado medido en uso real: guardar el turno pasa a costar **10–35 ms** en lugar de
  reescribir ~1,9 GB (tarjeta completa, con su letra pequeña y su ficha, en
  [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A11).

### Lo que cambia y lo que cuesta

| | antes | ahora |
|---|---|---|
| Escribir cada turno | se reescribe la entrada entera (~1,9 GB) | se añade solo el trozo nuevo (10–35 ms) |
| Recuperar tras apagar | volver a procesar el prefijo desde cero (decenas de segundos) | devolver la entrada desde el disco (menos de un segundo) |
| Si un trozo no encaja o se pasa del tope | — | se rechaza y se escribe entero: el camino caro como red de seguridad |

El peaje de recuperar existe: juntar varias piezas cuesta algo más que leer una sola, y por eso
hay un tope de piezas. Está medido en la versión extraída de esta pieza (un repositorio aparte,
aún no publicado); aquí no duplicamos esa cifra porque su ficha vive allí.

Además, dos comportamientos que importan cuando algo sale mal:

- **Un corte a mitad se detecta al arrancar**: si lo que quedó a medias está completo se termina
  de publicar, y si no se descarta con aviso, sin tocar lo que ya estaba bien guardado.
- **Dos versiones distintas que comparten carpeta no se estorban**: cada una ignora las entradas
  que no reconoce y las deja en su sitio.

Dónde está el código y de quién es: en nuestras series de parches
([patches/README.md](patches/README.md)), sobre la base de caché en disco del fork
`kinoyu-ai/Strata-CacheKV-kinoyu`; la atribución pieza por pieza, en [CREDITOS.md](CREDITOS.md).
La página del subsistema, con su génesis y sus A/B, en [JOURNAL-KV.md](JOURNAL-KV.md), y su base
verificable (formato, cadena, recuperación, pruebas) en [JOURNAL-KV-BASE.md](JOURNAL-KV-BASE.md).

### Qué no es

- No es un motor de IA ni acelera la gráfica: es una pieza de guardar y recuperar dentro del motor.
- No forma parte de Strata oficial: ninguno de nuestros parches está absorbido todavía
  ([patches/README.md](patches/README.md)).
- No es un formato estándar entre motores: va atado a cómo organiza la memoria este motor.

---

## Nivel 3 — El método: por qué esto puede servirte con otra máquina

### El problema que intentamos evitar

Copiar la configuración de otra persona y descubrir que en tu equipo va peor. Casi todo el
tiempo perdido en esto se pierde ahí, y casi siempre se evita con una tarde de lecturas.

### Lo que hacemos, en tres frases

1. **Una pregunta, un programa y un número.** Ninguna idea entra en la configuración sin una
   prueba que la sostenga. Cuando el número no mejora, la idea queda documentada y no se usa: por
   eso existe [LO-QUE-NO-FUNCIONO.md](LO-QUE-NO-FUNCIONO.md).
2. **Medir en condiciones comparables.** Las comparaciones que valen se corren con la máquina
   despejada y la misma batería de pruebas para los dos lados
   ([benches/](benches/), con su protocolo en [skills/ventana-limpia.md](skills/ventana-limpia.md)).
   Lo demás (qué se reutiliza, cuántas veces se reescribe, cuánto tarda recuperar) se lee del
   propio registro, declarando que es observación y no banco: esa es la diferencia que marca
   [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md).
3. **Saber dónde está el techo de esta máquina** antes de optimizar nada, para dejar de gastar
   tardes en una idea que ya no da más de sí. Cómo se hace eso en tu equipo, en
   [GUIA-RAPIDA.md](GUIA-RAPIDA.md).

### Lo que viaja a tu equipo y lo que no

| viaja | no viaja |
|---|---|
| Las decisiones: por qué una idea se acepta, se descarta o se deja a medias | Los valores concretos: milisegundos, megabytes, proporciones |
| La forma de documentar: fecha, versión y condiciones delante de cada cifra | Nuestra configuración exacta (los números de [configs/](configs/) son de esta caja) |
| Los avisos de trampa: qué parece una mejora y no lo es, qué línea del registro delata un problema | Nuestra conclusión sobre el techo de esta máquina: es de esta máquina |

### Cómo empezar en tu equipo, en tres pasos baratos

1. **Mira tu registro antes de tocar tu configuración.** Dos números lo dicen casi todo: cuánto
   tarda tu motor en *recuperar* una conversación y cuánto en *volverla a leer* desde cero. Los
   mandos para los nuestros están en [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) §4 y §6; el patrón
   de búsqueda es el mismo en cualquier motor que tenga esta función.
2. **Mira cuánto escribe por turno.** Si cada turno transfiere gigabytes, ahí hay margen para una
   idea como el journal; si transfiere megabytes, probablemente no tengas ese problema.
3. **Y solo entonces compara** un día con la idea activa y otro sin ella, con la máquina
   despejada. Si la diferencia es pequeña, se documenta y no se activa: eso también es un
   resultado, y aquí lo publicamos así.

## Lo que queda abierto (para no venderlo cerrado)

- [ ] Una versión independiente y portable de esta pieza, compilada y usada por alguien ajeno a
      esta casa: es propuesta, no construcción. Su estado, en
      [JOURNAL-KV-INDEPENDIENTE.md](JOURNAL-KV-INDEPENDIENTE.md).
- [ ] La relación entre «cuántas piezas tiene una entrada» y «cuánto tarda recuperarla»: el
      registro no dice de cuántas piezas era cada entrada. Haría falta instrumentar esa lectura.
- [ ] El A/B de velocidad con y sin journal tiene su medida y sus condiciones, pero no reportó las
      pausas GPU de esa pasada ([JOURNAL-KV.md](JOURNAL-KV.md), «Lo que queda abierto»).
- [ ] Cuántos rechazos de memoria en disco, en uso real, se deben a un cambio superficial de
      ajustes frente a un cambio de modelo de verdad: hoy el registro no los separa.

---

## Dónde está la cuenta de cada cifra citada aquí

| cifra | ficha |
|---|---|
| 209.242 tokens restaurados en 727,8 ms (22-12, `0.1.87.2`) y la lectura vecina de 1.017,8 ms | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A11; mandos en [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) §6 |
| 112.458 tokens en 673,1 ms con el motor actual (26-12, `0.1.93.2`) | misma tarjeta A11, fila del 26-12, con las líneas del registro |
| 221.955 tokens procesados desde cero en 66,9 s (20-12, `0.1.85.1`) | [MEDIR-SIN-BANCO.md](MEDIR-SIN-BANCO.md) §4 |
| Serie de cuatro restauraciones de Qwen4 (25.494 → 174.162 tokens, coste lineal) | [RESULTADOS.md](RESULTADOS.md), «Qwen4 al día con la receta completa» |
| Escribir el turno: 10–35 ms frente a ~1,9 GB por turno | [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md) A11 con su cruda en [benches/](benches/) |
| Atribución de cada pieza (qué es nuestro, qué es del fork kinoyu-ai, qué es de Strata) | [CREDITOS.md](CREDITOS.md) y [LO-PROPIO.md](LO-PROPIO.md) |

Este documento no cambia ninguna decisión de configuración ni ninguna medida: es una portada de
lectura. La versión de trabajo de este texto, con los crudos del día, vive en el repositorio de
medidas (`Strata-lab`); aquí queda la versión pública.
