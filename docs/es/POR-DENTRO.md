# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `fantasyzone.rom` (131.072 bytes, sha1 `048737f995eecb1dd8dd341d750efd005267796f`):

    make comprueba    # el sha256 del volcado
    make              # los listados, el reensamblado byte a byte y las comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y una BIOS de MSX)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes | 131.072 |
| de ellos, código | 18.504 |
| y datos, con nombre | 112.568 |
| bytes sin identificar | 0 |
| instrucciones | 8.229 |
| instrucciones comentadas | 4.179 (50,8 %) |
| rutinas y etiquetas | 839 |

**20.552 pantallas** de la partida entera, pintadas desde la ROM y comparadas con el cartucho ejecutado: 0 distintas. Todo está medido en nuestro emulador, no en un MSX.

## Los bancos

| Banco | Qué hay |
|---|---|
| 0 a 3 | el programa y la portada |
| 4 a 11 | una ronda en cada uno: letras, colores, sprites, mapa, jefe y bases |
| 12 | la tienda, con su programa y su música |
| 13 | la ronda 8, el final y su música |
| 14 y 15 | la música de las rondas |

Es un cartucho de tipo ASCII de 8 KB. El programa está siempre a la vista y solo se cambia la última ventana.

## Tres cosas que hace bien

- El juego da una vuelta cada tres cuadros, más o menos, pero **los disparos van en la interrupción**, a 60 por segundo (`interrupcion`, 0x40B7).
- El MSX solo enseña cuatro sprites por línea. El juego empieza la lista cada vez por un sitio (`vuelca_sprites`, 0x41A3), y así los que sobran parpadean por turno en vez de desaparecer.
- Los jefes son letras del fondo: por eso su mundo es de un solo color.

## Los otros volcados

**Zemina, 1987.** 175 bytes cambiados: otro tipo de cartucho, y en la portada desaparecen Sega, Pony y el copyright. El juego es el mismo.

![la portada de Zemina](../imagenes/volcado_zemina_portada.png)

**Traducción de Wave.** Solo cambia los textos, al castellano.

![la portada en castellano](../imagenes/volcado_wave_portada.png)

![la historia en castellano](../imagenes/volcado_wave_presentacion.png)

![la tienda en castellano](../imagenes/volcado_wave_tienda.png)

**Copia de S.M.A. en disquete, 1989.** El mismo cartucho en ocho ficheros, con presentación propia.

![la presentación de S.M.A.](../imagenes/volcado_sma_presentacion.png)

**La de ToughKid**, de 1 MB, añade música para el módulo de sonido SFG-05 y no toca el juego. Está comparada, pero no la hemos ejecutado.
