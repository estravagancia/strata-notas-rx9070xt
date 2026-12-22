# SESSION — 2026-12-22 (CERRADA): pasada de referencia con la configuración actual

- **Encargo**: actualizar los datos de la «configuración de validación» del README con cifras actuales.
  Precisiones del usuario: sin cvec ni visión (para comparar con la serie histórica), solo para obtener
  datos, no para producción.
- **Hecho**: ejecución `2026-12-22-1252-ref872-iq3-s` (motor `0.1.87.2`, brazo = config de producción
  menos visión/cvec, chunk 16.384, suite larga, MTP verificado en log). run2 válido auditado: chat 88,56 /
  agente 86,56 / prefill 2.372-3.322-3.302 / TTFT máx 1,75-4,90-9,75 s. Muestra publicada en
  `benches/0.1.87/2026-12-22-ref872-iq3-s/`; tablas de README y RESULTADOS actualizadas; HISTORIA con la
  columna «receta de producción (21-22/12)»; contexto máximo publicado = 262.144.
- **Corrección de método**: el banco SIEMPRE midió a temperature 0 (`strata_bench.py:146`; campo
  `temperature` de los configs de brazo = decorativo). Las notas «temperature 0,7 del banco» corregidas en
  PASOS y RESULTADOS. Y: IQ3_S produce con MTP, no con el pack strata1 (esa frase del README era obsoleta;
  verificada en la cmdline viva).
- **Cierre**: push hecho con orden expresa — `origin/master` = `b74c225` (verificado `git status -sb` sin
  ahead/behind). Nada queda abierto en este workspace. Sigue declarada pendiente (no pedida) la auditoría
  con visión + lector de imágenes.
- **Puntero de sync a la fuente**: changelog de `~/Strata-upstream` traducido hasta `2026-12-22 (noche-4)`
  inclusive; rama `local/up14-rebase-0236` tip con el fix del disk index (`52ff5940d`, componente
  `0.1.87.2`). Próxima sync desde la entrada posterior.
