# Medir sin banco: leer el registro de producción

Publicado el 21-12-2026. Sirve para dos cosas: **entender las cifras observacionales** de este repo
(no son de un banco de pruebas, salen del registro del motor en uso real) y **repetirlas en tu propia
máquina** sin montar un banco. Es la parte práctica de la política de cifras: cada número lleva la
llamada que lo produjo.

Qué **no** sustituye: un A/B. Si quieres comparar dos configuraciones, hace falta pareja de brazos con
la identidad auditada y su suite, como en [benches/0.1.87/](benches/0.1.87/). Para correr esos benches
sin contaminar la medida: [skills/ventana-limpia.md](skills/ventana-limpia.md).

## Dónde está el registro

Cada brazo escribe su propio fichero junto a su config: `<nombre-del-brazo>.log` en la carpeta del
servidor. Es **único y no rota**: contiene muchas jornadas, así que un `grep` sin más mezcla días y
sesiones. La línea que separa las sesiones es la del arranque, y lleva hora:

```
[strata] 2026-12-21 20:32:19 engine started: …/components/engine/0.1.87.2-linux-x86_64-hip-local/strata --serve …
```

Todo lo que sigue a continuación pertenece a esa sesión, hasta el siguiente `engine started`.

## Las siete lecturas que usamos en este repo

**1. Qué versión está realmente en marcha.** No la que crees: la que arrancó.

```sh
grep -E "engine started:" strata-iq3_s-vision-up.log | tail -1
…/components/engine/0.1.87.2-linux-x86_64-hip-local/strata --version   # autoinforma
```

**2. La escalera de techos de contexto, con su hora.** El motor imprime en cada arranque cuántas
celdas K/V residentes y con qué techo; el argumento queda en la misma línea:

```sh
grep -oE "engine started:[^\"]*--max-context [0-9]+" strata-iq3_s-vision-up.log \
  | grep -oE "\-\-max-context [0-9]+" | uniq -c
# 21-12 en esta caja: 236000 (4 arranques), 256000 (44), 200000 (27), 262144 (3)
```

Cada config sustituido deja además su foto en `terminal/_old/*.pre-*`.

**3. Cuánto llegó a medir una sesión viva.** No vale con el `grep` del mayor número del fichero: hay
que emparejar cada banner con el arranque más próximo. Es el cálculo del «máximo vivo» que publicamos
(el valor 222.943 de la nota de cierre del 21-12 en [RESULTADOS-2112-series.md](RESULTADOS-2112-series.md) salió de aquí, y con
él la corrección que se explica en el aviso 1 de abajo):

```sh
python3 - strata-iq3_s-vision-up.log <<'PY'
import re,sys
starts=[];prom={}
for i,l in enumerate(open(sys.argv[1],errors='replace'),1):
    m=re.match(r'\[strata\] (\S+ \S+) engine started',l)
    if m: starts.append((i,m.group(1)))
    m=re.search(r'prompt (\d+) tokens = ',l)
    if m:
        s=[x for x in starts if x[0]<=i]
        k=s[-1] if s else (0,'sin arranque')
        prom[k]=max(prom.get(k,0),int(m.group(1)))
for k,v in sorted(prom.items())[-4:]: print(k[1], 'línea', k[0], '→ máximo', v)
PY
```

**4. El coste de empezar de cero (prefill en frío).** El banner de cada request separa lo reaprovechado
de lo que hubo que procesar:

```
strata serve: prompt 221955 tokens = 0 reused + 221955 read in 66888 ms (3318.3 tok/s)
```

**Corrección (22-12):** esta cita decía `66902 ms (3317.7 tok/s)`. La única línea del registro con ese
prompt (`grep -c 'prompt 221955 tokens'` → 1) dice `66888 ms (3318.3 tok/s)`; la cifra publicada era una
transcripción desviada. No cambia ninguna conclusión: la tasa sigue siendo ~3.300 tokens/s.

En esta caja esa tasa resultó **plana** hasta 222k de contexto (50,2 s a 169.414; 66,9 s a 221.955), de
ahí la regla práctica **segundos ≈ tokens ÷ 3.300** que usamos en los textos. Es una medida de la noche
del 20-12 con el motor `0.1.85.1`: si tu versión o tu hardware son otros, vuelve a medirla, no la
transfieras.

