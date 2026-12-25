#!/usr/bin/env python3
"""Los GIF: el cartucho ejecutado y manejado con las teclas, y cada imagen pintada desde la ROM por tools/espejo.py, que a la vez la coteja con la
VRAM. Si algo no coincide, se para.

Las escenas de `forzadas` adelantan el momento cambiando la memoria (que ronda, que formacion, que arma); las de `de_la_partida` salen de la
partida entera, tools/partidas/partida.json, sin tocar nada. Uso:  escenas.py <carpeta> [nombre...]
"""
import json
import os
import random
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import espejo as E  # noqa: E402
import formatos as F  # noqa: E402
import jugador as J  # noqa: E402
import maquina as M  # noqa: E402
import pinta  # noqa: E402

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PARTIDA = os.path.join(RAIZ, "tools", "partidas", "partida.json")
PULSO = 3579545.0
HECHOS = []


class Rollo:
    """Imagenes con la hora de la maquina."""

    def __init__(self, e, cada=3, caja=None):
        self.e, self.cada, self.caja, self.im, self.n = e, cada, caja, [], 0

    def foto(self, extra=0):
        p = self.e.dibujo()
        if self.caja:
            x, y, w, h = self.caja
            p = p[y:y + h, x:x + w]
        self.im.append((self.e.m.reloj / PULSO + extra, p.copy()))

    def vuelta(self, siempre=False):
        """Una vuelta del juego, y su foto si toca."""
        k = self.e.vuelta()
        if k and self.n % self.cada == 0 or siempre:
            self.foto()
        self.n += 1
        return k

    def guarda(self, ruta, escala=1, final=0.8):
        assert not any(self.e.malas.values()), (ruta, self.e.malas, self.e.ejemplo)
        juntos = []
        for t, p in self.im:
            if not juntos or not np.array_equal(juntos[-1][1], p):
                juntos.append((t, p))
        t0 = juntos[0][0]
        marcas = [round((t - t0) * 100) for t, _ in juntos] + [round((self.im[-1][0] - t0 + final) * 100)]
        ims = [pinta.imagen(p, escala) for _, p in juntos]
        ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=[max(20, 10 * (b - a)) for a, b in zip(marcas, marcas[1:])], loop=0, disposal=1, optimize=False)
        HECHOS.append(os.path.basename(ruta))
        print("%-34s %4d imagenes %6.1f s %8d bytes  (cotejadas %d vueltas)" % (os.path.basename(ruta), len(ims), marcas[-1] / 100, os.path.getsize(ruta), self.e.cotejadas), flush=True)


# ------------------------------------------------------------------------ poner el juego en su sitio
def en_ronda(e, r, antes=None, **ram):
    """De la portada a la ronda r+1, poniendo la ronda en 0xE213 cuando se va a montar, y lo que haga falta despues."""
    m = e.m
    m.enciende()
    e.vuelta()
    m.pulsa()
    for _ in range(4):
        e.vuelta()
    m.pulsa("espacio")
    m._para[0x5187] = 1
    puesto = [False]
    viejo = e.sigue

    def sigue(*d):
        q = viejo(*d, 0x5187)
        while q == 0x5187:
            if not puesto[0]:
                m.mem[M.RONDA] = r
                for a, v in (antes or {}).items():                    # antes de que se pinte el marcador
                    m.mem[a] = v
                puesto[0] = True
            q = viejo(*d, 0x5187)
        return q
    e.sigue = sigue
    while not (m.mem[M.MODO] in (1, 3) and m.mem[0xE841] == 1):
        e.vuelta()
        m.pulsa()
    e.sigue = viejo
    m._para[0x5187] = 0
    for a, v in ram.items():
        m.mem[int(a[1:], 16)] = v
    return e


