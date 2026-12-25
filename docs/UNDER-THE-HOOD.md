# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `fantasyzone.rom` (131,072 bytes, sha1 `048737f995eecb1dd8dd341d750efd005267796f`):

    make comprueba    # the sha256 of the dump
    make              # the listings, the byte for byte rebuild and the checks
    make test         # the tests (the ones on the game need gcc and an MSX BIOS)
    make web          # the pages, with Jekyll

## The figures

| | |
|---|---|
| bytes | 131,072 |
| of them, code | 18,504 |
| and data, with a name | 112,568 |
| unidentified bytes | 0 |
| instructions | 8,229 |
| commented instructions | 4,179 (50.8%) |
| routines and labels | 839 |

**20,552 screens** of the complete game, painted from the ROM and compared with the cartridge running: 0 differ. Everything is measured on our emulator, not on an MSX.

## The banks

| Bank | What is there |
|---|---|
| 0 to 3 | the program and the title |
| 4 to 11 | one round in each: tiles, colours, sprites, map, boss and bases |
| 12 | the shop, with its program and its music |
| 13 | round 8, the ending and its music |
| 14 and 15 | the music of the rounds |

It is an ASCII 8 KB type cartridge. The program is always in view and only the last window changes.

## Three things it does well

- The game takes a turn every three frames, more or less, but **the shots move in the interrupt**, 60 times a second (`interrupcion`, 0x40B7).
- The MSX only shows four sprites per line. The game starts the list at a different place each time (`vuelca_sprites`, 0x41A3), so the extra ones flicker by turns instead of vanishing.
- The bosses are background tiles: that is why their world is a single colour.

## The other dumps

**Zemina, 1987.** 175 bytes changed: another type of cartridge, and Sega, Pony and the copyright are gone from the title. The game is the same.

![Zemina's title](imagenes/volcado_zemina_portada.png)

**Wave's translation.** It only changes the texts, into Spanish.

![the title in Spanish](imagenes/volcado_wave_portada.png)

![the story in Spanish](imagenes/volcado_wave_presentacion.png)

![the shop in Spanish](imagenes/volcado_wave_tienda.png)

**The S.M.A. disk copy, 1989.** The same cartridge in eight files, with an intro of its own.

![the S.M.A. intro](imagenes/volcado_sma_presentacion.png)

**ToughKid's**, 1 MB, adds music for the SFG-05 sound module and does not touch the game. We compared it but did not run it.
