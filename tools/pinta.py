#!/usr/bin/env python3
"""Dibuja con los datos de la ROM (tools/formatos.py), sin ejecutar nada: letras, mapas, sprites. Matrices de indices de color de numpy."""
import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

# colores del TMS9918
PALETA = [(0, 0, 0), (0, 0, 0), (33, 200, 66), (94, 220, 120), (84, 85, 237), (125, 118, 252), (212, 82, 77), (66, 235, 245), (252, 85, 84),
          (255, 121, 120), (212, 193, 84), (230, 206, 128), (33, 176, 59), (201, 91, 186), (204, 204, 204), (255, 255, 255)]


def letras(pat, col, fondo):
    """(256, 8, 8) indices; el color 0 es el fondo."""
    p = np.frombuffer(bytes(pat[:2048]), np.uint8).reshape(256, 8)
    c = np.frombuffer(bytes(col[:2048]), np.uint8).reshape(256, 8)
    bits = np.unpackbits(p[:, :, None], axis=2)
    o = np.where(bits, (c >> 4)[:, :, None], (c & 15)[:, :, None]).astype(np.uint8)
    o[o == 0] = fondo
    return o


def mosaico(filas, L):
    """Una matriz de letras -> pixeles."""
    m = np.array([list(f) for f in filas], np.uint8)
    return L[m].transpose(0, 2, 1, 3).reshape(m.shape[0] * 8, m.shape[1] * 8)


def letras_ronda(r):
    return letras(F.patrones(r), F.colores(r), F.FONDO[r])


def ronda(r):
    return mosaico(F.mapa(r), letras_ronda(r))


def sprite(v, n):
    """El sprite de 16x16 del patron n (en unidades de la SAT) de la tabla v: matriz de 0 y 1."""
    p = np.frombuffer(bytes(v[(n & 0xFC) * 8:(n & 0xFC) * 8 + 32]), np.uint8)
    b = np.unpackbits(p[:, None], axis=1)
    return np.concatenate([b[:16], b[16:]], axis=1)


def pon(img, v, y, x, n, color):
    """Pinta un sprite con su esquina en (y, x) de la imagen; solo donde no se sale."""
    if not color:
        return
    s = sprite(v, n)
    for j, i in zip(*np.nonzero(s)):
        if 0 <= y + j < img.shape[0] and 0 <= x + i < img.shape[1]:
            img[y + j, x + i] = color


def imagen(m, escala=1):
    im = Image.fromarray(np.asarray(m, np.uint8), "P")
    im.putpalette(sum((list(c) for c in PALETA), []) + [0] * (768 - 48))
    return im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im
