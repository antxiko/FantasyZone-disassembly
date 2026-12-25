#!/usr/bin/env python3
"""Las musicas y los efectos, sacados ejecutando el motor del cartucho en tools/maquina.py: se le pide el sonido (0x4D39) y se deja que la
interrupcion lo toque, sesenta veces por segundo. Lo que escribe en el PSG va a tools/psg_sintesis.py.

Uso:  sonidos.py <carpeta>
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import maquina as M  # noqa: E402

LAZO = 0xC000                                                         # ei / halt / jr, para esperar cuadros sin que corra el juego
MUSICAS = [("musica_ronda_%d" % (r + 1), 1, (F.b(0x53BB + r), F.w(0x53AB + 2 * r))) for r in range(8)]
MUSICAS += [("musica_tienda", 1, (0x0C, 0xB800)), ("musica_jefe", 5, None), ("musica_jefe_destruido", 3, None), ("musica_game_over", 7, None), ("musica_final", 1, (0x0D, 0xB800))]
EFECTOS = [("fx_disparo", 9), ("fx_bomba", 0x0A), ("fx_moneda", 0x0B), ("fx_golpe", 0x0C), ("fx_base_destruida", 0x0D), ("fx_laser", 0x0E), ("fx_compra", 0x0F),
           ("fx_tiros_jefe_3", 0x10), ("fx_tiros_jefes_1_y_7", 0x11), ("fx_tiros_jefes_2_y_5", 0x12), ("fx_enemigo", 0x13), ("fx_disparo_ancho", 0x14),
           ("fx_sin_uso_0x15", 0x15), ("fx_nave_estalla", 0x16)]


class Motor:
    def __init__(self):
        self.m = M.Maquina()
        self.m.enciende()
        self.base = self.m.guarda()

    def pide(self, n, datos=None):
        m = self.m
        m.recupera(self.base)
        if datos:
            m.mem[0xDA00:0xE200] = list(F.lee(datos[1], 0x800, datos[0]))
        m.mem[LAZO:LAZO + 4] = [0xFB, 0x76, 0x18, 0xFC]
        for r in range(14):                                           # el PSG, como lo deja 0x49CA
            m.psg[r] = 0
        m.psg[7] = 0x98
        z = m.z
        z.sp = 0xF2F0
        m.mem[0xF2F0], m.mem[0xF2F1] = LAZO & 255, LAZO >> 8
        z.a, z.pc, z.halt = n, 0x4D39, 0
        m.hasta(LAZO)
        m.sonidos()

    def cuadro(self):
        """Las escrituras de una interrupcion. 0x40DA es lo que viene detras de la musica."""
        assert self.m.hasta(0x40DA) is not None
        return [(r, v) for _, r, v in self.m.sonidos()]

    def captura(self, n, datos=None):
        """(cuadros, cuadro al que vuelve o None)"""
        self.pide(n, datos)
        out, vistos = [], {}
        while True:
            out.append(self.cuadro())
            mem = self.m.mem
            if n > 8:
                if mem[0xF11A] == 0:
                    return out, None
            elif mem[0xF10F] == 1:
                return out, None
            e = bytes(mem[0xF100:0xF123])
            if n <= 8 and e in vistos:
                return out, vistos[e]
            vistos[e] = len(out)
            assert len(out) < 40000, hex(n)


def piezas():
    return MUSICAS + [(n, k, None) for n, k in EFECTOS]


def main(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    mo = Motor()
    for nombre, n, datos in piezas():
        c, vuelta = mo.captura(n, datos)
        assert not ps.sonido_mudo(c), nombre
        print("%-24s %02X %5d cuadros, %5.1f s%s" % (nombre, n, len(c), len(c) / 60, "" if vuelta is None else ", vuelve al %d (%.1f s de bucle)" % (
            vuelta, (len(c) - vuelta) / 60)), flush=True)
        c, k = ps.desarrolla(c, vuelta)
        ps.a_mp3(ps.sintetiza(c + [[]] * (0 if k else 12), 60, {7: 0x9C if n < 9 else 0xB8}), os.path.join(carpeta, nombre + ".mp3"), k)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web")
