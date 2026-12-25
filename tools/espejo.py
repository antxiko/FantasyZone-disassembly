#!/usr/bin/env python3
"""La pantalla de cada vuelta del juego, compuesta desde la ROM con las reglas del listado y cotejada con la VRAM del cartucho ejecutado.

De la maquina solo se toman las variables del juego (que ronda, que columna, donde esta cada sprite...); los dibujos, los colores, los mapas y
los textos salen de tools/formatos.py. `Espejo.vuelta()` corre una vuelta del bucle principal, compone la pantalla y compara las tablas de la
VRAM: letras de la pantalla, dibujos de las letras, colores, dibujos de los sprites y sprites, y el color del borde.

Uso:  espejo.py partida.json     coteja la partida entera
"""
import json
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import maquina as M  # noqa: E402
import pinta  # noqa: E402

A = lambda b: np.frombuffer(bytes(b), np.uint8)                       # noqa: E731
FONDO = F.FONDO
LISA = [F.b(0x9A85 + r) for r in range(8)]
BORDE_JEFE = [F.b(0x476F + r) for r in range(8)]
MAPAS = [np.array([list(f) for f in F.mapa(r)], np.uint8) if r < 7 else None for r in range(8)]
BASES = [F.bases(r) for r in range(8)]
PORTADA = A(F.lee(0xBB2A, 0x300)).copy()
TIENDA = A(F.lee(0xBDE0, 0x220, 4) + F.lee(0xBDE0, 0x220, 5)).reshape(17, 64).copy()
PRESENTA = np.concatenate([np.zeros(0x300, np.uint8), A(F.lee(0xBAC0, 0x300, 4) + F.lee(0xBAC0, 0x320, 5))])
PRESENTA = np.concatenate([PRESENTA, np.zeros(0xC00 - len(PRESENTA), np.uint8)]).reshape(-1, 32)
GIGANTE = A(F.lee(0xAA01, 0x2C0, 0x0D)).reshape(22, 32).copy()


def creditos():
    """b0D:ADB1"""
    o, out = F.dir_rom(0xADD5, 0x0D), bytearray()
    while F.ROM[o] != 0xAA:
        if F.ROM[o] == 0xBB:
            out += bytes(8)
            o += 1
        else:
            out += F.ROM[o:o + 8]
            o += 8
    return A(out).reshape(-1, 32).copy()


CREDITOS = np.concatenate([GIGANTE, creditos()])
JEFE = []
for _r in range(7):
    _al, _an = F.b(0x9F77 + 2 * _r), F.b(0x9F78 + 2 * _r)
    JEFE.append(A(F.lee(0xB980, _al * _an, F.BANCO[_r])).reshape(_al, _an).copy())


def jefe_dibujo(r, cuadro):
    """b00:9DFD: el cuerpo con las doce letras de la animacion."""
    m = JEFE[r].copy()
    p = F.w(0x9E91 + 2 * r)
    if p:
        t = F.w(F.w(0x9ECF + 2 * r) + 2 * cuadro)
        for k in range(12):
            d = F.w(p + 2 * k) - 0xEC13
            m.flat[d] = F.b(t + k)
    return m


def jefe_colores(r, dano, col):
    """b00:9F85: repinta en `col` las letras que cambian con el danio."""
    p = F.w(0xA017 + 2 * r)
    if not dano or not p:
        return
    q = F.w(F.w(0xA29F + 2 * r) + 2 * dano)
    for k in range(F.b(p)):
        d = F.w(p + 2 + 2 * k)
        f = F.w(0xA025 + 2 * F.b(q + k))
        col[d:d + 8] = A(F.lee(f, 8))


MOMENTOS = (0x42C5, 0x5E1C, 0x60D5, 0x60ED, 0x4308, 0x45C1, 0x4690, 0x4318, 0x5502, 0x6692, 0x9A8D)      # donde se para dentro de una vuelta
TABLAS = ("letras", "dibujos", "colores", "dibujos de sprite", "sprites", "borde")


