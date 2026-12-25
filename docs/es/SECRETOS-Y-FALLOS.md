# Secretos y fallos

## Veinte STOP y al final

En la portada, pulsa **STOP veinte veces** y empieza. Vas **derecho al final**, con su millón de puntos (`int_truco`, 0x4164). Lo hemos comprobado ejecutándolo.

## Bombas que no se acaban

![el contador da la vuelta](../imagenes/fallo_bombas_sin_fin.gif)

Al gastar una bomba, el programa resta uno **sin mirar si quedaban** (`bomba_gasta`, 0x93CF). Durante la ronda no importa, porque al llegar a cero te la quita. Pero con el jefe ya destruido eso no se comprueba.

Gasta la última mientras caen las monedas y suelta **otra más**: el contador pasa de 0 a **255**. En el marcador sale una cifra rara, y tienes bombas para toda la partida. Vale para las de fuego, las inteligentes y las pesadas. *El GIF está hecho cambiando la memoria.*

## La ronda 3 se queda sin enemigos de base

Las bases tienen como mucho dos enemigos fuera. Cuando uno se escapa de la pantalla hay que descontarlo, y para eso se mira qué clase de enemigo es. En la ronda 3 el programa busca la clase **0xAA**, que no existe; la suya es la **0x11** (en 0x702F).

Así que no se descuenta. Cuando se han escapado dos, **las bases de la ronda 3 no sueltan ninguno más**.

## Cosas pequeñas

- La lista de cantidades que hacen salir la tienda tiene dos veces la de $10.000. Los números están escritos en un formato y se leen en otro: leídos en el suyo serían 10, 15, 20, 30, 40, 50, 60 y 80. Que quisieran ser $10.000, 15.000, 20.000... es suposición nuestra.
- En el escaparate pone **HEABY BOMB**; en el menú, HEAVY BOMB.
- Al entrar en la tienda, durante un instante, las doce piezas tienen el mismo dibujo.
- La bomba inteligente tira a la culebra de la ronda 8 **de una**, esté donde esté.

## Lo que quedó sin usar

- Un sonido que nadie pide: <audio controls src="../audio/fx_sin_uso_0x15.mp3"></audio>
- Una culebra que **se recoge hacia atrás** por donde vino. Está escrita entera, pero nadie la enciende.
- Los trozos de los jefes 2 y 3 tienen programa para contar golpes de otra manera; nadie lo activa.
- La música del jefe caído y la de fin de partida tienen escrita una vuelta para repetirse, y no se repiten.

## Restos en los huecos

Entre los datos quedaron trozos del disco de los programadores que el juego no lee:

- pedazos del **programa original**, con sus comentarios: `;If Wait Count Not End Jmp`, «si no ha acabado la espera, salta»; `;Wait Flag OFF`, «apaga la marca de espera»;
- nombres de sus ficheros: `SBANK1.MAC`, `BANK3`, y un título, `<<< Sound Data >>>`, «datos de sonido»;
- mensajes de su ensamblador, como `?Can't enter file`, «no puedo abrir el fichero»;
- trozos de otra versión del programa, y los créditos por duplicado.
