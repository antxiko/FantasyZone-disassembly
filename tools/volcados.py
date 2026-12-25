#!/usr/bin/env python3
"""En que se separan los otros volcados del cartucho original. Solo lee la carpeta de volcados (variable VOLCADOS o la de abajo).

Uso:  volcados.py [carpeta]      lista las diferencias; con carpeta, dibuja ademas las pantallas que cambian
"""
import glob
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

BASE = os.environ.get("VOLCADOS") or os.path.expanduser("~/Documents/FERPECT/FERPECT MSX1")
CUALES = (("zemina", "*Zemina*"), ("wave", "*tr es Wave*"), ("toughkid", "*ToughKid*"))
ORIGINAL = F.ROM


def direccion(o):
    k = o >> 13
    return "b%02X:%04X" % (0, o + 0x4000) if k < 4 else "b%02X:%04X" % (k, 0xA000 + (o & 0x1FFF))


def tramos(x):
    t = []
    for i in range(len(ORIGINAL)):
        if x[i] != ORIGINAL[i]:
            if t and i - t[-1][1] <= 8:
                t[-1][1] = i
            else:
                t.append([i, i])
    return t


def fichero(disco, nombre):
    """Un fichero de la raiz de un disco FAT12."""
    w = lambda o: disco[o] | disco[o + 1] << 8                         # noqa: E731
    sector, grupo, res, fats, entradas, por_fat = w(11), disco[13], w(14), disco[16], w(17), w(22)
    raiz = (res + fats * por_fat) * sector
    datos, fat = raiz + entradas * 32, res * sector
    for i in range(entradas):
        e = disco[raiz + 32 * i:raiz + 32 * i + 32]
        if e[:11] == nombre:
            c, x = e[26] | e[27] << 8, b""
            while 2 <= c < 0xFF0:
                x += disco[datos + (c - 2) * grupo * sector:datos + (c - 1) * grupo * sector]
                v = w(fat + c * 3 // 2)
                c = v >> 4 if c & 1 else v & 0xFFF
            return x[:int.from_bytes(e[28:32], "little")]


def sma(dest):
    """Los dos discos: ocho trozos de 16 KB, un BASIC que los carga y una pantalla de presentacion en SCREEN 5 (0x7680, la paleta)."""
    x = None
    for f in sorted(glob.glob(os.path.join(BASE, "**", "Fantasy Zone (*cr SMA*.dsk"), recursive=True)):
        d = open(f, "rb").read()
        j = b"".join(fichero(d, b"FANTASY 0%d " % k)[7:] for k in range(1, 9))
        x = fichero(d, b"FANTASY 09 ")[7:]
        print("%s: %d bytes distintos del cartucho" % (os.path.basename(f), sum(a != b for a, b in zip(j, ORIGINAL))))
    if dest and x:
        from PIL import Image
        a = np.frombuffer(x[:0x6A00], np.uint8)
        im = Image.fromarray(np.stack([a >> 4, a & 15], 1).reshape(212, 256), "P")
        p = x[0x7680:0x76A0]
        im.putpalette(sum(([(p[2 * i] >> 4 & 7) * 255 // 7, (p[2 * i + 1] & 7) * 255 // 7, (p[2 * i] & 7) * 255 // 7] for i in range(16)), []) + [0] * 720)
        im.resize((512, 424), 0).save(os.path.join(dest, "volcado_sma_presentacion.png"))


def main(dest=None):
    sma(dest)
    for n, patron in CUALES:
        fs = [f for f in glob.glob(os.path.join(BASE, "**", "Fantasy Zone (*" + patron[1:] + ".rom"), recursive=True)]
        if not fs:
            print(n, "no esta")
            continue
        x = open(fs[0], "rb").read()
        t = tramos(x)
        print("%s: %d bytes; %d distintos en los primeros 128 KB, en %d tramos" % (n, len(x), sum(x[i] != ORIGINAL[i] for i in range(len(ORIGINAL))), len(t)))
        for a, b in t[:12]:
            print("   %s, %d bytes" % (direccion(a), b - a + 1))
        if not dest or n == "toughkid":
            continue
        import pinta as P
        F.ROM = x
        L = P.letras(F.patrones_titulo(), F.colores_titulo(), 1)
        P.imagen(P.mosaico(np.frombuffer(F.lee(0xBB2A, 0x300), np.uint8).reshape(24, 32), L), 2).save(os.path.join(dest, "volcado_%s_portada.png" % n))
        if n == "wave":
            tx = np.frombuffer(F.lee(0xBAC0, 0x300, 4) + F.lee(0xBAC0, 0x320, 5), np.uint8).reshape(49, 32)
            P.imagen(P.mosaico(tx, L)).save(os.path.join(dest, "volcado_wave_presentacion.png"))
            s = np.frombuffer(F.lee(0xBDE0, 0x220, 4) + F.lee(0xBDE0, 0x220, 5), np.uint8).reshape(17, 64)
            P.imagen(P.mosaico(s, P.letras(F.patrones_tienda(), F.colores_tienda(), 2)), 2).save(os.path.join(dest, "volcado_wave_tienda.png"))
        F.ROM = ORIGINAL


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else None)
