"""Las variables del juego en la RAM y los campos de sus fichas, segun quien las escribe y quien las lee. Lo usa tools/anota.py."""

VARIABLES = {
    0xF3EB: "color del borde y del fondo (BDRCLR)", 0xF3E0: "copia de R#1 (RG1SAV)", 0xF3C7: "las direcciones de SCREEN 2 (GRPNAM...)",
    0xFD9A: "H.KEYI", 0xFD9B: "destino de H.KEYI", 0xFCC1: "EXPTBL",
    0xE200: "el truco de STOP", 0xE201: "veces que se ha pulsado STOP", 0xE202: "record", 0xE203: "record, cifras medias", 0xE205: "puntos del jugador 1",
    0xE208: "puntos del jugador 2", 0xE20B: "dinero del jugador 1", 0xE20E: "dinero del jugador 2",
    0xE211: "partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca", 0xE212: "naves de reserva", 0xE213: "ronda (0 a 7)",
    0xE214: "1: la vuelta final de jefes", 0xE215: "objetos que se tienen (14)", 0xE225: "las 12 fichas de la tienda",
    0xE2D9: "subida del precio de la nave", 0xE2DA: "subida del precio de la nave", 0xE2E2: "naves compradas",
    0xE2E5: "motor (0 a 4)", 0xE2E6: "bomba: 0 sencilla, 1 doble, 2 fuego, 3 inteligente, 4 pesada",
    0xE2E7: "arma: 0 doble, 1 ancha, 2 laser, 3 siete tiros", 0xE2E8: "tiempo que le queda al arma (BCD)", 0xE2E9: "cuenta de 28 para el tiempo del arma",
    0xE2EA: "escalon de dinero del globo de la tienda", 0xE2EB: "hay un globo volando", 0xE2EC: "el primer globo de la ronda ya se ha probado",
    0xE2EE: "marcador de partida (0, el de la portada)", 0xE2EF: "ha caido la nave", 0xE2F0: "modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda",
    0xE2F1: "las 6 bases (10 bytes cada una)", 0xE32D: "el disparo corta la presentacion", 0xE331: "la clase de cada linea del menu de piezas",
    0xE332: "la clase de cada linea del menu de piezas",
    0xE341: "el valor de cada linea del menu de piezas", 0xE351: "lineas del menu de piezas", 0xE352: "linea elegida del menu de piezas",
    0xE355: "los datos del otro jugador", 0xE358: "objetos del otro jugador", 0xE368: "la tienda del otro jugador",
    0xE49F: "sprite 0: y de la nave", 0xE4A0: "x de la nave", 0xE4A2: "color de la nave", 0xE4A3: "sprite 1", 0xE4A4: "x del sprite 1",
    0xE4A7: "sprite 2: las bombas", 0xE4AB: "sprite 3", 0xE4AF: "sprite 4: los disparos",
    0xE4CB: "sprite 11: los enemigos", 0xE4CC: "x del sprite 11", 0xE4DB: "sprite 15: los tiros del jefe", 0xE4E7: "sprite 18: las piezas del jefe 3",
    0xE507: "sprite 26: las balas enemigas", 0xE51F: "teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados", 0xE520: "teclas del cuadro anterior",
    0xE521: "hacia donde mira la nave: 1, a la derecha", 0xE527: "1: esta el jefe", 0xE528: "ya no quedan bases", 0xE529: "cuadros hasta el jefe",
    0xE537: "cuenta del paso de la tienda", 0xE538: "columna de la tienda", 0xE539: "tienda: 0 comprar, 1 elegir piezas", 0xE53A: "tienda: 0 montar, 1 dentro, 2 salir",
    0xE53B: "de la tienda", 0xE53D: "turno del reparto de sprites", 0xE53E: "contador del bucle", 0xE53F: "contador del bucle",
    0xE540: "contador del bucle", 0xE541: "de paso", 0xE542: "de paso: y de la pieza", 0xE543: "de paso: x de la pieza", 0xE544: "de paso: estado de la pieza",
    0xE545: "piezas del jefe destruidas", 0xE546: "contador de bases", 0xE547: "queda alguna base", 0xE556: "cifras de los puntos 1", 0xE55C: "cifras de los puntos 2",
    0xE562: "cifras del record", 0xE568: "suma en BCD", 0xE569: "suma en BCD", 0xE56A: "suma en BCD", 0xE574: "cuadros hasta el paso del decorado",
    0xE575: "columna del decorado", 0xE57C: "hacia donde corre el decorado", 0xE57D: "el decorado acaba de moverse", 0xE580: "bufer de la pantalla (22 filas)",
    0xE840: "ficha de la nave", 0xE841: "nave: 0 colocar, 1 volando, 2 estallando", 0xE842: "motor de la nave",
    0xE850: "fichas de enemigos y monedas (20 de 32 bytes)", 0xEAF0: "fichas de las bombas (2 de 16)", 0xEAE0: "una ficha antes de las bombas",
    0xEB10: "fichas de los disparos (7 de 16)", 0xEB80: "balas enemigas (6 de 8)", 0xEBB0: "siguiente formacion", 0xEBB1: "cuadros desde la formacion",
    0xEBB4: "enemigos de base vivos", 0xEBB5: "cuadros desde el ultimo enemigo de base", 0xEBBC: "ficha del enemigo que se mira", 0xEBBE: "sprite del enemigo que se mira",
    0xEBC0: "caja del choque: y menor", 0xEBC1: "caja del choque: y mayor", 0xEBC2: "caja del choque: x menor", 0xEBC3: "caja del choque: x mayor",
    0xEBC4: "turno de las monedas del jefe", 0xEBC6: "disparos por mirar", 0xEBC7: "la bomba de fuego arde", 0xEBC8: "llamas apagadas",
    0xEBC9: "portada: ya esta montada", 0xEBCA: "portada: que se ha elegido", 0xEBCB: "portada: cuadros sin tocar nada", 0xEBCC: "portada: ya se ha preparado", 0xEBCD: "portada: ya esta la pantalla",
    0xEBCE: "portada: y del cursor", 0xEBD2: "cuadros hasta poder soltar otra bomba", 0xEBD3: "y de quien dispara", 0xEBD4: "x de quien dispara",
    0xEBDB: "la nave esta parada en el centro", 0xEBDD: "final: columnas que han entrado", 0xEBDE: "final: columnas por pintar", 0xEBDF: "final: ya ha entrado", 0xEBE0: "final: columna de la pantalla",
    0xEBE2: "final: columna del dibujo", 0xEBE4: "final: cuadros", 0xEBE5: "final: cuadros del destello", 0xEBE7: "final: dibujo del destello", 0xEBE8: "final: a los creditos",
    0xEBE9: "jefe: 1 vivo, 2 destruido", 0xEBEA: "jefe: las monedas ya han salido", 0xEBEB: "jefe: estado, y cuadros que quedan de monedas", 0xEBEC: "y del jefe", 0xEBED: "x del jefe",
    0xEBF6: "color del jefe (sube con el dano)", 0xEBFA: "dano que lleva el jefe", 0xEC02: "dano desde el ultimo cambio de color",
    0xEC09: "de paso", 0xEC0A: "de paso", 0xEC0B: "de paso", 0xEC0C: "de paso", 0xEC0D: "de paso", 0xEC0E: "de paso", 0xEC0F: "de paso", 0xEC13: "el dibujo del jefe",
    0xECF3: "sprites guardados al entrar en la tienda", 0xED7B: "culebra de la ronda 8", 0xED7D: "ronda 8: 0 montar, 1 culebra, 2 final",
    0xED81: "los 32 trozos de la nave", 0xEE21: "la nave ya ha estallado", 0xEE22: "trozos apagados", 0xEE23: "y del estallido", 0xEE24: "x del estallido",
    0xEE26: "jefe 3: que pieza late", 0xEE27: "jefe 3: hay tiros", 0xEE29: "turno de los valores y tiros", 0xEE2A: "columna de tiros", 0xEE2B: "ya se ha cambiado de columna",
    0xEE2D: "tiros por repasar", 0xEE2E: "piezas por repasar", 0xEE2F: "bolas por repasar", 0xEE30: "jefe 6: cuadros desde el ultimo tiro", 0xEE31: "jefe 6: turno",
    0xEE32: "tiros perdidos", 0xEE33: "bolas repartidas", 0xEE35: "las bolas ya estan repartidas", 0xEE38: "tiros perdidos", 0xEE39: "tiros recolocados", 0xEE3A: "tiros perdidos",
    0xEE3C: "turno de la salida de las bolas", 0xEE3D: "hay tiros del jefe", 0xEE3E: "los tiros ya han vuelto a salir", 0xEE3F: "piezas del jefe (9 de 16)", 0xEECF: "tiros del jefe (15 de 16)",
    0xF00F: "turno de la salida de las bolas", 0xF010: "tiro que se recoloca", 0xF011: "la culebra: donde esta la cabeza en el bufer", 0xF013: "la culebra: cuadros", 0xF014: "la culebra: orden",
    0xF015: "la culebra: pasos de la orden", 0xF016: "la culebra ha llegado", 0xF017: "la culebra va hacia atras", 0xF01C: "creditos: cuadros", 0xF01D: "creditos: filas", 0xF01E: "creditos: acabados", 0xF01F: "creditos: por donde van",
    0xF021: "creditos: en marcha", 0xF022: "presentacion: en marcha", 0xF023: "presentacion: por donde va", 0xF025: "presentacion: acabada", 0xF026: "presentacion: cuadros", 0xF027: "presentacion: filas",
    0xF028: "1: toca la presentacion", 0xF02A: "la pantalla del jefe esta lista", 0xF02C: "cortina: fase", 0xF02D: "cortina: cuadros", 0xF02E: "cortina: anillo", 0xF02F: "cortina: lado de arriba",
    0xF031: "cortina: lado de abajo", 0xF033: "cortina: lado izquierdo", 0xF035: "cortina: lado derecho", 0xF037: "cortina: largo", 0xF038: "cortina: letra",
    0xF03C: "color al pasar por un objeto", 0xF03D: "turno de las monedas de enemigos", 0xF03E: "la nave anda por el suelo: el decorado espera", 0xF03F: "la nave esta posada", 0xF040: "dibujo del disparo", 0xF041: "dibujo de la bomba",
    0xF042: "efecto pendiente", 0xF043: "pausa", 0xF044: "STOP recien pulsado", 0xF045: "disparo recien pulsado", 0xF046: "dano que lleva la culebra", 0xF04A: "cuadros hasta que pueda salir otro globo",
    0xF04E: "cascadas: cuadros", 0xF04F: "cascadas: dibujo",
    0xF100: "patron del canal A", 0xF102: "patron del canal B", 0xF106: "patron del canal C", 0xF108: "cuadros de la nota", 0xF109: "volumen del canal A", 0xF10B: "volumen del canal B",
    0xF10D: "volumen del canal C", 0xF10F: "1: la musica calla", 0xF110: "orden de patrones del canal A", 0xF112: "orden de patrones del canal B", 0xF116: "orden de patrones del canal C",
    0xF119: "efecto acabado", 0xF11A: "efecto: 1 empieza, 2 suena", 0xF11B: "numero del efecto", 0xF11C: "por donde va el efecto", 0xF11E: "hay ritmo", 0xF11F: "musica que suena",
    0xF120: "marca de la musica: 1 se acaba, 2 vuelve", 0xF121: "la musica se ha acabado", 0xF122: "cuadros por nota",
    0xC000: "mapa de la ronda", 0xCB00: "la tienda, o el dibujo del jefe", 0xD000: "sonidos comunes", 0xDA00: "la musica de la ronda", 0xD4D3: "musicas comunes", 0xC300: "presentacion, texto", 0xC600: "presentacion, texto", 0xC2C0: "creditos", 0xCD20: "la tienda, abajo",
    0xDA01: "volumen del canal A de la musica", 0xDA02: "volumen del canal B de la musica", 0xDA03: "volumen del canal C de la musica",
    0xD4D4: "volumen A de la musica 3", 0xD4D5: "volumen B de la musica 3", 0xD4D6: "volumen C de la musica 3", 0xD4E3: "cuadros por nota de la musica 5",
    0xD4E4: "volumen A de la musica 5", 0xD4E5: "volumen B de la musica 5", 0xD4E6: "volumen C de la musica 5", 0xD553: "cuadros por nota de la musica 7",
    0xD554: "volumen A de la musica 7", 0xD555: "volumen B de la musica 7", 0xD556: "volumen C de la musica 7",
}

