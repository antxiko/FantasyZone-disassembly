#!/usr/bin/env python3
"""Los datos del cartucho, leidos como los lee el programa. Cada funcion dice que rutina transcribe.

Sin numpy ni PIL. Uso:  formatos.py            resumen de las ocho rondas
"""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
_f = os.path.join(RAIZ, "fantasyzone.rom")
ROM = open(_f, "rb").read() if os.path.exists(_f) else b""
RONDAS = 8


def dir_rom(d, banco=3):
    """Direccion de la CPU -> desplazamiento en la ROM; `banco` es el que hay en 0xA000."""
    return d - 0x4000 if d < 0xA000 else banco * 0x2000 + d - 0xA000


def lee(d, n, banco=3):
    o = dir_rom(d, banco)
    return ROM[o:o + n]


def b(d, banco=3):
    return ROM[dir_rom(d, banco)]


def w(d, banco=3):
    o = dir_rom(d, banco)
    return ROM[o] | ROM[o + 1] << 8


def s8(x):
    return x - 256 if x > 127 else x


def tiras(d, banco=3):
    """b00:4384. Parejas (valor, cuantos) hasta un cuantos = 0. Devuelve (bytes, donde acaba)."""
    o = ini = dir_rom(d, banco)
    out = bytearray()
    while ROM[o + 1]:
        out += bytes([ROM[o]]) * ROM[o + 1]
        o += 2
    return bytes(out), d + o + 2 - ini


BANCO = [b(0x4546 + r) for r in range(RONDAS)]                   # 0x44FC: el banco de cada ronda
FONDO = [b(0x5520 + r) for r in range(RONDAS)]                   # 0x54F0: el color de fondo (y borde)


def patrones(r):
    """0x44FC / 0x5528: los 256 dibujos de 8x8 de la ronda (los mismos en los tres tercios)."""
    return lee(0xA000, 0x800, BANCO[r])


def colores(r):
    return tiras(0xA800, BANCO[r])[0]


PATRONES_TITULO = (0xB0A2, 3)
PATRONES_TIENDA = (0xA9A0, 0x0C)


def patrones_titulo():
    """b00:4343"""
    return lee(0xB0A2, 0x800)


def colores_titulo():
    return tiras(0xBAB0, 8)[0]


def patrones_tienda():
    """b0C:A7E5"""
    return lee(0xA9A0, 0x800, 0x0C)


def colores_tienda():
    return tiras(0xB1A0, 0x0C)[0]


def mapa(r):
    """b00:57F6: 22 filas de 128 letras; se da la vuelta. La ronda 8 no tiene."""
    if r == 7:
        return None
    m = lee(0xAE80, 0xB00, BANCO[r])
    return [m[128 * f:128 * f + 128] for f in range(22)]


def bases(r):
    """b00:764A: seis fichas de 8 bytes en 0xBA80: vuelta, columna, final, y, vida, donde esta en el mapa y letra que la borra.
    0x5369: alto y ancho en letras."""
    if r == 7:
        return []
    out = []
    alto, ancho = b(0x5369 + 2 * r), b(0x536A + 2 * r)
    for k in range(6):
        f = lee(0xBA80 + 8 * k, 8, BANCO[r])
        d = (f[5] | f[6] << 8) - 0xC000
        out.append(dict(vuelta=f[0], columna=f[1], fin=f[2], y=f[3], vida=f[4], fila_mapa=d // 128, col_mapa=d % 128,
                        letra=f[7], alto=alto, ancho=ancho))
    return out


def fila_vram_sprites(r=None):
    """La tabla de patrones de sprites (0x3800, 0x800 bytes) como queda al entrar en la ronda r: 0x454E, 0x5528 y 0x5E1C."""
    v = bytearray(0x800)
    v[0xA0:0xA0 + 0x240] = lee(0xB84A, 0x240)
    v[0x760:0x800] = lee(0xBA8A, 0xA0)
    if r is not None:
        v[0x300:0x300 + 0x380] = lee(0xAB00, 0x380, BANCO[r])
    return v


# ------------------------------------------------------------------ la nave
def nave_patrones(arriba, abajo):
    """0x5E1C: 32 bytes del cuerpo (0x5E48 + 32 x arriba) y 32 de las patas (0x6008 + 32 x abajo)."""
    return lee(0x5E48 + 32 * arriba, 32), lee(0x6008 + 32 * abajo, 32)