**5. Si el espejo en disco está capturando o le está diciendo que no.** La guarda de RAM imprime
cuánto pide la entrada que rechaza:

```sh
grep -c "RAM floor admission refused" strata-iq3_s-vision-up.log      # cuántos rechazos
grep -E "RAM floor admission refused" strata-iq3_s-vision-up.log | tail -1
grep -E "async disk cache: (committed|failed)" strata-iq3_s-vision-up.log | tail -3
```

Ese `grep` pelado es **de todo el fichero**: acumula ejecuciones y días. Para contar y dibujar la curva de
**una** ejecución, se acota desde su línea de arranque (aquí, la abierta a las 20:32:19, que empieza en la
línea 79919; se saca con `grep -n "engine started"`) y, si el proceso ya terminó, hasta su banner de salida
(`expert profile saved … (exit)`, aquí la línea 86562):

```sh
sed -n '79919,86562p' strata-iq3_s-vision-up.log | grep -c "RAM floor admission refused"
sed -n '79919,86562p' strata-iq3_s-vision-up.log \
  | grep -oE "skipped [0-9]+ tokens: RAM floor admission refused \(need [0-9]+ MiB\)" \
  | sed -E 's/skipped ([0-9]+).*need ([0-9]+).*/\1 \2/' | sort -n
```

Esto es lo que dio en esta caja, con dos procesos del mismo brazo en días distintos y ya cerrados:

- Proceso abierto el 20-12 a las 01:38:46 (líneas 44324..47122): **309 rechazos**; la entrada rechazada
  más pequeña pedía 1.139 MiB y la más grande, 4.060 MiB.
- Proceso abierto el 21-12 a las 20:32:19 (líneas 79919..86562): **294 rechazos**; de 1.556 MiB a
  3.988 MiB.

En el tramo comparable de los dos (140.000 a 210.000 tokens) la pendiente sale **15.279** y **15.268 bytes
por token**. Ordenando esos pares por tamaño sale la curva que publicamos: **la entrada que la guarda
evalúa pide del orden de 15 KB por token de conversación** y crece con el tamaño. Es la lectura que dice
por qué una conversación larga deja de ir al disco. Y si la quieres contrastar, hazla en dos ejecuciones de
días distintos: que dos jornadas den la misma pendiente (aquí, con un 0,07 % de diferencia) es lo que hace
creíble el número.

Tres trampas de esta lectura, todas con su cicatriz en nuestros textos:

- **Un contador de proceso vivo sube mientras lo mides.** Aquella jornada lo leímos tres veces: 191, luego
  230, y al cerrar el proceso, 294. Un número así solo vale con la hora de su sonda; para publicarlo, hay
  que esperar al cierre o decir que es una instantánea.
- **`engine started` acota un proceso, no una conversación.** El proceso de las 20:32:19 atendió varias
  conversaciones, y la que llegó a 222.943 tokens empezó a las 21:14:40. Para ponerle nombre a una línea
  del motor hay que cruzar con la base de datos de OpenCode (modo solo lectura): su paso más grande deja
  `cache.read = 222706` y esa es exactamente la cifra de `reused` de la línea del log.
- **`sort -n` ordena por tamaño, no por reloj.** El extremo pequeño de esa curva (56.200 tokens) aparece
  en el fichero *después* del grande, justo antes de un `prompt 56027 tokens = 0 reused`: al final de la
  jornada el mismo proceso atendió un prefijo en frío pequeño. Y sin acotar, una pareja de rechazo puede
  parecer de una jornada cuando es de la siguiente: los `11314 → 903 MiB` que citamos como del 20-12
  estaban en realidad en el proceso abierto a las 09:15:55.

**6. Cuánto costó recuperar una conversación (y su comparación con el frío).** Las restauraciones
tienen su propia línea, con su tamaño y su tiempo:

```
strata serve: conversation cache: restored 163882 tokens (live) in 144.4 ms
```