SPRITE = {0: "y", 1: "x", 2: "patron", 3: "color", 4: "y de las patas", 5: "x de las patas", 6: "patron de las patas", 7: "color de las patas"}
NAVE = {0: "la nave esta en juego", 1: "estado: 0 colocar, 1 volando, 2 estallando", 2: "motor", 3: "y anterior", 4: "x anterior", 7: "dibujo de la pareja", 8: "cuadros del dibujo",
        9: "cuadros del paso", 0x0B: "el decorado corre a medio gas", 0x0C: "vuelve al centro", 0x0D: "paso hacia el centro", 0x0E: "teclas del paso anterior"}
ENEMIGO = {0: "0 libre, 1 vivo, 2 estallando", 1: "clase (0 a 2, monedas; 2E y 2F, globos)", 2: "sentido", 3: "corre con el decorado", 4: "dispara: 1 le toca, 2 ya lo ha hecho", 5: "estado",
           6: "dibujo de la animacion", 7: "cuadros del dibujo", 8: "banda de altura en que cayo", 9: "cuadros de la moneda", 0x0A: "ya tiene ruta", 0x0B: "cuadros del tramo",
           0x0C: "lo que dura el tramo", 0x0D: "tramo de la ruta", 0x10: "clase de verdad de la moneda", 0x11: "la clase esta prestada", 0x19: "salio de una base"}