COLOR_NAVE = [(b(0x5C22 + 2 * r), b(0x5C23 + 2 * r)) for r in range(RONDAS)]
VELOCIDAD = [[(s8(b(w(0x5C32 + 2 * m) + 2 * k)), s8(b(w(0x5C32 + 2 * m) + 2 * k + 1))) for k in range(16)] for m in range(5)]
PASO_FONDO = [b(0x6356 + m) for m in range(6)]                   # 0x62D6: cuadros por letra de avance; el 5, sin moverse

# ------------------------------------------------------------------ la tienda
OBJETOS = ["SMALL WINGS", "BIG WINGS", "JET ENGINE", "TURBO ENGINE", "ROCKET ENGINE", "TWIN SHOT", "WIDE BEAM", "LASER BEAM",
           "7 WAY SHOT", "SINGLE BOMB", "TWIN BOMBS", "SMART BOMB", "FIRE BOMB", "HEAVY BOMB"]


def bcd(bs):
    """Tres bytes en BCD, el bajo primero; la pantalla pone un 0 fijo detras."""
    n = 0
    for x in reversed(bs):
        n = n * 100 + (x >> 4) * 10 + (x & 15)
    return n * 10


def tienda():
    """0x544A copia 12 fichas de 11 bytes de 0x546C: objeto, donde se escribe, subida (2, BCD), precio (3, BCD), y, x."""
    out = []
    for k in range(12):
        f = lee(0x546C + 11 * k, 11)
        out.append(dict(objeto=f[0], pantalla=f[1] | f[2] << 8, subida=bcd(f[3:5]), precio=bcd(f[5:8]), y=f[8],
                        x=f[9] | f[10] << 8, tope=b(0xA96C + k, 0x0C)))
    return out


def precios_nave(n=7):
    """b0C:A978: la subida de cada nave comprada sale de 0xA998 (byte alto primero); a partir de la cuarta, nada."""
    p, out = tienda()[11]["precio"], []
    for k in range(n):
        out.append(p)
        if k < 4:
            f = lee(0xA998 + 2 * k, 2, 0x0C)
            p += bcd([f[1], f[0]])
    return out




def umbral(bs):
    """0x67E4 compara byte a byte, de mayor a menor, un dinero en BCD con una tabla que no lo esta (0x0A, 0x0F, 0x1E, 0x3C): el primer
    dinero posible que llega."""
    for n in range(1000000):
        t = "%06d" % n
        if [int(t[i:i + 2], 16) for i in (0, 2, 4)] >= [bs[2], bs[1], bs[0]]:
            return n * 10


GLOBO = [umbral(lee(0x67A4 + 4 * k, 3)) for k in range(16)]      # 0x677A: el dinero que hace salir el globo de la tienda
DANIO = [b(0x74D1 + k) for k in range(9)]                        # 0x7487: lo que quita cada disparo a una base
DANIO_JEFE = [b(0x9947 + k) for k in range(9)]
DANIO_FINAL = [b(0xA871 + k, 0x0D) for k in range(9)]
DISPARO = ["SINGLE BOMB", "TWIN BOMBS", "FIRE BOMB", "SMART BOMB", "HEAVY BOMB", "TWIN SHOT", "WIDE BEAM", "LASER BEAM", "7 WAY SHOT"]
VIDA_JEFE = [b(0x9950 + r) if r not in (1, 2) else b(0x9849 + r) for r in range(7)]
TROZOS_JEFE = {1: b(0x984F + 1), 2: b(0x984F + 2)}
VIDA_FINAL = [b(0xA87A + k, 0x0D) for k in range(9)]

# ------------------------------------------------------------------ dinero y puntos
MONEDA = [bcd(lee(0x567D + 3 * k, 3)) for k in range(10)]        # 0x5647
PUNTOS = [bcd(lee(0x57B5 + 3 * k, 3)) for k in range(6)]         # 0x573F


def moneda_enemigo(r):
    """0x6E1B: que moneda deja un enemigo en la ronda r (0 grande, 1 mediana, 2 pequenia) y cuanto vale (0x648C)."""
    t = b(0x6E98 + r)
    return t, MONEDA[b(w(w(0x64EE) + 2 * t) + r)] if t < 3 else None


def moneda_base(r):
    t = b(0x6EF9 + r)
    return t, MONEDA[b(w(w(0x64F0) + 2 * t) + r)]


