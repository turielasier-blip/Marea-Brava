# Marea Brava
Importa project.godot en Godot 4.7.2 y pulsa F5. Los modelos se construyen en tiempo de ejecución. La escena en reposo solo contiene la raíz.
 
En Jugar, elige una de las doce islas, dificultad y duración. Tienes la izquierda. Arrastra una ficha o toca y coloca. Las flechas recorren cuatro grupos de cuatro. Toca una unidad para elegir entre el enemigo más adelantado y el más fuerte, mejorar poder, ritmo o radio hasta cuatro veces por rama o recuperar el 70 % de la inversión. El número sobre la unidad suma sus mejoras. Espacio inicia la oleada o pausa. Esc cancela la selección o vuelve. 
   
El bot compra y mejora con su propio saldo, sin secuencia fija. Ambos reciben el mismo evento de aparición. Los efectos de las defensas pueden separarlos. Solo tú controlas los poderes. El reloj de recarga avanza durante el combate. Miel añade ingresos por ronda, Jade acelera a los vecinos. Las corazas resisten parte del daño salvo el de Miga, Rayo, Fuego y Sol. Cada quinta oleada trae un jefe. Si nadie pierde todas las vidas, gana el núcleo con más vidas y desempatan los puntos por abatir pronto. Las victorias guardan medallas locales.
   
En Tripulación, toca cualquier modelo para ampliarlo. Arrastra para girar o activa la rotación automática. Taller.gd contiene la construcción de las mallas. Juego.gd contiene rutas, fichas, simulación y presentación. Sin extensiones ni descargas externas.
   
La prueba opcional Prueba.gd se ejecuta con Godot --path CARPETA --script res://Prueba.gd y escribe capturas PNG en la carpeta superior. Usa una semilla fija para reproducir los duelos de prueba. En el juego normal la selección del bot varía.