BASE = {0: "base: 0 destruida, 1 en pantalla, 2 fuera", 1: "se ve a los dos lados de la costura del mapa", 2: "primera columna en que se ve", 3: "columna en que vuelve a verse", 4: "y de la base", 5: "x de la base",
        6: "donde esta en el mapa", 7: "donde esta en el mapa", 8: "letra que la borra", 9: "vida"}
TIENDA = {0: "queda a la venta", 1: "objeto", 2: "donde se escribe", 3: "donde se escribe", 4: "subida del precio", 5: "subida del precio", 6: "precio", 7: "precio", 8: "precio", 9: "y del objeto",
          0x0A: "x del objeto", 0x0B: "x del objeto", 0x0C: "cuantos se llevan", 0x0D: "comprados desde el principio"}
DISPARO = {0: "disparo: 0 libre, 1 en vuelo, 2 a borrar", 1: "que disparo es (para el danio)", 2: "bomba", 3: "arma", 4: "paso en y", 5: "paso en x", 6: "sentido", 7: "cuadros", 8: "punto de la caida", 9: "sentido ya tomado"}
BALA = {0: "bala en vuelo", 1: "direccion ya calculada", 7: "direccion (0 a 15)"}
JEFE = {0: "jefe: 0 colocar, 1 vivo, 2 destruido", 1: "ronda", 2: "estado", 3: "y", 4: "x", 6: "donde se pinta en el bufer", 7: "donde se pinta en el bufer", 8: "paso en y", 9: "paso en x",
        0x0A: "cuadros del dibujo", 0x0B: "punto de la animacion", 0x0C: "dibujo", 0x0D: "color por el danio", 0x12: "tramo del vuelo", 0x13: "cuadros del tramo"}
