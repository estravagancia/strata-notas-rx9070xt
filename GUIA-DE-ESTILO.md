# Guía de estilo: qué tipo de contenido lleva qué formato

Este repo se lee en GitHub, así que sus documentos usan los recursos que GitHub renderiza de
verdad. La regla general: **el formato no añade verdad**. Si un envoltorio hace que un
texto parezca más seguro de lo que está medido, el envoltorio miente y va en texto plano.

Aquí está el mapa. Al escribir o revisar un documento, se pregunta primero *qué es* el
contenido (dato, método, estructura o voz) y se le aplica su recurso.

## A. Datos (lo que se midió)

| contenido | recurso | límite que lo sostiene |
|---|---|---|
| Un dato que importa | **tarjeta de datos**: un bloque citado con el gancho (el número, en grande) y debajo una tabla corta con `valor · fecha · motor · enlace a la ficha` | la procedencia del dato va **dentro de la tabla**; los pies se reservan para avisos de método |
| La cifra de un titular | el número, **con sus condiciones delante en la misma frase** (qué hay que tener encendido y qué hace falta en la máquina para que ese número ocurra) | un número sin sus condiciones se lee como una promesa; la condición va antes, no en un párrafo de disculpa después |
| Cifra que ya tiene su tarjeta en otro documento | **la portada enlaza, no copia**. Como mucho una fila de índice: qué pasada fue, qué era exactamente, qué responde y su ficha | una medida, una tabla. Dos ficheros con los mismos números son dos sitios donde equivocarse: pasó con la instantánea del 14-12 y con la pareja del 22-12, y en los dos hubo que corregir uno |
| Un elemento destacado | **héroe**: la cifra en una cabecera dentro de un bloque citado, una tabla con tres cifras de apoyo y la letra pequeña al cierre del bloque | **vive junto al texto del que sale**, no agrupado en la portada (la portada enlaza); un héroe por documento. Un `n=2` no sube a héroe sin decirlo; sin letra pequeña es publicidad |
| Una cifra de paso (no es el titular del párrafo) | prosa, con su fecha en la misma frase | si una cifra necesita un pie entero para explicarse, merece su propia tarjeta |
| Comparación A/B | **tabla** con columnas OFF · ON · Δ, y debajo *qué es lo único que differed* | sin gráficos de barras: la tabla se puede re-auditar, la imagen no |
| Serie larga | tabla de resumen arriba, detalle debajo (plegable si el render está probado) | el resumen hereda el criterio de comparabilidad |
| Corrección propia | `~~dato viejo~~` + la enmienda fechada al lado | no borrar la cifra errónea sin dejarla tachada |
| Instantánea de estado vivo | texto fechado + el mando para comprobarlo | sin escudos con números «al día»: caducan y se leen como verdad |

## B. Método (cómo se mide y cómo no)

| contenido | recurso | límite |
|---|---|---|
| Riesgo que rompe la lectura de un dato | `[!WARNING]` o `[!IMPORTANT]` | **uno o dos por documento**, nunca seguidos (lo pide la propia documentación de GitHub) |
| Trampa de método | bloque plegable con el caso real que la produjo | el caso va con sus números y su ventana, no como anécdota suelta |
| Laguna abierta | **lista de tareas** sin marcar + qué haría falta para cerrarla | escapar el paréntesis si el ítem empieza por `(` |
| Receta para ejecutar | lista numerada + bloque de código con la **versión en una línea de comentario** | `127.0.0.1`, nunca la IP de la red local |

## C. Estructura (qué es y cómo encaja)

| contenido | recurso | límite |
|---|---|---|
| La pila y dónde cae cada mejora | diagrama **mermaid** | el pie del diagrama dice **qué no muestra** |
| Antes/después de un subsistema | mermaid de flujo **con la rama de rechazo dibujada** | si el camino de fallo no está en el gráfico, el gráfico miente |
| Qué omite un knob y qué cambia | diagrama + una línea con la advertencia del fuente | la advertencia del fuente va siempre |
| Decisiones en el tiempo | grafo de decisiones enlazado a su entrada de decisión | fechas absolutas, nunca «hace dos semanas» |
| Qué es transportable a otra máquina | tabla de tres estados — **sí / a medias / no** — con el porqué en la misma fila, y al lado un aviso con lo que acota la caja (la RAM, no la VRAM) | los estados van en palabras, no en colores ni emoticonos: la tabla se cita y se copia, y un color no se cita. El estado «no» es el que más valor tiene: es lo que evita que alguien copie una receta que no le va a funcionar |
| Definición de término | entrada de [GLOSARIO.md](GLOSARIO.md): una línea + enlace al uso real | sin cifras en el glosario |

