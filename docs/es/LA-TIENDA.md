# La tienda

![la tienda](../imagenes/tienda.gif)

Cuando tu dinero llega a cierta cantidad sale volando un globo que pone **SHOP**. Tócalo y entras. Se compra con el disparo, encima de la pieza; la nave cambia de color si te llega el dinero.

**Comprar no pone la pieza.** Al salir por EXIT hay un menú, PARTS SELECT, con lo que tienes: ahí **el disparo baja una línea y la bomba elige**.

![la tienda entera](../imagenes/tienda_entera.png)

| Pieza | Precio | Sube | Tope | Qué hace |
|---|---|---|---|---|
| BIG WINGS | $100 | | 1 | motor: 7 puntos por paso |
| JET ENGINE | $500 | | 1 | motor: 11 puntos |
| TURBO ENGINE | $5.000 | | 1 | motor: 13 puntos |
| ROCKET ENGINE | $30.000 | | 1 | motor: 15 puntos |
| LASER BEAM | $500 | $200 | 1 | daño 8, con tiempo |
| WIDE BEAM | $1.000 | $600 | 1 | disparo ancho, daño 4, con tiempo |
| 7 WAY SHOT | $2.500 | $2.000 | 1 | siete tiros en abanico, daño 4 cada uno, con tiempo |
| TWIN BOMBS | $100 | $100 | 1 | dos bombas en el aire; no se gastan |
| FIRE BOMB | $1.000 | $500 | 10 | rompe de una la base que toca |
| SMART BOMB | $1.000 | $300 | 10 | caen todos los enemigos de la pantalla y sus balas |
| HEAVY BOMB | $1.000 | $500 | 10 | un peso de 16 toneladas: rompe de una bases y jefes, o una pieza si el jefe las tiene |
| EXTRA SHIP | $2.500 | a $10.000, 25.000, 50.000 y 100.000 | 255 | una nave más |

Gratis desde el principio: alas pequeñas (5 puntos por paso), disparo doble (daño 2) y bomba sencilla (daño 8).

![todo agotado](../imagenes/tienda_agotada.png)

![el menú de piezas](../imagenes/menu_de_piezas.png)

## Cuándo sale

Al llegar a $2.000, 4.000, 6.000, 8.000, 10.000, 14.000, 20.000, 28.000, 32.000, 40.000, 50.000, 100.000, 114.000, 128.000 y 140.000 (`DATA_escalones`, 0x67A4). No sale si llevas un arma de tiempo, ni antes de 450 vueltas del anterior.

## Las armas de tiempo

El láser, el rayo ancho y los siete tiros duran **15 unidades de 28 vueltas** (`tiempo_arma`, 0x65D6): unos 21 segundos volando por la ronda y unos 15 con el jefe, porque ahí el juego va más deprisa. Al gastarse, el arma vuelve a la venta, más cara, y sale un globo **SEL** que lleva al menú.

## Las armas

![disparo doble](../imagenes/arma_1_doble.gif)

![rayo ancho](../imagenes/arma_2_ancha.gif)

![rayo láser](../imagenes/arma_3_laser.gif)

![siete tiros](../imagenes/arma_4_siete_tiros.gif)

Con los siete tiros no puedes volver a disparar hasta que desaparecen todos.

## Las bombas

![bomba sencilla](../imagenes/bomba_1_sencilla.gif)

![dos bombas](../imagenes/bomba_2_dobles.gif)

![bomba de fuego](../imagenes/bomba_3_fuego.gif)

![bomba inteligente](../imagenes/bomba_4_inteligente.gif)

![bomba pesada](../imagenes/bomba_5_pesada.gif)

## Los motores

![alas pequeñas](../imagenes/motor_0_alas_pequenias.gif)

![alas grandes](../imagenes/motor_1_alas_grandes.gif)

![motor a reacción](../imagenes/motor_2_reaccion.gif)

![motor turbo](../imagenes/motor_3_turbo.gif)

![motor cohete](../imagenes/motor_4_cohete.gif)

*Los GIF de armas, bombas y motores están hechos cambiando la memoria.*
