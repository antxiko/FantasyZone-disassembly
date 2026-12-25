#!/usr/bin/env python3
"""Compone src/bNN.notes = src/bNN.mano + lo que se puede anotar solo, donde no haya ya un comentario a mano:

- las llamadas y saltos a una rutina con nombre, con su primera frase;
- cada variable de tools/variables.py que aparece de operando, y cada tabla de datos con nombre;
- cada (ix+n) / (iy+n) con el nombre del campo, en los tramos de variables.RANGOS;
- el modismo de leer una palabra de una tabla.

Uso:  anota.py
"""
import json
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import cartucho as C  # noqa: E402
import variables as V  # noqa: E402

INI = "# --- lo que sigue lo pone tools/anota.py ---"
RE_INS = re.compile(r"^\t(\S[^;]*?)\s*;([0-9a-f]{4})\b")
BIOS = {0x4D: "WRTVRM: una letra", 0x56: "FILVRM", 0x5C: "LDIRVM", 0x53: "SETWRT: direccion de escritura", 0x62: "CHGCLR: pone el borde", 0x41: "DISSCR: pantalla apagada",
        0x44: "ENASCR: pantalla encendida", 0x72: "INIGRP: SCREEN 2", 0x141: "SNSMAT", 0x138: "RSLREG", 0x24: "ENASLT", 0x132: "CHGCAP", 0x13E: "RDVDP: da por atendida la interrupcion",
        0x93: "WRTPSG", 0x96: "RDPSG"}


def mano(m):
    p = os.path.join(RAIZ, "src", m + ".mano")
    return open(p, encoding="utf-8").read().splitlines() if os.path.exists(p) else []


def lee_nombres():
    eti, dat = {}, {}
    for m in C.ORDEN:
        for ln in mano(m):
            p = ln.split(None, 4)
            if p and p[0] == "L":
                desc = ln.split(None, 3)[3] if len(p) > 3 else ""
                eti[(m, int(p[1], 0))] = (p[2], re.split(r"[:;.(]", desc)[0].strip())
            elif p and p[0] == "D":
                dat[(m, int(p[1], 0))] = (p[3], re.split(r"[:;.(]", p[4])[0].strip() if len(p) > 4 else "")
    return eti, dat


def instrucciones(m):
    d = json.load(open(os.path.join(RAIZ, "work", m + ".trace.json")))
    del d
    out = []
    for ln in open(os.path.join(RAIZ, "src", "fantasyzone_%s.asm" % m), encoding="utf-8"):
        g = RE_INS.match(ln)
        if g and not ln.startswith("\tdef"):
            out.append((int(g.group(2), 16), re.sub(r"\s+", " ", g.group(1))))
    return out


def busca(tabla, m, a):
    if 0x4000 <= a < 0xA000:
        return tabla.get(("b00", a))
    return tabla.get((m, a))


def main():
    eti, dat = lee_nombres()
    por_nombre = {n: a for (m, a), (n, _) in eti.items()}
    total = 0
    for m in C.ORDEN:
        notas = mano(m)
        hechos = {int(ln.split()[1], 0) for ln in notas if ln.startswith("C ")}
        auto = {}
        ins = instrucciones(m)
        for i, (a, t) in enumerate(ins):
            if a in hechos:
                continue
            txt = None
            g = re.match(r"^(call|jp|jr|djnz) (?:(?:n?z|n?c|p|m|p[oe]),)?(\w+)$", t)
            if g:
                s = g.group(2)
                h = re.match(r"^(?:L_([0-9A-F]{4})|0?([0-9a-f]{4})h|l([0-9a-f]{4})h)$", s)
                dst = int(next(x for x in h.groups() if x), 16) if h else por_nombre.get(s)
                if dst is not None and dst < 0x4000 and dst in BIOS:
                    txt = BIOS[dst]
                elif dst is not None:
                    n = busca(eti, m, dst)
                    if n and (g.group(1) == "call" or g.group(1) == "jp" and abs(dst - a) > 0x40):
                        txt = "%s: %s" % n if n[1] else n[0]
                    elif n and "," in t:
                        txt = n[1]
            else:
                h = re.search(r"\((i[xy])\+0?([0-9a-f]+)h\)", t)
                if h:
                    for mm, x, y, fx, fy in V.RANGOS:
                        if mm == m and x <= a < y:
                            f = fx if h.group(1) == "ix" else fy
                            n = int(h.group(2), 16)
                            if f and n in f:
                                txt = f[n]
                            break
                h = re.search(r"\b0([0-9a-f]{4})h\b", t)
                if not txt and h and not re.match(r"^(add|sbc) ", t):
                    v = int(h.group(1), 16)
                    if v in V.VARIABLES and (v >= 0xC000):
                        txt = V.VARIABLES[v]
                    else:
                        n = busca(dat, m, v)
                        if n and t.startswith("ld ") and v >= 0x4000:
                            txt = n[1] or n[0]
                h = re.match(r"^ld (?:hl|de|bc|ix|iy),(\w+)$", t)
                if not txt and h and h.group(1).startswith(("DATA_", "L_")):
                    pass
            if txt:
                auto[a] = txt
        # leer una palabra de una tabla: ... add hl,de / ld e,(hl) / inc hl / ld d,(hl) [/ ex de,hl]
        for i in range(len(ins) - 3):
            t = [x[1] for x in ins[i:i + 4]]
            if t[0] == "add hl,de" and t[1] == "ld e,(hl)" and t[2] == "inc hl" and t[3] == "ld d,(hl)" and ins[i + 3][0] not in hechos:
                auto.setdefault(ins[i + 3][0], "DE = la entrada de la tabla")
            if t[0] == "ldir" or t[1] == "ldir":
                k = i if t[0] == "ldir" else i + 1
                antes = [x[1] for x in ins[max(0, k - 5):k]]
                if ins[k][0] not in hechos and any(re.match(r"^ld \(hl\),000h$", x) for x in antes):
                    auto.setdefault(ins[k][0], "todo el bloque, a cero")
                elif ins[k][0] not in hechos and any(x.startswith("ld de,0") for x in antes):
                    auto.setdefault(ins[k][0], "de HL a DE, entero")
            if t[0] == "add hl,de" and t[1] == "ld a,(hl)" and ins[i + 1][0] not in hechos:
                auto.setdefault(ins[i + 1][0], "lo que dice la tabla")
            if t[0] == "inc hl" and t[1] in ("inc (hl)",) and ins[i + 1][0] not in hechos:
                auto.setdefault(ins[i + 1][0], "la variable de al lado, una mas")
        with open(os.path.join(RAIZ, "src", m + ".notes"), "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(notas + [INI] + ["C %#06x %s" % (a, x) for a, x in sorted(auto.items())]) + "\n")
        total += len(auto)
        if ins:
            print(m, len(ins), "instrucciones,", len(hechos), "a mano,", len(auto), "solos")
    print("total", total)


if __name__ == "__main__":
    main()