## D. Voz (quien aprende, pregunta)

| contenido | recurso | límite |
|---|---|---|
| Pregunta de quien llega nuevo | **título con la pregunta literal**; la respuesta empieza en la primera línea | GitHub indexa los títulos solos, no hace falta un índice propio |
| Metáfora | **una por documento como máximo**, en la propia frase, sin anunciarla | su límite va en la misma frase; el aparato «lo que la metáfora no dice» repetido se vuelve un vicio |
| Descartes y fracasos | párrafo de bitácora, **no** un aviso | marcado como aviso parece un pendiente, no un resultado |
| Nota para el autor | comentario HTML (no se renderiza) | solo recordatorios; lo accionable va a la lista visible |
| Atribución ajena | enlace + nota «consultado el dd-mm» | la documentación externa cambia bajo la cifra citada |

## E. La voz de cada documento

La capa de entrada tiene una sola narradora y varios registros. Si el registro informal se
filtra en un documento de datos, contamina la afirmación; si la crónica no tiene registro, no
se lee.

| documento | voz | lo que la sostiene |
|---|---|---|
| `COMO-EMPEZO-ESTO.md` | primera persona del usuario; la pluma es de la asistente | frases cortas en los golpes, una sola imagen, los datos en tarjetas y no en pies |
| `COMO-LEER-UNA-TABLA.md` | segunda persona, dirigida a quien lee | listas, tablas y ejemplos con su ficha |
| `ARQUITECTURA.md` | impersonal, en presente | diagramas y tablas; sin figuras retóricas |
| `README.md` (la portada) | descriptiva en la primera pantalla, sin retórica; la voz de la caja a partir de la segunda | un solo gancho y con sus condiciones delante; ni una cifra que ya tenga su tarjeta en otro documento; un aviso como mucho |
| `GLOSARIO.md`, `GUIA-RAPIDA.md`, `GUIA-DE-ESTILO.md` | neutra, frase corta | definiciones y mandos, sin adornos |

Tres reglas de ritmo, solo para la crónica:

- alternar la frase larga con la corta; la corta lleva el golpe y va al final del párrafo
  («Ahí empezó todo.»).
- un párrafo, una idea. El detalle y las fronteras de una cifra van al pie.
- no abrir párrafos seguidos con la misma construcción.

El control de los tics de mi propia prosa, con mandos probados en esta caja:

```bash
grep -cE '^(Y |Pero |Así |Porque |Con )' COMO-EMPEZO-ESTO.md   # aperturas repetidas
grep -oE ' — ' COMO-EMPEZO-ESTO.md | wc -l                      # incisos entre rayas
grep -oE '\bno es\b|\bno son\b' COMO-EMPEZO-ESTO.md | wc -l     # antítesis de relleno
```

No publico un umbral: no está medido. Se usan como comparación entre pasadas de la misma
revista.

## Decisiones de estilo tomadas en esta rama

- **Sin emoticonos.** Ni en los documentos de datos ni en la crónica.
- **La portada es autosuficiente, y por eso no repite cifras.** Regla escrita el 22-12 al reescribir
  la portada: la primera pantalla tiene que responder sola a qué es esto, qué está medido, qué no está
  medido y para quién sirve, sin obligar a abrir ningún otro documento. De ahí dos prohibiciones
  concretas. La primera: ningún número de la portada puede estar ya en una tarjeta de otro documento;
  se enlaza con lo que responde y su ficha. La segunda: ningún titular sin sus condiciones delante. La
  portada que había abierto esa fase metía en su primer bloque una restauración, un prefijo en frío,
  los tres anuncios con su cifra y dos tablas de rendimiento completas; las dos tablas ya existían en
  [RESULTADOS.md](RESULTADOS.md), que es donde se corrigieron dos veces. Lo que se quitó fueron las
  copias, no las medidas.
- **Una metáfora por documento, no tres.** Regla corregida el mismo 22-12 en que se escribió:
  ~~una línea con lo que la metáfora no dice~~. La primera pasada de la crónica metió tres
  imágenes, cada una con su bloque «Lo que la metáfora no dice:», y el remedio se había comido
  al remedio. Se quedó la del journal y las otras dos se cuentan en llano.