def monedas_jefe(r):
    """0x6E3E: la clase sale de una lista de 16 (0x6EAB) de tres en tres; 0x64AF: el valor, de cuatro posibles, por turno."""
    clases = [b(w(0x6EAB + 2 * r) + k) for k in range(16)]
    valores = {t: [MONEDA[b(w(w(0x6511 + 2 * r) + 2 * t) + k)] for k in range(4)] for t in sorted(set(clases))}
    return clases, valores


# ------------------------------------------------------------------ enemigos
def formacion(r, k):
    """0x7174: la formacion k (0 a 7) de la ronda r: [salida, (clase, modo, retraso, ?)...] hasta 0xFF."""
    a = w(0x768C + 16 * r + 2 * k)
    out = dict(dir=a, cuantos=b(a), salida=b(a + 1), enemigos=[])
    a += 2
    while True:
        out["enemigos"].append(tuple(b(a + i) for i in range(4)))
        a += 4
        if b(a) == 0xFF:
            return out


def salidas(lado, k):
    """0x71AE: la lista de (y, x) de salida, segun el lado al que mira la nave (0x7B6C)."""
    return w(w(0x7B6C + 2 * lado) + 2 * k)


def ruta(tipo, sentido=0):
    """0x6F48: por cada tramo, el (dy, dx) que se suma cada cuadro (0x7D62) y cuantos cuadros dura (0x7E72); 0 en la duracion: se da la
    vuelta y sigue."""
    t = w(w(0x7D62 + 2 * sentido) + 2 * tipo)
    d = w(0x7E72 + 2 * tipo)
    return t, d


ENEMIGO_BASE = [b(0x7308 + r) for r in range(7)]                 # 0x72C2: el que sale de las bases


def dibujos_enemigo(tipo, sentido=1):
    """0x6A1E: los cuatro patrones de la animacion; sentido 1 = tabla 0x6A71, 0 = 0x6AFD. 0x6C61: el color."""
    a = w((0x6A71 if sentido else 0x6AFD) + 2 * tipo)
    return [b(a + k) for k in range(4)], b(0x6CC7 + tipo)


# ------------------------------------------------------------------ textos
def texto(bs, tabla=None):
    """El juego de letras del marcador: 0 y 0x2F, hueco; 1 a 0x1A, A a Z; 0x1B a 0x24, 0 a 9."""
    out = ""
    for x in bs:
        if x in (0, 0x2F):
            out += " "
        elif x <= 0x1A:
            out += chr(64 + x)
        elif 0x1B <= x <= 0x24:
            out += chr(48 + x - 0x1B)
        else:
            out += {0x25: "$", 0x26: "!", 0x27: "(", 0x28: ")", 0x29: ".", 0x2A: ":", 0x2B: "?", 0x2C: "(C)", 0x2D: '"', 0x34: ",", 0x35: "/", 0xF4: "-", 0xF5: "-"}.get(x, "<%02X>" % x)
    return out


def texto_tienda(bs):
    """El de la tienda: 0xD0 a 0xE9, A a Z; 0x3F, hueco."""
    out = ""
    for x in bs:
        out += chr(65 + x - 0xD0) if 0xD0 <= x <= 0xE9 else " " if x == 0x3F else {0xF1: "7", 0xEB: "1", 0xEC: "2"}.get(x, "<%02X>" % x)
    return out


if __name__ == "__main__":
    for r in range(RONDAS):
        print("ronda", r + 1, "banco %02X" % BANCO[r], "fondo", FONDO[r], "nave", COLOR_NAVE[r])
        for x in bases(r):
            print("   base", x)
        if r < 7:
            print("   monedas", moneda_enemigo(r), moneda_base(r), monedas_jefe(r))
            for k in range(8):
                f = formacion(r, k)
                print("   %04X %d salida %d" % (f["dir"], f["cuantos"], f["salida"]), ["%02X/%d/%d/%d" % e for e in f["enemigos"]])
    for f in tienda():
        print(OBJETOS[f["objeto"]] if f["objeto"] < 14 else "NAVE", f)
    print(precios_nave(), GLOBO, MONEDA, PUNTOS)
    print("danio", DANIO, DANIO_JEFE, DANIO_FINAL, "vida", VIDA_JEFE, TROZOS_JEFE, VIDA_FINAL)
    print("velocidad", [v[2] + v[8] + v[1] for v in VELOCIDAD], PASO_FONDO)
