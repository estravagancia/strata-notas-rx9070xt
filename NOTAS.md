Todo el contenido está escrito por la IA a excepción de este archivo, que lo reservo para contar un poco mi experiencia... Y por mi desconocimiento en la materia. Si bien he usado Ollama, Llama.cpp, LM Studio... desde que apareció Strata, no he vuelto a ellos, de hecho, los desinstalé.

Desde el principio, Strata y Qwen3.8 Flash han sido todo un hallazgo, algo que descartaba por completo hace un tiempo, de hecho ya me había resignado al tema de velocidad vs contexto... pasó a ser de lo que más ocupa mi tiempo libre.

El tener un modelo como este, donde puedes incluir elementos de más calidad (de otras cuantizaciones), decirle que se mejore buscando en forks o proyectos de github... Hace que su uso se convierta en una experiencia "correcta". Uso Copilot en el trabajo, casi siempre en modo AUTO y puedo decir que tengo donde comparar a nivel de experiencia.

Otra cosa es la herramienta que usas, en mi caso Opencode, y alguna vez con Visual Studio (la extensión LLM Gateway para usar modelo local en Copilot). 
Y con el uso te das cuenta de como mejorar / afinar el comportamiento en general.

Mi recomendación es lanzar el server desde consola, a mi me da una visión de lo que está pasando por detrás (están los logs, pero como tengo pantalla de sobra, prefiero tener todo a la vista).

Y ya que pierdo tiempo con: benchs, compilaciones, ... pues que mejor manera de no perderlo que compartiendo los resultados.

En su momento se me ocurrió preguntar a la IA local como mejorar el software especificamente para el equipo que la estaba sirviendo, ya que la aplicación Strata se había realizado para distintas plataformas y distinto hardware... Y ahí empezó todo, con un git clone.

Y a partir de mis preguntas, al parecer hemos tirado por un camino que no estaba. ¿Quien me iba a decir que tengo puesto en limite de contexto 256k? y con una velocidad estable y bastante buena para ir leyendo lo que hace.

 "Hemos conseguido que un ordenador de casa se pueda tirar el día entero con una conversación de doscientas mil piezas de texto - el tamaño de un libro - sin que se le caiga, y si lo apagas, la conversación vuelve donde estaba, en menos de un segundo."

En Opencode tengo el valor de Verbosity en medium, de esta forma, viendo su razonamiento he ido llevándola por lo que creo era el camino adecuado. También me he ayudado de la IA local para desarrollar un modelo de memoria persistente que ha ido evolucionando un poco, sobre todo para ir recogiendo toda la información que se ha ido acumulando. De hecho, he querido (iba a poner he tenido, pero no, no es la misma situación a la que estaba acostumbrado) reducir el tamaño hoy y de ahí la creación del respositorio. Cargaba 30k+ nada más iniciar en este proyecto... Ahora son 18k+ de contexto al iniciar.

[memoria-persistente-opencode](https://github.com/estravagancia/memoria-persistente-opencode)

El resto del contenido lo ha escrito la IA, poco a poco iré revisándolo y humanizándolo un poco :D ... o no!?