- ~~Los pies de nota son el sitio de las fronteras de una cifra.~~ **Corregido el 22-12 por
  indicación del usuario: los datos van en tablas.** A la gente le gustan los datos;
  esconderlos en un pie al final del documento los pierde. La regla nueva es la tarjeta de
  datos de la tabla A: gancho visible y procedencia dentro de la tabla. Los pies quedan solo
  para avisos de método. La sintaxis de pies sigue documentada en la
  [sintaxis básica de GitHub](https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax#footnotes);
  no funciona en wikis.
- Los avisos (`[!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]`, `[!CAUTION]`) se reservan
  para lo que puede hundir la lectura del dato. La propia documentación pide no abusar:
  uno o dos por artículo y nunca consecutivos
  ([sección Alerts](https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax#alerts)).
- Los diagramas van en mermaid porque son texto y se pueden releer en el fuente. **Pero el
  auditor del repo no los ve:** sondeo hecho el 22-12 — un ideograma y una palabra sin tilde
  dentro de un bloque `mermaid` no aparecieron en ninguna de las dos pasadas de
  `tools/audit-texto.py`, porque el guion excluye los bloques de código. Para auditar los
  rótulos de los diagramas hay que usar el `grep` directo, que sí los ve:

  ```bash
  # ideogramas dentro de los rótulos de los diagramas (el rango explícito, no \p{Han})
  grep -nP '[\x{4E00}-\x{9FFF}\x{3040}-\x{30FF}\x{AC00}-\x{D7AF}]' *.md
  ```
- Enlaces relativos entre ficheros del repo: GitHub los reescribe según la rama, así que la
  capa de entrada funciona igual aquí que en `master`.
- **Nombres de fichero sin palabras con tilde.** Trampa encontrada al escribir esta capa: la
  pasada `--tildes` del auditor toma la palabra en mayúsculas del nombre enlazado como una tilde
  caída — un fichero llamado `EMPEZA-AQUI.md` daba tres falsos positivos `aqui→aquí`. Los
  nombres del repo ya seguían esa costumbre (por eso `CREDITOS.md`, no `CRÉDITOS.md`); se mantiene.

## Las dos sondas del mapa: ya comprobadas

Quedaron declaradas como pendientes al escribir la guía y se comprobaron el 22-12, con la rama
ya publicada. Así se repite cada comprobación:

1. **El plegado `<details>` / `<summary>`: funciona.** No aparece en la página de sintaxis que
   usamos como referencia, así que se sondeó al renderizador de GitHub directamente:

   ```bash
   curl -s -X POST -H 'Content-Type: application/json' \
     -d '{"text":"<details>\n<summary>prueba plegable</summary>\n\ndentro del bloque\n\n</details>","mode":"markdown"}' \
     https://api.github.com/markdown
   ```

   El renderizador devuelve el bloque como HTML sin escapar (`<details>…<summary>…</details>`),
   que es lo que necesita el navegador para plegarlo. El bloque de ejemplo se queda donde está, en
   [COMO-LEER-UNA-TABLA.md](COMO-LEER-UNA-TABLA.md).
2. **Mermaid: los bloques se reconocen como diagramas.** Sonda sobre la página publicada del
   fichero: el marcador `data-type=\"mermaid` aparece tantas veces como diagramas hay en él (en
   [ARQUITECTURA.md](ARQUITECTURA.md), dos de dos).

   ```bash
   curl -s "https://github.com/<usuario>/<repo>/blob/<rama>/ARQUITECTURA.md" \
     | grep -o 'data-type=\\"mermaid' | wc -l
   ```

   Lo que esta sonda **no** dice: qué versión de mermaid ejecuta GitHub en el navegador. Si algún
   día un diagrama no renderiza, la comprobación de la versión es un bloque mermaid con la
   palabra `info` (lo indica la [documentación de diagramas](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams));
   sigue sin hacer falta.

Nota de método: la primera pasada de esta sección decía «no aparece en la documentación, luego no
está comprobado». Tenía razón en no afirmarlo, y se quedó corta en buscarlo: había un canal
directo para preguntar al renderizador. Antes de dar un recurso por no soportado, buscar el canal
de prueba.

## La regla de las tres preguntas

Antes de elegir un recurso:

1. ¿Esto es un **dato**, un **método**, una **estructura** o una **voz**?
2. ¿El lector tiene que poder re-auditarlo sin abrir otro fichero? (si no, enlazar)
3. ¿El envoltorio está añadiendo una certeza que el contenido no tiene?

Si la respuesta a la tercera es «sí», va en texto plano.