class Quieto(J.Jugador):
    """Solo esquiva: ni dispara ni busca nada, y procura no moverse."""

    def __init__(self, p, donde=None, **k):
        super().__init__(p, **k)
        self.donde = donde

    def bombas(self):
        return False

    def nota(self, ini):
        mem = self.mem
        if mem[J.VIVA] != 1:
            return -1e6
        x, y = mem[0xE4A0], mem[0xE49F]
        s = 1500.0 if mem[M.MODO] == 1 else -1500.0
        if self.donde:
            s -= abs(y - self.donde[0]) * 0.6 + abs(x - self.donde[1]) * 0.3
        for k in range(20):
            if mem[J.BICHOS + 32 * k] == 1 and mem[J.BICHOS + 32 * k + 1] > 2:
                d = abs(mem[0xE4CB + 4 * k + 1] - x) + abs(mem[0xE4CB + 4 * k] - y)
                s -= max(0, 44 - d) * 3
        s -= self.tiros_cerca(x, y) * 2
        for k in range(6):
            if mem[0xEB80 + 8 * k]:
                s -= max(0, 36 - abs(mem[0xE507 + 4 * k + 1] - x) - abs(mem[0xE507 + 4 * k] - y)) * 2
        return s

    def corre(self, plan, tope, g):
        m, mem, t = self.m, self.mem, 0
        for d, n in plan:
            for _ in range(n):
                m.pulsa(*(J.LETRA[c] for c in d))
                m.vuelta(1)
                t += 1
                if mem[J.VIVA] != 1:
                    return t
                if t >= tope:
                    return tope
        return tope

    def paso(self, avanza=6, tope=54):
        a, self.p.aprieta = self.p.aprieta, lambda t, n=1: a(t.replace("f", "").replace("g", ""), n)
        try:
            return super().paso(avanza, tope)
        finally:
            del self.p.aprieta


class Ensayo(J.Partida):
    """Una Partida que empieza donde este la maquina."""

    def __init__(self, m):
        self.m, self.v = m, []


def ensaya(e, jugador, vueltas, fin=None, **k):
    """Las teclas que se le ocurren al jugador durante tantas vueltas, y la maquina otra vez como estaba."""
    g = e.guarda()
    p = Ensayo(e.m)
    j = jugador(p, **k)
    n0 = e.m.cuadro
    while sum(a for a, _ in p.v) < vueltas and not (fin and fin(e.m.mem)):
        if e.m.mem[M.MODO] in (1, 3) and e.m.mem[J.VIVA] == 1 and (not e.m.mem[J.JEFE] or e.m.mem[J.CORTINA] or e.m.mem[M.MODO] == 3) and not (e.m.mem[M.MODO] == 3 and e.m.mem[0xED7D] == 2):
            j.paso()
        else:
            p.aprieta("")
        if e.m.cuadro - n0 > 20 * vueltas + 2000:
            break
    e.recupera(g)
    return [t for n, t in p.v for _ in range(n)]


def rueda(e, ro, teclas, para=None):
    for t in teclas:
        e.m.pulsa(*(J.LETRA[c] for c in t))
        ro.vuelta()
        if para and para(e.m.mem):
            break


# ------------------------------------------------------------------------ las escenas
def formaciones(dest, solo=None):
    """Cada formacion distinta de cada ronda, con la nave esquivando sin disparar."""
    for r in range(7):
        vistas = set()
        for k in range(8):
            f = F.formacion(r, k)
            clave = tuple(sorted(set(x[0] for x in f["enemigos"])))
            if clave in vistas:
                continue
            vistas.add(clave)
            nombre = "formacion_%d_%d" % (r + 1, k + 1)
            if solo and nombre not in solo:
                continue
            e = E.Espejo()
            en_ronda(e, r, xEBB0=k, xEBB1=170, xEBB4=9)
            n = 330 if r < 5 else 300
            t = ensaya(e, Quieto, n, donde=(0x58, 0x78), semilla=3)
            ro = Rollo(e, 3)
            rueda(e, ro, t[:n])
            ro.guarda(os.path.join(dest, nombre + ".gif"))