PIEZA = {0: "pieza: 1 viva, 2 destruida", 1: "0 colocar, 1 en juego, 2 perdida", 2: "punto de la vuelta", 3: "dibujo", 4: "golpes", 5: "cuadros", 6: "danio que lleva"}
TIRO = {0: "tiro: 0 libre, 1 en vuelo, 2 fuera", 1: "ya tiene direccion", 2: "tercio en que esta la nave", 3: "camino elegido", 4: "paso en y", 5: "paso en x, o punto del camino", 6: "dibujo", 7: "cuadros del dibujo",
        8: "bola: 0 colocar, 1 espera, 2 vuela, 3 aparcada", 9: "cuadros que espera", 0x0A: "tanda"}
TROZO = {0: "trozo: 0 espera, 1 vuela, 2 a borrar, 3 borrado", 1: "direccion (0 a 15)", 2: "cuadros que espera", 3: "cuadros del paso", 4: "pasos que le quedan"}

# (modulo, desde, hasta) -> campos de ix, campos de iy
RANGOS = [
    ("b00", 0x52DE, 0x52F1, TIENDA, None), ("b00", 0x530B, 0x5369, BASE, None), ("b00", 0x544A, 0x546C, TIENDA, None),
    ("b00", 0x58CC, 0x594F, NAVE, SPRITE), ("b00", 0x595A, 0x5A36, TROZO, SPRITE), ("b00", 0x5A53, 0x5C22, NAVE, SPRITE),
    ("b00", 0x648C, 0x64EE, ENEMIGO, None), ("b00", 0x655C, 0x657E, DISPARO, None), ("b00", 0x657E, 0x65D6, ENEMIGO, None), ("b00", 0x65D6, 0x6722, TIENDA, None),
    ("b00", 0x681C, 0x68AA, ENEMIGO, SPRITE), ("b00", 0x68AA, 0x68B6, BASE, None), ("b00", 0x68B6, 0x6A71, ENEMIGO, SPRITE), ("b00", 0x6C61, 0x6C97, ENEMIGO, SPRITE),
    ("b00", 0x6D0D, 0x6DAF, DISPARO, SPRITE), ("b00", 0x6DAF, 0x708D, ENEMIGO, SPRITE), ("b00", 0x708D, 0x7154, BALA, SPRITE), ("b00", 0x7174, 0x725E, ENEMIGO, SPRITE),
    ("b00", 0x725E, 0x7292, BASE, None), ("b00", 0x7292, 0x73AF, ENEMIGO, SPRITE), ("b00", 0x73AF, 0x73E9, None, SPRITE), ("b00", 0x73E9, 0x7426, DISPARO, SPRITE), ("b00", 0x7426, 0x768C, BASE, SPRITE),
    ("b00", 0x9116, 0x9600, DISPARO, SPRITE), ("b00", 0x966F, 0x96F9, None, SPRITE), ("b00", 0x96F9, 0x9760, PIEZA, SPRITE), ("b00", 0x9760, 0x9947, DISPARO, SPRITE), ("b00", 0x998B, 0x99D7, None, SPRITE),
    ("b00", 0x99F3, 0x9A43, ENEMIGO, SPRITE), ("b00", 0x9A8D, 0xA017, JEFE, None), ("b00", 0xA3D7, 0xA5DA, PIEZA, SPRITE), ("b00", 0xA640, 0xAC52, TIRO, SPRITE),
    ("b0C", 0xA000, 0xA04C, TIENDA, None), ("b0C", 0xA04C, 0xA12E, None, SPRITE), ("b0C", 0xA489, 0xA6A2, TIENDA, SPRITE), ("b0C", 0xA867, 0xA96C, TIENDA, None), ("b0C", 0xA6FB, 0xA704, TIENDA, None), ("b0C", 0xA704, 0xA70A, TIENDA, None),
    ("b0D", 0xA6B6, 0xA768, NAVE, SPRITE), ("b0D", 0xA768, 0xA7A9, SPRITE, SPRITE), ("b0D", 0xA7A9, 0xA871, DISPARO, SPRITE),
]
