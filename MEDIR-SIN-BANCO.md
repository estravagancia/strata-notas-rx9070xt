# Medir sin banco: leer el registro de producción

Publicado el 21-12-2026. Sirve para dos cosas: **entender las cifras observacionales** de este repo
(no son de un banco de pruebas, salen del registro del motor en uso real) y **repetirlas en tu propia
máquina** sin montar un banco. Es la parte práctica de la política de cifras: cada número lleva la
llamada que lo produjo.

Qué **no** sustituye: un A/B. Si quieres comparar dos configuraciones, hace falta pareja de brazos con
la identidad auditada y su suite, como en [benches/0.1.87/](benches/0.1.87/). Para correr esos benches
sin contaminar la medida: [skills/bench-limpio.md](skills/bench-limpio.md).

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
(el valor 214.012 de la entrada del 21-12 en [RESULTADOS.md](RESULTADOS.md) salió de aquí):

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
strata serve: prompt 221955 tokens = 0 reused + 221955 read in 66902 ms (3317.7 tok/s)
```

En esta caja esa tasa resultó **plana** hasta 222k de contexto (50,2 s a 169.414; 66,9 s a 221.955), de
ahí la regla práctica **segundos ≈ tokens ÷ 3.300** que usamos en los textos. Es una medida de la noche
del 20-12 con el motor `0.1.85.1`: si tu versión o tu hardware son otros, vuelve a medirla, no la
transfieras.

**5. Si el espejo en disco está capturando o le está diciendo que no.** La guarda de RAM imprime
cuánto pide la entrada que rechaza:

```sh
grep -c "RAM floor admission refused" strata-iq3_s-vision-up.log      # cuántos rechazos
grep -E "RAM floor admission refused" strata-iq3_s-vision-up.log | tail -1
# 21-12, dos lecturas del mismo rechazo: need 3061 MiB para 159.541 tokens, need 3684 MiB para 202.323
grep -E "async disk cache: (committed|failed)" strata-iq3_s-vision-up.log | tail -3
```

De esos dos números sale la curva que publicamos: **la captura pide ~15,5 KB por token de conversación**
y crece con el tamaño. Es la lectura que dice por qué una conversación larga deja de ir al disco.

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
  otra sesión de otro día. En el propio repo casi nos pasa: el 227.876 publicado del 20-12 y el 214.012
  del 21-12 son de sesiones distintas y en el mismo fichero.
- **Las cifras del panel de control no son las del banner.** Las capturas de `img/` llevan contadores de
  otra contabilidad; la vara de los textos es la línea del motor.
- **Los contadores acumulativos son acumulativos.** Hay líneas que suman «desde el inicio del proceso»
  (por ejemplo el contador de expertos omitidos del knob de ruteo): sirven para ver el orden de
  magnitud de un mecanismo, no para una comparación entre ejecuciones.

## Cómo se publica una lectura de este tipo

Igual que las demás, con su fecha y su versión, y distinguiendo lo medido de lo estimado. Ejemplo real
de la entrada del 21-12 en [RESULTADOS.md](RESULTADOS.md): el tamaño de la entrada rechazada es un dato
del registro; el «pagaría ~65 s de prefijo en frío» es una **estimación trasladada** de la medida del
20-12 y va marcado entre corchetes. Y si algo contradice la regla de no comparar eras, se dice: estas
lecturas son del motor y la configuración que nombra cada entrada, no de las demás.