def jefes(dest, solo=None):
    """La pelea entera con cada jefe, con el disparo doble y la bomba sencilla."""
    for r in range(7):
        nombre = "jefe_%d" % (r + 1)
        if solo and nombre not in solo:
            continue
        e = E.Espejo()
        en_ronda(e, r)
        for k in range(6):
            e.m.mem[0xE2F1 + 10 * k] = 0
        e.m.mem[0xEBB1], e.m.mem[0xEBB4] = 0, 9
        e.m.mem[0xF04A], e.m.mem[0xF04B] = 0xFF, 0x7F                 # sin globo por medio
        t = ensaya(e, J.Jugador, 4200, fin=lambda m: m[0xEBE9] == 2 and m[0xEBEA] and m[0xEBEB] < 20 and not m[0xEBEC] or m[J.VIVA] != 1 and not m[J.CORTINA], semilla=2, planes=34)
        ro = Rollo(e, 4)
        for x in t:
            e.m.pulsa(*(J.LETRA[c] for c in x))
            e.coteja = bool(e.m.mem[J.JEFE] and e.m.mem[J.CORTINA])   # antes, el mapa lleva pintadas las bases que se han quitado a mano
            if e.m.mem[J.JEFE] and e.m.mem[J.CORTINA]:
                ro.vuelta()
            else:
                e.vuelta()
        print(nombre, "vueltas", len(t), "destruido", e.m.mem[0xEBE9] == 2, "nave", e.m.mem[J.VIVA])
        ro.guarda(os.path.join(dest, nombre + ".gif"))


def armas(dest, solo=None):
    """Cada arma y cada bomba, contra la primera base de la ronda 1."""
    casos = [("arma_1_doble", 0, 0, "f"), ("arma_2_ancha", 1, 0, "f"), ("arma_3_laser", 2, 0, "f"), ("arma_4_siete_tiros", 3, 0, "f"),
             ("bomba_1_sencilla", 0, 0, "g"), ("bomba_2_dobles", 0, 1, "g"), ("bomba_3_fuego", 0, 2, "g"), ("bomba_4_inteligente", 0, 3, "g"), ("bomba_5_pesada", 0, 4, "g")]
    for nombre, arma, bomba, tecla in casos:
        if solo and nombre not in solo:
            continue
        e = E.Espejo()
        lleva = {M.ARMA: arma, M.TIEMPO: 0x15 if arma else 0, M.BOMBA: bomba}
        if bomba >= 2:
            lleva[0xE225 + 16 * (bomba + 6) + 12] = 5
        en_ronda(e, 0, lleva, xEBB4=9)
        if nombre == "bomba_4_inteligente":                           # con enemigos en pantalla
            e.m.mem[0xEBB0], e.m.mem[0xEBB1] = 0, 170
            t = [""] * 55 + ["g", ""] + [""] * 40
        else:
            t = ensaya(e, type("Uno", (J.Jugador,), dict(usa=tecla, bombas=lambda self: True)), 230, semilla=5)
        ro = Rollo(e, 1)
        rueda(e, ro, t)
        ro.guarda(os.path.join(dest, nombre + ".gif"))


def culebras(dest, solo=None):
    """La ronda 8 con el disparo doble y sin bombas."""
    e = E.Espejo()
    en_ronda(e, 7)
    t = ensaya(e, type("Uno", (J.Jugador,), dict(usa="f", bombas=lambda self: False)), 5000, fin=lambda q: q[0xED7D] == 2 or q[J.VIVA] == 2, semilla=2, planes=40)
    ro = Rollo(e, 3)
    for x in t:
        e.m.pulsa(*(J.LETRA[c] for c in x))
        ro.vuelta()
    print("culebra", e.m.mem[0xED7B] + 1, "nave", e.m.mem[J.VIVA], "vueltas", len(t))
    ro.guarda(os.path.join(dest, "ronda_8_a_tiros.gif"))


def cascadas(dest):
    e = E.Espejo()
    en_ronda(e, 6, xEBB1=0, xEBB4=9)
    for t in ["b"] * 40 + ["d"] * 130:                                # hasta una cascada
        e.m.pulsa(*(J.LETRA[c] for c in t))
        e.vuelta()
    e.m.pulsa()
    ro = Rollo(e, 1, (64, 100, 192, 92))
    for _ in range(14):
        ro.vuelta()
    ro.guarda(os.path.join(dest, "cascadas.gif"), 2, final=0)


