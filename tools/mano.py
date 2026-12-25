#!/usr/bin/env python3
"""Compila las notas a mano: `40ba texto` es la abreviatura de `C 0x40BA texto`. Comprueba que cada direccion sea una instruccion y que no haya
nombres repetidos. Lee work/m00a..d.txt, m0C*.txt y m0D*.txt y escribe src/b00.mano, b0C.mano y b0D.mano."""
import glob
import json
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import bancos as B  # noqa: E402

mal = 0
_, ts, _, _ = B.todo()
for m, pat in (("b00", "m00?.txt"), ("b0C", "m0C*.txt"), ("b0D", "m0D*.txt")):
    out, hechos, nombres = [], set(), {}
    for f in sorted(glob.glob(os.path.join(RAIZ, "work", pat))):
        for ln in open(f, encoding="utf-8"):
            ln = ln.rstrip("\n")
            if re.match(r"^[0-9a-f]{4} ", ln):
                ln = "C 0x" + ln[:4].upper() + ln[4:]
            p = ln.split(None, 3)
            if len(p) > 1 and p[0] in "LC":
                a = int(p[1], 16)
                if a not in ts[m].starts:
                    print("%s: no es instruccion: %s" % (m, ln[:80])); mal += 1
                if (p[0], a) in hechos:
                    print("%s: repetido: %s" % (m, ln[:80])); mal += 1
                hechos.add((p[0], a))
                if p[0] == "L":
                    if p[2] in nombres:
                        print("%s: nombre repetido: %s" % (m, p[2])); mal += 1
                    nombres[p[2]] = a
            out.append(ln)
    open(os.path.join(RAIZ, "src", m + ".mano"), "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
    print(m, len(out), "lineas")
sys.exit(1 if mal else 0)
