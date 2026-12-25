# El juego

![la portada y el principio](../imagenes/portada_y_empieza.gif)

Llevas a **Opa-Opa**, una nave con alas y, cuando se posa, patas. Vuelas por siete mundos que **se dan la vuelta**: si sigues siempre a la derecha, vuelves al principio. En cada uno hay **seis bases**. Al romper la última se cierra una cortina y aparece el jefe.

![la cortina](../imagenes/cortina.gif)

Los enemigos, las bases y los jefes sueltan **monedas**, y con ellas compras motores, armas y bombas en [la tienda](LA-TIENDA.html). Tras los siete jefes hay una [ronda 8](EL-FINAL.html) distinta.

## Los controles

| | Teclado | Mando |
|---|---|---|
| Volar | flechas | palanca |
| Disparo | barra | botón 1 |
| Bomba | GRAPH | botón 2 |
| Pausa | STOP | |

Si tocas el teclado, el mando no cuenta en ese momento. Con dos jugadores os turnáis, con los mismos mandos.

La nave se queda siempre cerca del centro y lo que corre es el decorado: despacio si estás en medio, al ritmo del motor si aprietas hacia un lado. En el suelo anda.

![andando por el suelo](../imagenes/nave_en_el_suelo.gif)

## Lo que da puntos

| | |
|---|---|
| Un enemigo | 100 |
| Una base | 1.000 |
| Un jefe | 10.000 |
| Acabar el juego | 1.000.000 |

El marcador lleva los puntos, el dinero, el arma con lo que le queda, la bomba, la ronda y las naves. En esta versión **no hay radar** que diga dónde están las bases: por eso las hemos marcado en [las rondas](LAS-RONDAS.html).

## Cómo se pierde

Tienes **tres naves**. Se pierde una al chocar con un enemigo, una bala, una base o un jefe. Chocar con una base la destruye a ella también (`choque_nave_base`, 0x7532).

![la nave estalla](../imagenes/nave_estalla_y_game_over.gif)

Con la nave se van el motor, el arma y las bombas. Las bases que habías roto siguen rotas, pero los precios que habían subido **no bajan**. No hay naves de regalo por puntos: se compran.

## La dificultad

En las rondas 1 y 2 nadie dispara. Desde la 3, cada enemigo tira **una bala** al aparecer, apuntada a ti en una de dieciséis direcciones (`direccion_a_la_nave`, 0x439B).

Tras el final vuelves a la ronda 1 con tu dinero y tus piezas. El juego no cuenta las vueltas: **la segunda es igual de difícil**.

## La partida entera

Está jugada de la portada al final y otra vez a la ronda 1, solo con teclas y sin perder una nave: **15 minutos y 43 segundos**. La encontró un programa nuestro, probando planes en una copia de la máquina. Se aprovecha de [las bombas sin fin](SECRETOS-Y-FALLOS.html). De ella salen los GIF de las rondas, la tienda y el final.

Los demás los hemos sacado **cambiando la memoria** para ir directos a lo que enseñan: las formaciones, los jefes de su página, las armas, las bombas, los motores y la nave andando o estallando.