def anda(dest):
    """La nave en el suelo: de pie, andando a los lados y despegando."""
    e = E.Espejo()
    en_ronda(e, 0, xEBB4=9)
    t = ["b"] * 40 + [""] * 40 + ["d"] * 90 + [""] * 20 + ["i"] * 90 + ["s"] * 30
    ro = Rollo(e, 3)
    rueda(e, ro, t)
    ro.guarda(os.path.join(dest, "nave_en_el_suelo.gif"))


def motores(dest):
    """Lo que corre cada motor: el mismo segundo y medio hacia la derecha."""
    for k, n in enumerate(("alas_pequenias", "alas_grandes", "reaccion", "turbo", "cohete")):
        e = E.Espejo()
        en_ronda(e, 0, {M.MOTOR: k}, xEBB4=9)
        ro = Rollo(e, 2)
        rueda(e, ro, ["s"] * 10 + ["d"] * 110 + ["b"] * 14)
        ro.guarda(os.path.join(dest, "motor_%d_%s.gif" % (k, n)))


def fallo_bombas(dest):
    """0x93CF descuenta en la interrupcion y con el jefe destruido nadie mira el cero: tras gastar la ultima mientras caen las monedas se puede soltar otra, y quedan 255."""
    e = E.Espejo()
    en_ronda(e, 0, {M.BOMBA: 4, 0xE225 + 16 * 10 + 12: 5}, xEBB4=9)     # cinco pesadas
    m = e.m.mem
    for k in range(6):
        m[0xE2F1 + 10 * k] = 0
    t = ensaya(e, J.Jugador, 900, fin=lambda q: q[0xEBE9] == 2, semilla=4)
    ro = Rollo(e, 3)
    for x in t + ["g", "", "", "", "", ""] * 34 + [""] * 700:
        e.m.pulsa(*(J.LETRA[c] for c in x))
        antes = m[M.MODO]
        e.coteja = bool(m[J.CORTINA] or m[M.RONDA])
        (ro.vuelta if m[J.CORTINA] or m[M.RONDA] else e.vuelta)()
        if m[M.RONDA] and m[M.MODO] == 1 and antes == 1 and ro.n % 8 == 0 and len(ro.im) > 10 and ro.im[-1][0] - ro.im[0][0] > 1e9:
            break
        if m[M.RONDA] == 1 and m[M.MODO] == 1 and m[0xEBB1] > 90:
            break
    print("bombas pesadas al acabar:", m[0xE225 + 16 * 10 + 12])
    assert m[0xE225 + 16 * 10 + 12] > 200
    ro.guarda(os.path.join(dest, "fallo_bombas_sin_fin.gif"))


def estalla(dest):
    """La ultima nave cae y GAME OVER."""
    e = E.Espejo()
    en_ronda(e, 0, {M.NAVES: 0}, xEBB4=9)
    ro = Rollo(e, 2)
    e.al_esperar = lambda s, que, n: ro.foto()
    for _ in range(12):
        e.vuelta()
    e.m.mem[0xE841] = 2                                               # como si la tocaran: lo que hace 0x6553
    for _ in range(400):
        ro.vuelta()
        if not e.m.mem[0xE211]:
            break
    ro.guarda(os.path.join(dest, "nave_estalla_y_game_over.gif"), 1, 2.5)


def presentacion(dest):
    e = E.Espejo()
    e.m.enciende()
    e.vuelta()
    while not e.m.mem[0xF028]:
        e.vuelta()
    ro = Rollo(e, 30)
    while e.m.mem[0xF028]:
        ro.vuelta()
    ro.guarda(os.path.join(dest, "presentacion.gif"), 1, 2)