Puestas junto a la tasa del punto 4, sale la comparación honesta del mismo binario: restaurar frente a
re-procesar. (Y si el subsistema propio está fallando, se ve: `failed <N> tokens`, `disk index exceeded
reservation` o un arranque con `indexed 0 entries` → prefijo en frío completo. Así encontramos nuestro
defecto del índice, A15 en [LO-QUE-FUNCIONO.md](LO-QUE-FUNCIONO.md).)

**7. Si la máquina se quedó sin RAM.** No hace falta el registro del kernel para ver la señal:

```sh
grep -o "^oom_kill [0-9]*" /proc/vmstat     # 21-12 en esta caja: oom_kill 4
grep MemAvailable /proc/meminfo
```

Eso prueba **que** hubo muertes por agotamiento; **quién** murió y **por qué** ese proceso concreto ya
no se puede afirmar sin el registro del kernel, y en nuestros textos queda declarado como causa no
dirimida.

## Tres avisos para no leer mal el registro

- **Un fichero, muchas jornadas.** Sin emparejar con `engine started`, el máximo que saques puede ser de
  otra sesión de otro día. No es una advertencia teórica: nos pasó escribiendo la entrada del 21-12 de
  [RESULTADOS-2112-series.md](RESULTADOS-2112-series.md). Un `grep` sin acotar mezcló **tres sesiones** del mismo fichero y salió
  una curva falsa (un primer rechazo que era de la sesión de las 18:49, un último rechazo de la de las
  20:32 y una cuenta de rechazos que no correspondía a ninguna), y un «máximo vivo de 214.012» resultó ser
  una **lectura a mitad de sesión**, no el máximo: la misma sesión cerró en 222.943. Los textos están
  corregidos y cada cifra lleva su sesión y su hora de arranque.
- **Las cifras del panel de control no son las del banner.** Las capturas de `img/` llevan contadores de
  otra contabilidad; la vara de los textos es la línea del motor.
- **Los contadores acumulativos son acumulativos.** Hay líneas que suman «desde el inicio del proceso»
  (por ejemplo el contador de expertos omitidos del knob de ruteo): sirven para ver el orden de
  magnitud de un mecanismo, no para una comparación entre ejecuciones.
- **Y revisa el texto que tú escribiste.** Un texto generado puede salir con caracteres de otros idiomas,
  palabras sin tilde o frases a medias; eso no lo detecta ninguna lectura del registro. Si una sesión
  corrupta tocó ficheros, esos ficheros siguen vivos en las sesiones siguientes: hay que auditarlos en
  disco antes de volver a usarlos. En este repo hay un guion para eso, con dos pasadas:
  `python3 tools/audit-texto.py .` (ideogramas por nombre Unicode en todo el texto) y
  `python3 tools/audit-texto.py --tildes .` (sospechas de tilde caída en los `.md`, heurística: se decide
  a mano). Hoy dan **0 líneas con ideogramas y 0 sospechas en los textos publicados**. Aviso con sonda
  propia: **no uses `grep -P '\p{Han}'` para esto** — en esta máquina cuenta como ideograma una simple
  tilde (`printf 'conversación\n' | grep -cP '\p{Han}'` da 1), así que ese mando no permite afirmar ni
  presencia ni ausencia. El protocolo completo de diagnóstico está en la skill `calidad-texto` de
  `~/Strata-upstream`, y dónde rompe la corrupción (en el razonamiento y en los argumentos de las
  herramientas, no en la prosa) está medido en el quinto addendum de [CAMBIO-DE-ERA-ADDENDUM-05.md](CAMBIO-DE-ERA-ADDENDUM-05.md).

## Cómo se publica una lectura de este tipo

Igual que las demás, con su fecha y su versión, y distinguiendo lo medido de lo estimado. Ejemplo real
de la entrada del 21-12 en [RESULTADOS-2112-series.md](RESULTADOS-2112-series.md): el tamaño de la entrada rechazada es un dato
del registro; el «pagaría ~65 s de prefijo en frío» es una **estimación trasladada** de la medida del
20-12 y va marcado entre corchetes. Y si algo contradice la regla de no comparar eras, se dice: estas
lecturas son del motor y la configuración que nombra cada entrada, no de las demás.