class Espejo:
    def __init__(self, rom=None, coteja=True):
        self.m = M.Maquina(rom)
        self.mem, self.coteja = self.m.mem, coteja
        self.nom, self.pat, self.col = np.zeros(768, np.uint8), np.zeros((3, 2048), np.uint8), np.zeros((3, 2048), np.uint8)
        self.spr, self.sat, self.r7 = np.zeros(2048, np.uint8), np.full(128, 0xC0, np.uint8), 1
        self.quien = self.cascada = None
        self.cotejadas, self.malas, self.sin_cotejar, self.ejemplo = 0, dict.fromkeys(TABLAS, 0), 0, {}
        self.al_esperar = None                                        # si no es None, se llama en cada letrero: f(espejo, cuadros)
        for t, n in (("portada", (F.patrones_titulo, F.colores_titulo)), ("tienda", (F.patrones_tienda, F.colores_tienda))):
            setattr(self, "_" + t, (A(n[0]()).copy(), A(n[1]()[:2048]).copy()))
        self._ronda = [(A(F.patrones(r)).copy(), A(F.colores(r)).copy()) for r in range(8)]

    # ---------------------------------------------------------------- lo que pone cada rutina
    def letras(self, quien):
        """b00:4343, 5528, 44FC y b0C:A7E5: los mismos dibujos y colores en los tres tercios."""
        if quien != self.quien:
            self.quien = quien
            p, c = self._portada if quien == "portada" else self._tienda if quien == "tienda" else self._ronda[quien]
            self.pat[:], self.col[:] = p, c
            self.cascada = None

    def sprites_nuevos(self, r=None):
        """b00:454E y 5528"""
        v = F.fila_vram_sprites(r)
        self.spr[:0x300] = A(v[:0x300])
        self.spr[0x760:] = A(v[0x760:])
        if r is not None:
            self.spr[0x300:0x680] = A(v[0x300:0x680])

    @staticmethod
    def quita_bases(r, estados):
        """b00:74F6 y 5342: las bases destruidas, tapadas en el mapa."""
        g = MAPAS[r].copy()
        for f, e in zip(BASES[r], estados):
            if e == 0:
                for j in range(f["alto"]):
                    d = (f["fila_mapa"] + j) * 128 + f["col_mapa"]
                    g.reshape(-1)[d:d + f["ancho"]] = f["letra"]
        return g

    def cifras(self, d, a=None):
        n = a if a is not None else self.mem[d:d + 3]
        c = []
        for x in (n[2], n[1], n[0]):
            c += [(x >> 4) + 0x1B, (x & 15) + 0x1B]
        for i in range(6):                                            # b00:5732
            if c[i] != 0x1B:
                break
            c[i] = 0x2F
        return c

    def marcador(self, numeros=True):
        """b00:5502 y lo que se pinta encima: 5581, 55C5, 55E4, 5615, 5621, 569B, 666B y 6692."""
        m, n = self.mem, np.full(64, 0x2F, np.uint8)
        if m[M.RONDA] == 7:
            return n
        n[26:29] = A(F.lee(0x55BC, 3))
        n[12] = n[44] = 0x1B
        n[33] = 0x25
        dos = m[0xE211] == 3
        n[1:4] = A(F.lee(0x55C2 if dos else 0x55BF, 3))
        n[30] = 0x1C + m[M.RONDA]
        n[58:64] = A(F.lee(F.w(0x5808 + 2 * min(m[M.NAVES], 6)), 6))
        n[47:54] = A(F.lee(F.w(0x5840 + 2 * m[M.BOMBA]), 7))
        n[15:20] = A(F.lee(F.w(0x586D + 2 * m[M.ARMA]), 5))
        n[6:12] = self.cifras(0xE208 if dos else 0xE205)
        n[38:44] = self.cifras(0xE20E if dos else 0xE20B)
        if numeros:
            n[[22, 23, 54, 55]] = self.numeros
        return n

    def cuenta(self):
        """b00:666B y 6692: lo que le queda al arma y a las bombas; solo se repinta al pasar por aqui."""
        m, n = self.mem, [0x2F] * 4
        if m[M.ARMA]:
            n[0], n[1] = (m[M.TIEMPO] >> 4) + 0x1B, (m[M.TIEMPO] & 15) + 0x1B
        if m[M.BOMBA] >= 2:
            q = m[0xE225 + 16 * (m[M.BOMBA] + 6) + 12]
            if q:
                n[2], n[3] = (0x1C, 0x1B) if q == 10 else (0x2F, (q & 15) + 0x1B)
        self.numeros = n

    def tienda(self, foto):
        """b0C:A4F2, A6FB y A920: las 17 filas de la tienda con sus precios y sus carteles."""
        g = TIENDA.copy()                                             # la primera vuelta ensenia doce veces el mismo dibujo: 0xA01F llama a 0xA6FB sin poner 0xE53E
        p = g.reshape(-1)
        fichas, col = foto["tienda"], self.mem[0xE538]
        for k in range(12):
            f = fichas[16 * k:16 * k + 16]
            d = (f[2] | f[3] << 8) - 0xCB00
            t = 0xA763 if not f[0] else 0xA76D + 10 * (k if self.cartel is None else self.cartel)
            p[d + 0x83:d + 0x88] = A(F.lee(t, 5, 0x0C))
            p[d + 0xC3:d + 0xC8] = A(F.lee(t + 5, 5, 0x0C))
            p[d + 0x1C3:d + 0x1C9] = self.cifras(0, f[6:9])
        self.cartel = None
        self.nom[:] = 0x3F
        self.nom[:64] = self.marcador(False)
        self.nom[128:128 + 17 * 32] = g[:, col:col + 32].reshape(-1)

    def piezas(self):
        """b0C:A12E: las lineas de lo que se tiene."""
        n = self.nom
        n[:] = 0x3F
        n[:64] = self.marcador(False)
        n[0x6A:0x76] = A(F.lee(0xA343, 12, 0x0C))
        n[0xCD:0xEB] = A(F.lee(0xA34F, 30, 0x0C))
        d = 0xED
        for k in range(14):
            if self.mem[0xE215 + k]:
                if k == 5:
                    n[d - 10:d - 2] = A(F.lee(0xA36D, 8, 0x0C))
                if k == 9:
                    n[d - 10:d - 2] = A(F.lee(0xA375, 8, 0x0C))
                n[d:d + 13] = A(F.lee(F.w(0xA37D + 2 * k, 0x0C), 13, 0x0C))
                d += 32

    def jefe(self):
        """b00:9A6B, 9DFD, 9E6A y 9F85: el fondo liso y el cuerpo donde dice su ficha, con los colores de su danio."""
        m, r = self.mem, self.mem[M.RONDA]
        b = np.full(704, LISA[r], np.uint8)
        if self.jefe_vivo:
            cuerpo = jefe_dibujo(r, m[0xEBF5])
            d = m[0xEBEF] | m[0xEBF0] << 8
            for f in range(cuerpo.shape[0]):
                p = (d + 32 * f) & 0xFFFF
                if p + cuerpo.shape[1] <= 704:
                    b[p:p + cuerpo.shape[1]] = cuerpo[f]
            for t in range(3):
                jefe_colores(r, m[0xEBF6], self.col[t])
        self.nom[64:] = b
        self.nom[:64] = self.marcador()

    def culebra(self):
        """b0D:A0F9, A107 y A13D: el campo, el morro y el cuerpo hasta el paso en que va."""
        m, n = self.mem, self.nom
        n[:] = 0x2F
        for k in range(9):
            n[64 + 0xFE + 32 * k], n[64 + 0xFF + 32 * k] = F.b(0xA12B + k, 0x0D), F.b(0xA134 + k, 0x0D)
        p = 64 + 0xE6DE - 0xE580
        t = F.w(0xA22F + 2 * m[0xED7B], 0x0D)
        if m[0xF010]:
            for i in range(m[0xF014] + 1):
                que, pasos = F.b(t + 2 * i, 0x0D), F.b(t + 2 * i + 1, 0x0D)
                if que == 0xFF:
                    break
                for _ in range(pasos if i < m[0xF014] else m[0xF015]):
                    p += F.w(0xA20E + 2 * que, 0x0D) - (0x10000 if F.w(0xA20E + 2 * que, 0x0D) > 0x7FFF else 0)
                    n[p] = 0xD0

    def final(self, foto):
        """b0D:A91D, A999 y A8B2: entra el dibujo, brilla y pasan los creditos."""
        if foto["creditos"]:
            f = foto["creditos_por"]
            self.nom[:] = CREDITOS[f:f + 24].reshape(-1)
            return
        self.nom[:] = 0x2F
        c = foto["columnas"]
        g = self.nom[64:].reshape(22, 32)
        g[:, 31 - c:] = GIGANTE[:, :c + 1]
        if foto["dentro"]:
            g[5:9, 17:21] = A(F.lee(0xACC1 + 16 * foto["destello"], 16, 0x0D)).reshape(4, 4)

    def portada(self):
        self.nom[:] = PORTADA
        for d, a in ((0x22, 0xE205), (0x38, 0xE208), (0x2D, 0xE202)):
            self.nom[d:d + 6] = self.cifras(a)
        self.nom[[0x28, 0x33, 0x3E]] = 0x1B

    def anillo(self, k, letra, abre):
        """b00:45C1 y 4690: un anillo de la cortina."""
        g = self.nom.reshape(24, 32)
        y0, y1, x0, x1 = (11 - k, 12 + k, 11 - k, 20 + k) if abre else (k, 23 - k, k, 31 - k)
        g[y0, x0:x1 + 1] = g[y1, x0:x1 + 1] = letra
        g[y0:y1 + 1, x0] = g[y0:y1 + 1, x1] = letra

    def guarda(self):
        return self.m.guarda(), {k: (v.copy() if isinstance(v, np.ndarray) else v) for k, v in self.__dict__.items()
                                 if k in ("nom", "pat", "col", "spr", "sat", "r7", "quien", "cascada", "c0", "cartel", "numeros", "jefe_vivo")}

    def recupera(self, g):
        self.m.recupera(g[0])
        for k, v in g[1].items():
            setattr(self, k, v.copy() if isinstance(v, np.ndarray) else v)

    # ---------------------------------------------------------------- una vuelta
    def foto(self):
        m = self.mem
        return dict(modo=m[M.MODO], nave=m[0xE841], bases=[m[0xE2F1 + 10 * k] for k in range(6)], tienda=bytes(m[0xE225:0xE2E5]), col_tienda=m[0xE538], que_tienda=m[0xE539], paso_tienda=m[0xE53A],
                    sat=A(m[0xE49F:0xE51F]).copy(), turno=m[0xE53D] & 7, jefe=m[0xE527], jefe_listo=m[0xF02A], preparado=m[0xEBC9], presenta=m[0xF028],
                    presenta_por=(m[0xF023] | m[0xF024] << 8) - 0xC000 if m[0xF022] else 0, r8=m[0xED7D], creditos=m[0xEBE8], jugadores=m[0xE211],
                    creditos_por=((m[0xF01F] | m[0xF020] << 8) - 0xC000) // 32 if m[0xF021] else 0, columnas=min(m[0xEBDD], 31), dentro=m[0xEBDF], destello=m[0xEBE7], creditos_fin=m[0xF01E])

    def sprites_de(self, f):
        """b00:41A3: la tabla sale en dos trozos, empezando cada vez en un sitio."""
        t, s = f["turno"], f["sat"]
        n1, d1 = F.b(0x42C8 + t), F.w(0x42D0 + 2 * t) - 0xE49F
        a2, n2, d2 = F.w(0x42E0 + 2 * t) - 0x1B00, F.b(0x42F0 + t), F.w(0x42F8 + 2 * t) - 0xE49F
        self.sat[:n1] = s[d1:d1 + n1]
        self.sat[a2:a2 + n2] = s[d2:d2 + n2]

    def sigue(self, *dirs):
        r = self.m.hasta(M.BUCLE, *dirs)
        assert r is not None, "el juego no vuelve al bucle"
        return r

    def vuelta(self):
        """De un 0x418D al siguiente. Devuelve si la pantalla era de las que se componen."""
        m, mem = self.m, self.mem
        f = self.foto()
        if m.z.pc != 0x505D:                                          # Maquina.enciende para en mitad de una vuelta
            self.sprites_de(f)
        hecho = None
        while True:
            d = self.sigue(*MOMENTOS)
            if d == M.BUCLE:
                return hecho
            if d == 0x5E1C:
                a, b = F.nave_patrones(m.z.h, m.z.l)
                self.spr[0x20:0x40], self.spr[0x40:0x60] = A(a), A(b)
            elif d == 0x60D5:
                self.spr[0x60:0x80] = A(F.lee(F.w(0x6105 + mem[0xF040]), 32))
            elif d == 0x60ED:
                self.spr[0x80:0xA0] = A(F.lee(F.w(0x6105 + mem[0xF041]), 32))
            elif d == 0x4318:
                self.nom[:], self.sat[:], self.r7 = 0, 0xC0, 1
            elif d == 0x5502:
                self.numeros = [0x2F] * 4
            elif d == 0x6692:
                self.cuenta()
            elif d == 0x9A8D:
                self.jefe_vivo = mem[0xEBE9] != 2
            elif d == 0x4308:
                self.espera(m.w(m.z.sp), m.z.hl)
            elif d == 0x45C1 and mem[0xF02C] == 1:
                self.anillo(mem[0xF02E], 0, False)
                self.r7 = 1
            elif d == 0x4690 and mem[0xF02C] == 3:
                self.anillo(mem[0xF02E], LISA[mem[M.RONDA]], True)
                if mem[0xF02E] == 11:
                    self.r7 = BORDE_JEFE[mem[M.RONDA]]
            elif d == 0x42C5:
                hecho = self.compone(f)
                if hecho and self.coteja:
                    self.compara()
                elif not hecho:
                    self.sin_cotejar += 1

    def compone(self, f):
        """Lo que tiene que haber en la VRAM al acabar la vuelta; None si es una vuelta de cambio de pantalla."""
        m = self.mem
        modo, r = m[M.MODO], m[M.RONDA]
        if modo == 1 and f["modo"] == 0:                              # b00:5187 acaba de montar la ronda
            self.quien = None
            self.letras(r)
            self.sprites_nuevos(r)
            self.r7 = FONDO[r]
            self.nom[:] = 0
            if not m[M.VUELTA]:
                self.nom[:64] = self.marcador()
            return None
        if modo in (2, 3) and f["modo"] == 0:
            self.quien = None
            self.letras(r)
            self.sprites_nuevos(r)
            self.r7 = FONDO[r]
            return None
        if modo != f["modo"]:
            if modo == 1 and f["modo"] == 2:                          # se sale de la tienda
                self.letras(r)
                self.r7 = FONDO[r] if not m[M.VUELTA] else 1
                self.nom[:] = 0
            return None
        if modo == 1 and not f["jefe"]:
            if r == 6 and m[0xF04F] != (self.cascada if self.cascada is not None else self.c0):
                self.cascada = m[0xF04F]
                d = 0x6296 if self.cascada & 1 else 0x6256
                for k in range(8):
                    v = F.w(0x6246 + 2 * k)
                    self.pat[v >> 11, v & 0x7FF:(v & 0x7FF) + 8] = A(F.lee(d + 8 * k, 8))
            x = m[0xE575] & 127
            g = self.quita_bases(r, f["bases"])
            if f["nave"] != 2:                                        # 0x62DB: con la nave estallando no se compone
                self.nom[64:] = np.take(g, [(x + i) & 127 for i in range(32)], axis=1).reshape(-1)
            self.nom[:64] = self.marcador()
            return "ronda"
        if modo == 1 and f["jefe"] and f["jefe_listo"]:
            self.r7 = F.b(0x96F1 + r) if m[0xEBE9] else self.r7
            if m[0xE841] == 2 and self.nom[64] != LISA[r]:
                return None
            if m[0xE841] != 2:
                self.jefe()
            return "jefe"
        if modo == 1 and f["jefe"]:
            return "cortina" if m[0xF02C] in (1, 3) else None
        if modo == 2 and f["paso_tienda"] == 0 and f["que_tienda"] == 0:
            self.cartel = m[0xE53E]
        if modo == 2 and f["paso_tienda"] == 1 and f["que_tienda"] == 0 and m[0xE539] == 0:
            self.letras("tienda")
            self.r7 = 2
            self.tienda(f)
            return "tienda"
        if modo == 2 and f["que_tienda"] == 1 and m[0xE53A] == 1:
            self.letras("tienda")
            self.r7 = 2
            self.piezas()
            return "piezas"
        if modo == 3 and m[0xED7D] == 1 and f["r8"] == 1:
            if m[0xE841] != 2:
                self.culebra()
            return "culebra"
        if modo == 3 and f["r8"] == 2:
            self.final(f)
            return "final"
        if modo == 0 and f["jugadores"] == 0 and f["preparado"] and not f["presenta"] and m[0xE211] == 0 and not m[0xF028]:
            if self.quien != "portada" or self.r7 != 1:
                self.quien = None
                self.letras("portada")
                self.sprites_nuevos()
                self.r7 = 1
            self.portada()
            return "portada"
        if modo == 0 and f["presenta"] and m[0xF028]:
            p = f["presenta_por"] // 32
            self.nom[:] = PRESENTA[p:p + 24].reshape(-1)
            return "presentacion"
        return None

    c0, cartel, numeros, jefe_vivo = 0, None, [0x2F] * 4, True

    def espera(self, vuelve, cuadros):
        """Los letreros de dentro de una vuelta: quien llama a 0x4308 dice cual es."""
        m, n = self.mem, self.nom
        que = None
        if vuelve == 0x5177:                                          # la linea elegida parpadea
            d = 0x20C if m[0xE211] == 1 else 0x24C
            n[d:d + 9] = A(F.lee(0x5895 if not m[0xE53E] & 1 else 0x589E if m[0xE211] == 1 else 0x58A7, 9))
            que = "elegido"
        elif vuelve == 0x5218:
            self.letras("portada")
            self.r7 = 1
            n[:] = 0
            n[0x189:0x197] = A(F.lee(0x58BE if m[0xE211] == 3 else 0x58B0, 14))
            que = "letrero"
        elif vuelve == 0xB04F + 3:
            self.letras("portada")
            self.r7 = 1
            n[:] = 0
            d = {1: 0xB06C, 3: 0xB090}.get(m[0xE211], 0xB07E)
            n[0x187:0x199] = A(F.lee(d, 18))
            que = "game over"
        elif vuelve == 0x4308:
            pass
        if que and self.coteja:
            self.compara(sprites=False)
        if que and self.al_esperar:
            self.al_esperar(self, que, cuadros)

    def compara(self, sprites=True):
        v, r = A(self.m.vram), self.m.vr
        esto = dict(zip(TABLAS, (
            v[0x1800:0x1B00] != self.nom, v[:0x1800].reshape(3, 2048) != self.pat, v[0x2000:0x3800].reshape(3, 2048) != self.col,
            np.concatenate([v[0x3820:0x3AE0] != self.spr[0x20:0x2E0], v[0x3B00:0x3E80] != self.spr[0x300:0x680], v[0x3F60:0x4000] != self.spr[0x760:]]) if sprites else np.zeros(1, bool),
            v[0x1B00:0x1B80] != self.sat if sprites else np.zeros(1, bool), np.array([r[7] & 15 != self.r7 & 15]))))
        self.cotejadas += 1
        for k, e in esto.items():
            n = int(e.sum())
            if n:
                self.malas[k] += 1
                self.ejemplo.setdefault(k, (self.m.cuadro, n, np.argwhere(e)[:6].tolist(), self.mem[M.MODO], self.mem[M.RONDA] + 1))

    def dibujo(self, sprites=True):
        """La pantalla de 256x192 en indices de color, pintada con las tablas propias."""
        im = np.empty((192, 256), np.uint8)
        for t in range(3):
            L = pinta.letras(self.pat[t], self.col[t], self.r7 & 15)
            im[64 * t:64 * t + 64] = pinta.mosaico(self.nom[256 * t:256 * t + 256].reshape(8, 32), L)
        if sprites:
            pinta_sat(im, self.sat, self.spr)
        return im


def pinta_sat(im, sat, spr):
    """Los 32 sprites de 16x16 con el tope de cuatro por linea del TMS9918; el de menor numero tapa."""
    bits = {}
    cuenta = np.zeros(192, int)
    puesto = np.zeros((192, 256), bool)
    for k in range(32):
        y, x, n, c = (int(v) for v in sat[4 * k:4 * k + 4])
        if y == 208:
            break
        if c & 0x80:
            x -= 32
        n &= 0xFC
        if n not in bits:
            p = spr[8 * n:8 * n + 32]
            b = np.unpackbits(p[:, None], axis=1)
            bits[n] = np.concatenate([b[:16], b[16:]], axis=1).astype(bool)
        for f in range(16):
            q = (y + 1 + f) & 255
            if q >= 192:
                continue
            cuenta[q] += 1
            if cuenta[q] > 4:
                continue
            a, z = max(0, -x), min(16, 256 - x)
            if a >= z:
                continue
            s = bits[n][f, a:z] & ~puesto[q, x + a:x + z]
            puesto[q, x + a:x + z] |= s
            if c & 15:
                im[q, x + a:x + z][s] = c & 15
            else:
                puesto[q, x + a:x + z] &= ~s


def main(a):
    import time
    e = Espejo()
    t, clases = time.time(), {}
    e.m.enciende()
    for n, teclas in json.load(open(a[1], encoding="utf-8")):
        e.m.pulsa(*(J.LETRA[c] for c in teclas))
        for _ in range(n):
            k = e.vuelta()
            clases[k] = clases.get(k, 0) + 1
    print(clases, "%.0f s" % (time.time() - t))
    print("vueltas cotejadas", e.cotejadas, "distintas", e.malas)
    for k, v in e.ejemplo.items():
        print("  %s: cuadro %d, %d distintos, %s, modo %d ronda %d" % (k, *v))


if __name__ == "__main__":
    import jugador as J
    main(sys.argv)