def de_la_partida(dest, solo=None):
    """Trozos de la partida entera: (nombre, cuando empieza, vueltas, cada cuantas, fin)."""
    e = E.Espejo()
    m = e.m.mem
    letrero = []
    visto = {}

    def pide(nombre, empieza, dura, cada=3, acaba=None, espera=0, escala=1):
        return dict(n=nombre, e=empieza, d=dura, c=cada, a=acaba, w=espera, s=escala, ro=None, hecho=False, t=0)

    L = [pide("portada_y_empieza", lambda: visto.setdefault("p", True) and e.m.cuadro > 200, 330, 2, lambda: m[M.MODO] == 1 and m[0xE841] == 1 and m[0xEBB1] > 60),
         pide("cortina", lambda: m[J.JEFE] and not m[J.CORTINA], 200, 3, lambda: m[J.CORTINA] and m[0xEBE9] == 1),
         pide("tienda", lambda: m[M.MODO] == 2, 2200, 5, lambda: m[M.MODO] == 1),
         pide("la_segunda_tienda", lambda: m[M.MODO] == 2 and m[M.RONDA] == 0 and m[M.VUELTA], 2600, 5, lambda: m[M.MODO] == 1),
         pide("llega_al_final", lambda: m[M.MODO] == 3 and m[0xED7D] == 2, 1100, 5, lambda: m[0xEBE8]),
         pide("creditos", lambda: m[0xEBE8], 3000, 17, lambda: m[M.MODO] != 3)]
    for r in range(7):
        L.append(pide("ronda_%d_jugada" % (r + 1), (lambda r=r: m[M.MODO] == 1 and m[M.RONDA] == r and not m[M.VUELTA] and not m[J.JEFE] and m[J.VIVA] == 1 and m[0xEBB1] > 40 and (r != 2 or sum(m[0xE2F1 + 10 * k] == 0 for k in range(6)) > 1)), 620, 4,
                      lambda: m[M.MODO] != 1 or m[J.JEFE]))
        L.append(pide("vuelta_jefe_%d" % (r + 1), (lambda r=r: m[M.MODO] == 1 and m[M.RONDA] == r and m[M.VUELTA] and m[J.JEFE] and m[J.CORTINA]), 420, 4, lambda: m[M.MODO] != 1))
    L.append(pide("ronda_8_jugada", lambda: m[M.MODO] == 3 and m[0xED7D] == 1, 1500, 2, lambda: m[0xED7D] == 2))
    L.append(pide("destello", lambda: m[M.MODO] == 3 and m[0xEBDF], 160, 2, lambda: m[0xEBE8]))
    if solo:
        L = [x for x in L if x["n"] in solo]
    del letrero

    def espera(esp, que, cuadros):
        for x in L:
            if x["ro"] and not x["hecho"]:
                x["ro"].foto()
    e.al_esperar = espera
    e.m.enciende()
    n = 0
    for veces, t in json.load(open(PARTIDA, encoding="utf-8")):
        e.m.pulsa(*(J.LETRA[c] for c in t))
        for _ in range(veces):
            vivos = [x for x in L if not x["hecho"]]
            for x in vivos:
                if x["ro"] is None and x["e"]():
                    x["ro"] = Rollo(e, x["c"])
            k = e.vuelta()
            n += 1
            for x in vivos:
                if x["ro"] is None:
                    continue
                if k and x["t"] % x["c"] == 0:
                    x["ro"].foto()
                x["t"] += 1
                if x["t"] >= x["d"] or x["t"] > 4 and x["a"] and x["a"]():
                    x["hecho"] = True
                    x["ro"].guarda(os.path.join(dest, x["n"] + ".gif"), x["s"])
                    x["ro"] = Rollo(e, 1)
            if not any(not x["hecho"] for x in L):
                return e
    print("sin salir:", [x["n"] for x in L if not x["hecho"]])
    print("vueltas", n, "cotejadas", e.cotejadas, "distintas", e.malas)
    return e


GRUPOS = dict(culebras=culebras, formaciones=formaciones, jefes=jefes, armas=armas, cascadas=lambda d, s=None: cascadas(d), anda=lambda d, s=None: anda(d), motores=lambda d, s=None: motores(d),
              fallo=lambda d, s=None: fallo_bombas(d), estalla=lambda d, s=None: estalla(d), presentacion=lambda d, s=None: presentacion(d), partida=de_la_partida)


def main(a):
    dest = a[1] if len(a) > 1 else "work/web"
    os.makedirs(dest, exist_ok=True)
    random.seed(1)
    if len(a) > 2:
        GRUPOS[a[2]](dest, a[3:] or None)
    else:
        for g in GRUPOS.values():
            g(dest, None)


if __name__ == "__main__":
    main(sys.argv)
