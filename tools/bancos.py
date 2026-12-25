#!/usr/bin/env python3
"""Traza el cartucho entero, modulo a modulo, resolviendo las llamadas que cruzan el mapper.

Una llamada de b00 a 0xA000-0xBFFF va al banco puesto antes en la misma rutina (`ld a,n / ld (0x7800),a`), al de
cartucho.BANCO_A_MANO, o al 3, que es el de casa. Se repite hasta que no aparece ninguna entrada nueva.

Uso:  bancos.py            traza y escribe work/<mod>.{blocks,trace.json}
      bancos.py llamadas   cada llamada que cruza el mapper, con su banco y como se ha sabido
      bancos.py externos   los destinos fuera de todo modulo (BIOS, RAM)
      bancos.py ciegos     los saltos indirectos
"""
import json
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import cartucho as C  # noqa: E402
import z80trace as Z  # noqa: E402


def rom():
    with open(os.path.join(RAIZ, C.ROM), "rb") as f:
        return f.read()


def lee(ruta):
    ents, saltos, tablas = [], {}, []
    if os.path.exists(ruta):
        for ln in open(ruta, encoding="utf-8"):
            p = ln.split("#")[0].split()
            if not p:
                continue
            if p[0] == "!skip":
                saltos[int(p[1], 0)] = int(p[2], 0)
            elif p[0] == "!tabla":            # !tabla DIR N [banco]: N punteros a codigo
                tablas.append((int(p[1], 0), int(p[2], 0), int(p[3], 16) if len(p) > 3 else None))
            else:
                ents.append(int(p[0], 0))
    return ents, saltos, tablas


FICHERO = {m: lee(os.path.join(RAIZ, "src", m + ".entries")) for m in C.ORDEN}


def dueno(dst, banco):
    """El modulo de dst, con `banco` en la ventana 0xA000; None si es BIOS o RAM."""
    if 0x4000 <= dst < 0xA000:
        return "b00"
    if 0xA000 <= dst < 0xC000 and banco is not None:
        return "b00" if banco < 4 else "b%02X" % banco
    return None


def traza(d, m, extra, datos=()):
    a, n, org = C.MODULOS[m]
    ents, saltos, _ = FICHERO[m]
    ajenos = [pc for (mm, pc), b in C.BANCO_A_MANO.items() if mm == m == "b00" and b > 3] + list(AJENOS[m])
    t = Z.Tracer(d[a:a + n], org, nocode=list(datos), saltos=saltos, ajenos=ajenos)
    t.trace(ents + sorted(extra))
    return t


AJENOS = {m: set() for m in C.ORDEN}


def banco_de(m, t, pc, dst):
    """(banco, como) que hay en 0xA000 en la instruccion pc de m."""
    if (m, pc) in C.BANCO_A_MANO:
        return C.BANCO_A_MANO[(m, pc)], "a mano"
    if m != "b00":
        return int(m[1:], 16), "el mismo"
    previas = sorted(a for a in t.starts if pc - 0x40 <= a < pc)
    for a in reversed(previas):
        op = t.byte(a)
        if op == 0x32 and t.word(a + 1) == C.REG:
            if t.byte(a - 2) == 0x3E and a - 2 in t.starts:
                return t.byte(a - 1), "puesto en %04X" % a
            return None, "calculado en %04X" % a
        if op in (0xC9, 0xC3, 0x18, 0xE9):
            break
    return 3, "el de casa"


def todo():
    d = rom()
    extra = {m: set() for m in C.ORDEN}
    datos = {m: set() for m in C.ORDEN}
    for m in C.ORDEN:
        for a, n, bb in FICHERO[m][2]:
            datos[m].add((a, a + 2 * n))
            for i in range(n):
                o = C.MODULOS[m][0] + a - C.MODULOS[m][2] + 2 * i
                w = d[o] | d[o + 1] << 8
                dm = dueno(w, bb if bb is not None else 3 if m == "b00" else int(m[1:], 16))
                if dm:
                    extra[dm].add(w)
    while True:
        ts = {m: traza(d, m, extra[m], datos[m]) for m in C.ORDEN}
        nuevas = 0
        t = ts["b00"]                         # llamadas de b00 a su propia ventana 0xA000 con otro banco puesto
        for pc in sorted(t.starts):
            if t.byte(pc) in (0xC3, 0xCD) or t.byte(pc) in Z.JP_CC or t.byte(pc) in Z.CALL_CC:
                dst = t.word(pc + 1)
                if 0xA000 <= dst < 0xC000 and pc < 0xA000 and pc not in AJENOS["b00"]:
                    b = banco_de("b00", t, pc, dst)[0]
                    if b is not None and b > 3:
                        AJENOS["b00"].add(pc)
                        nuevas += 1
        for m in C.ORDEN:
            for pc, dst in ts[m].externos:
                dm = dueno(dst, banco_de(m, ts[m], pc, dst)[0])
                if dm and dm != m and dst not in extra[dm]:
                    extra[dm].add(dst)
                    nuevas += 1
        if not nuevas:
            return d, ts, extra, datos


def main(argv):
    d, ts, extra, datos = todo()
    que = argv[1] if len(argv) > 1 else ""
    for m in C.ORDEN:
        t = ts[m]
        if que == "llamadas":
            for pc, dst in sorted(t.externos):
                if 0x4000 <= dst < 0xC000:
                    b, como = banco_de(m, t, pc, dst)
                    print("%s:%04X -> %s:%04X   (%s)" % (m, pc, dueno(dst, b), dst, como))
        elif que == "externos":
            for pc, dst in sorted(t.externos):
                if not 0x4000 <= dst < 0xC000:
                    print("%s:%04X -> %04X" % (m, pc, dst))
        elif que == "ciegos":
            for a, k in t.blind:
                print("%s:%04X %s" % (m, a, k))
        if que:
            continue
        pre = os.path.join(RAIZ, "work", m)
        bl = t.blocks()
        Z.write_z80dasm_blocks(bl, pre + ".blocks")
        r = t.report()
        with open(pre + ".trace.json", "w") as f:
            json.dump(dict(report=r, entries=sorted(t.entries), blind=[[hex(a), k] for a, k in t.blind],
                           params=t.params, externos=t.externos, blocks=[[k, a, b2] for k, a, b2 in bl]), f, indent=1)
        print("%-4s org %#06x  codigo %5d (%5.1f %%)  ciegos %d  entradas de fuera %d" % (
            m, C.MODULOS[m][2], r["code_bytes"], r["coverage"] * 100, r["blind_jumps"], len(extra[m])))


if __name__ == "__main__":
    main(sys.argv)
