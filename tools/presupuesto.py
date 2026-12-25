#!/usr/bin/env python3
"""Ni un byte sin explicar: cada byte de cada modulo es codigo (del trazado) o esta en un rango de datos con nombre
(directiva D de src/bNN.notes). Lista tambien las etiquetas de rutinas llamadas que siguen sin nombre y la parte de
instrucciones comentadas. Sale con 1 si falta algo.
"""
import json
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import cartucho as C  # noqa: E402


def rangos_d(m):
    out = []
    ruta = os.path.join(RAIZ, "src", m + ".notes")
    if os.path.exists(ruta):
        with open(ruta, encoding="utf-8") as f:
            for ln in f:
                p = ln.split(None, 4)
                if len(p) >= 4 and p[0] == "D":
                    out.append((int(p[1], 0), int(p[2], 0), p[3]))
    return out


def huecos(m):
    with open(os.path.join(RAIZ, "work", m + ".trace.json")) as f:
        t = json.load(f)
    o, n, org = C.MODULOS[m]
    ok = bytearray(n)
    for k, a, z in t["blocks"]:
        if k == "c":
            for i in range(a - org, z - org):
                ok[i] = 1
    codigo = sum(ok)
    for a, z, _ in rangos_d(m):
        for i in range(a - org, z - org):
            ok[i] = 1
    out, i = [], 0
    while i < n:
        if ok[i]:
            i += 1
            continue
        j = i
        while j < n and not ok[j]:
            j += 1
        out.append((org + i, org + j))
        i = j
    return out, codigo


def comentarios(m):
    """(instrucciones, comentadas, rutinas llamadas sin nombre) del listado."""
    n = c = 0
    sin = set()
    with open(os.path.join(RAIZ, "src", "fantasyzone_%s.asm" % m), encoding="utf-8") as f:
        lineas = f.readlines()
    for ln in lineas:
        g = re.match(r"^\t(\S[^;]*?)\s*;([0-9a-f]{4})\b(.*)$", ln)
        if not g or ln.startswith("\tdef"):
            continue
        n += 1
        c += ";" in g.group(3)
        h = re.match(r"^call\s+(?:\w+,)?(L_[0-9A-F]{4})$", g.group(1))
        if h:
            sin.add(h.group(1))
    return n, c, sin


def main():
    total = cod = ins = com = faltan = 0
    for m in C.ORDEN:
        hs, k = huecos(m)
        n = sum(z - a for a, z in hs)
        i, c, sin = comentarios(m)
        total, cod, ins, com, faltan = total + n, cod + k, ins + i, com + c, faltan + len(sin)
        print("%s: %5d bytes de codigo, %4d sin explicar en %d tramos; %4d instrucciones, %4d comentadas; "
              "%d rutinas llamadas sin nombre" % (m, k, n, len(hs), i, c, len(sin)))
        for a, z in hs[:40]:
            print("    %04X-%04X %d" % (a, z - 1, z - a))
        if sin:
            print("    sin nombre: " + " ".join(sorted(sin)[:30]))
    print("TOTAL: codigo %d de %d bytes (%.1f %%); sin explicar %d; comentadas %d de %d (%.1f %%); sin nombre %d" % (
        cod, 0x20000, cod * 100 / 0x20000, total, com, ins, com * 100 / max(ins, 1), faltan))
    return 1 if total or faltan else 0


if __name__ == "__main__":
    sys.exit(main())
