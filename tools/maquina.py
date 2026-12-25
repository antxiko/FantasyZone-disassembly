#!/usr/bin/env python3
"""El cartucho ejecutado: un MSX1 (tools/maquina.c, compilado y manejado con ctypes) con la BIOS de un ordenador japones de verdad, 32 KB
que no se distribuyen (variable MSX_BIOS, o la de la carpeta de abajo).

    m = Maquina(); m.enciende(); m.empieza(1)
"""
import ctypes as ct
import hashlib
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402

FUENTE = os.path.join(AQUI, "maquina.c")
with open(FUENTE, "rb") as _f:
    DLL = os.path.join(RAIZ, "work", "maquina_%s.dll" % hashlib.md5(_f.read()).hexdigest()[:8])
GCC = r"C:\msys64\mingw64\bin\gcc.exe"
JAPONESA = "FERPECT/FERPECT MSX1/MSX MSX - Firmware/National Matsushita CF-3300 MSX BIOS + BASIC v1.0 (1984)(Matsushita Electric Industrial)(JP)[MSX1.rom].rom"
CICLOS_CUADRO = 228 * 262
TECLAS = {"graph": (6, 2), "stop": (7, 4), "espacio": (8, 0), "izquierda": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "derecha": (8, 7)}
MANDO = ("arriba", "abajo", "izquierda", "derecha", "boton1", "boton2")

BUCLE = 0x418D                                                          # una vuelta del juego: lo primero tras el halt del bucle principal
NAVES, RONDA, VUELTA, MOTOR, BOMBA, ARMA, TIEMPO, MODO = 0xE212, 0xE213, 0xE214, 0xE2E5, 0xE2E6, 0xE2E7, 0xE2E8, 0xE2F0


def bios():
    for r in (os.environ.get("MSX_BIOS"), os.path.join(os.path.expanduser("~/Documents"), JAPONESA), os.path.join(RAIZ, "..", "..", "..", JAPONESA)):
        if r and os.path.exists(r):
            with open(r, "rb") as f:
                return f.read()[:0x8000]
    return None


class Z(ct.Structure):
    _fields_ = [(n, ct.c_uint16) for n in ("pc", "sp", "ix", "iy")] + [(n, ct.c_uint8) for n in "a f b c d e h l a2 f2 b2 c2 d2 e2 h2 l2 iff im halt r".split()]
    hl = property(lambda s: s.h << 8 | s.l)
    de = property(lambda s: s.d << 8 | s.e)
    bc = property(lambda s: s.b << 8 | s.c)


