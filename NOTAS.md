Todo el contenido está escrito por la IA a excepción de este archivo, que lo reservo para contar un poco mi experiencia... Y por mi desconocimiento en la materia. Si bien he usado Ollama, Llama.cpp, VLM Studio... desde que apareció Strata, no he vuelto a ellos, de hecho, los desinstalé.

Desde el principio, Strata y Qwen3.8 Flash han sido todo un hallazgo, algo que descartaba por completo hace un tiempo, de hecho ya me había resignado al tema de velocidad vs contexto... pasó a ser de lo que más ocupa mi tiempo libre.

El tener un modelo como este, donde puedes incluir elementos de más calidad (de otras cuantizaciones), decirle que se mejore buscando en forks o proyectos de github... Hace que su uso se convierta en una experiencia "correcta". Uso Copilot en el trabajo, casi siempre en modo AUTO y puedo decir que tengo donde comparar a nivel de experiencia.

Otra cosa es la herramienta que usas, en mi caso Opencode, y alguna vez con Visual Studio (la extensión LLM Gateway para usar modelo local en Copilot). 
Y con el uso te das cuenta de como mejorar / afinar el comportamiento en general.

Mi recomendación es lanzar el server desde consola, a mi me da una visión de lo que está pasando por detrás (están los logs, pero como tengo pantalla de sobra, prefiero tener todo a la vista).

Y ya que pierdo tiempo con: benchs, compilaciones, ... pues que mejor manera de no perderlo que compartiéndo los resultados.

En su momento se me ocurrió preguntar a la IA local como mejorar el software especificamente para el equipo que la estaba sirviendo, ya que la aplicación Strata se había realizado para distintas plataformas y distinto hardware... Y ahí empezó todo, con un git clone.