#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Fantasy Zone'
EDITOR = 'Sega'
ANIO = 1986
REPOSITORIO = 'https://github.com/antxiko/FantasyZone-disassembly'
SHA1 = '048737f995eecb1dd8dd341d750efd005267796f'
TAM = 131072
CODIGO = 18504
DATOS = 112568
RUTINAS = 839
INSTRUCCIONES = 8229
COMENTARIOS = 4179


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Fantasy Zone</em> es un juego de Sega de 1986, publicado por Pony Canyon, para MSX. Todos los derechos sobre el '
       'juego siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la '
       'imagen del original no se distribuye.',
 'en': '<em>Fantasy Zone</em> is a 1986 Sega (published by Pony Canyon) game for the MSX. All rights in the game remain with '
       'their holders. This is preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Fantasy Zone - desensamblado comentado',
        'claim': 'Una nave con alas y patas, siete mundos que se dan la vuelta y una tienda. Aqu&iacute; est&aacute;n <b>las '
                 'siete rondas enteras</b>, las 33 formaciones, los siete jefes y la partida completa. Y sus secretos: <b>pulsa '
                 'STOP veinte veces en la portada y vas derecho al final</b>, y <b>gasta una bomba de m&aacute;s y ya no se '
                 'acaban nunca</b>.',
        'ficha': ['Sega - <b>(c) 1986</b>',
                  'publicado por <b>Pony</b>',
                  '<b>MegaROM</b> de 128 KB',
                  '<b>MSX</b>',
                  'Volcado <b>048737f9...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos de la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro. Donde hemos tocado algo para ense&ntilde;arlo, est&aacute; dicho.'},
 'en': {'titulo': 'Fantasy Zone - commented disassembly',
        'claim': 'A ship with wings and legs, seven worlds that wrap around and a shop. Here are <b>the seven rounds whole</b>, '
                 'the 33 formations, the seven bosses and the complete game. And its secrets: <b>press STOP twenty times on the '
                 'title and you go straight to the ending</b>, and <b>spend one bomb too many and they never run out</b>.',
        'ficha': ['Sega - <b>(c) 1986</b>',
                  'published by <b>Pony</b>',
                  '128 KB <b>MegaROM</b>',
                  '<b>MSX</b>',
                  'Dump <b>048737f9...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the ROM's own data</b> "
                 'or from <b>running it</b> on an emulator of ours. Where we changed something to show it, it says so.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'what it is, how it is played and the complete game',
   'qu&eacute; es, c&oacute;mo se juega y la partida completa'),
  ('THE-ROUNDS.html',
   'LAS-RONDAS.html',
   'The rounds',
   'Las rondas',
   'all seven, drawn whole, with their bases',
   'las siete, dibujadas enteras, con sus bases'),
  ('THE-SHOP.html',
   'LA-TIENDA.html',
   'The shop',
   'La tienda',
   'the twelve parts, what they cost and what they do',
   'las doce piezas, lo que cuestan y lo que hacen'),
  ('THE-ENEMIES.html',
   'LOS-ENEMIGOS.html',
   'The enemies',
   'Los enemigos',
   'all of them, and the 33 formations flying',
   'todos, y las 33 formaciones volando'),
  ('THE-BOSSES.html',
   'LOS-JEFES.html',
   'The bosses',
   'Los jefes',
   'the seven, how they shoot and what they take',
   'los siete, c&oacute;mo disparan y cu&aacute;nto aguantan'),
  ('THE-ENDING.html',
   'EL-FINAL.html',
   'The ending',
   'El final',
   'round 8, the snake and who the enemy was',
   'la ronda 8, la culebra y qui&eacute;n era el enemigo'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the ship, the shots, the letters and the sprites',
   'la nave, los disparos, las letras y los sprites'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', '13 tunes and 14 effects', '13 m&uacute;sicas y 14 efectos'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'the story, the ending and the credits',
   'la historia, el final y los cr&eacute;ditos')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the STOP trick, the endless bombs and the leftovers',
   'el truco de STOP, las bombas sin fin y los restos')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'the banks, the figures and the other dumps',
   'los bancos, las cifras y los otros volcados')]]

VIEJAS = {}

LOGOTIPO = 'portada.png'