def biblioteca():
    """tools/maquina.c, compilada si hace falta. Una maquina por proceso."""
    if not os.path.exists(DLL):
        subprocess.check_call([GCC, "-O3", "-march=native", "-shared", "-o", DLL, FUENTE], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
    return ct.CDLL(DLL)


class Maquina:
    def __init__(self, rom=None):
        d = self.d = biblioteca()
        v = self._v = lambda n, t: t.in_dll(d, n)                      # noqa: E731
        self.mem, self.vram, self.vr = v("ram", ct.c_uint8 * 65536), v("vram", ct.c_uint8 * 16384), v("vr", ct.c_uint8 * 8)
        self.teclas, self.z, self.psg = v("teclas", ct.c_uint8 * 16), v("z", Z), v("psg", ct.c_uint8 * 16)
        self.visto, self.leido = v("visto", ct.c_uint8 * 65536), v("leido_de", ct.c_uint8 * 65536)
        self.visto_rom, self.leido_rom, self.banco = v("visto_rom", ct.c_uint8 * 0x20000), v("leido_rom", ct.c_uint8 * 0x20000), v("banco", ct.c_uint8 * 4)
        self._son, self._sont, self._ns = v("sonido", ct.c_uint32 * (1 << 20)), v("sonido_t", ct.c_uint32 * (1 << 20)), v("n_sonido", ct.c_int)
        self._cuadro, self._reloj = v("cuadro", ct.c_int64), v("reloj", ct.c_int64)
        self._para, self._parado = v("para", ct.c_uint8 * 65536), v("parado", ct.c_int)
        self._veces = v("veces", ct.c_int)
        self.palanca, self.palanca2 = v("palanca", ct.c_uint8), v("palanca2", ct.c_uint8)
        b = bios()
        assert b, "hace falta la ROM de una BIOS japonesa de MSX1 (variable MSX_BIOS)"
        ct.memmove(v("bios", ct.c_uint8 * 0x8000), b, 0x8000)
        self.cartucho = v("cartucho", ct.c_uint8 * 0x20000)
        ct.memmove(self.cartucho, (rom or F.ROM)[:0x20000], 0x20000)
        d.prepara()
        self.palanca.value = self.palanca2.value = 0x3F

    cuadro = property(lambda s: s._cuadro.value)
    reloj = property(lambda s: s._reloj.value)

    def w(self, a):
        return self.mem[a] | self.mem[a + 1] << 8

    def cuadros(self, n):
        self.d.corre(n)

    def hasta(self, *dirs, tope=20000):
        """Corre hasta que toque ejecutar una de esas direcciones (si ya esta en ella, hasta la proxima vez) y devuelve cual, o None."""
        for n in dirs:
            self._para[n] = 1
        self.d.corre(tope)
        for n in dirs:
            self._para[n] = 0
        return self._parado.value if self._parado.value >= 0 else None

    def vuelta(self, n=1):
        """n vueltas del bucle principal."""
        self._veces.value = n
        self._para[BUCLE] = 2
        self.d.corre(30 * n + 2000)
        self._para[BUCLE] = 0
        return self._parado.value == BUCLE

    # ------------------------------------------------------------ el teclado y el mando
    def pulsa(self, *que):
        """Esas teclas apretadas, y ninguna mas."""
        for i in range(16):
            self.teclas[i] = 0xFF
        for q in que:
            f, b = TECLAS[q]
            self.teclas[f] &= ~(1 << b) & 0xFF

    def mando(self, *que):
        self.palanca.value = 0x3F & ~sum(1 << MANDO.index(q) for q in que)

    def toca(self, *que, dura=4):
        self.pulsa(*que)
        self.cuadros(dura)
        self.pulsa()
        self.cuadros(dura)

    # ------------------------------------------------------------ arrancar
    def enciende(self):
        """Hasta la portada, con la nave en la primera linea."""
        assert self.hasta(F.w(0x4002)) is not None                     # la BIOS encuentra el cartucho y salta a INIT
        for t, n in ((self.leido, 65536), (self.visto, 65536), (self.visto_rom, 0x20000), (self.leido_rom, 0x20000)):
            ct.memset(t, 0, n)                                         # el arranque del MSX lee toda la memoria: no cuenta
        self._ns.value = 0
        assert self.hasta(0x505D) is not None

    def empieza(self, jugadores=1):
        """De la portada a la primera vuelta de la ronda 1 con la nave en juego."""
        self.vuelta(5)
        if jugadores == 2:
            self.pulsa("abajo")
            self.vuelta(2)
            self.pulsa()
            self.vuelta(2)
        self.toca("espacio")
        while not (self.mem[MODO] == 1 and self.mem[0xE841] == 1):
            assert self.vuelta(1) or True

    def guarda(self):
        """Todo lo que cambia, para volver a este punto."""
        b = (ct.c_uint8 * self.d.estado(None, 1))()
        self.d.estado(b, 1)
        return b

    def recupera(self, e):
        self.d.estado(e, 0)

    def guarda_corto(self):
        b = (ct.c_uint8 * self.d.estado_corto(None, 1))()
        self.d.estado_corto(b, 1)
        return b

    def recupera_corto(self, e):
        self.d.estado_corto(e, 0)

    # ------------------------------------------------------------ lo que se ve y lo que se oye
    def indices(self, sprites=True):
        b = (ct.c_uint8 * (256 * 192))()
        self.d.pantalla(b, int(sprites))
        return bytes(b)

    def bcd(self, a):
        return int("%02x%02x%02x" % tuple(self.mem[a + i] for i in (2, 1, 0))) * 10

    def sonidos(self):
        """[(ciclo, registro, valor)] escritos en el PSG desde la ultima vez."""
        n = self._ns.value
        o = [(self._sont[i], self._son[i] >> 8, self._son[i] & 255) for i in range(n)]
        self._ns.value = 0
        return o


def imagen(indices, escala=1):
    import pinta
    import numpy as np
    return pinta.imagen(np.frombuffer(bytes(indices), np.uint8).reshape(192, 256), escala)
