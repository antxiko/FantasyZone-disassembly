#!/usr/bin/env python3
"""Juega la partida entera SOLO con las teclas. En cada paso prueba varios planes de medio segundo en una copia de la maquina (guardar y
recuperar su estado), se queda con el mejor y aprieta sus teclas. Lo que se guarda son las teclas de cada vuelta del bucle principal
(0x418C), en JSON: [[vueltas, "teclas"], ...]; repetirlas desde el encendido da la misma partida, porque el juego no lee ningun azar.

Lo que sabe del juego sale del listado: que quita cada disparo (0x74D1, 0x9947), donde estan las bases (0xE2F1), que hace la bomba pesada
con los jefes (0x98BE), como se compra (0xA5F6) y como se elige pieza (0xA261).

Uso:  jugador.py partida.json [segundos]     sigue la partida que haya (o empieza una) y la va guardando
      jugador.py ver partida.json            la repite y cuenta por donde pasa
"""
import json
import os
import random
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import maquina as M  # noqa: E402

LETRA = {"i": "izquierda", "d": "derecha", "s": "arriba", "b": "abajo", "f": "espacio", "g": "graph"}
DIRS = ["", "i", "d", "s", "b", "is", "ib", "ds", "db"]
VIVA, JEFE, BICHOS, BASES = 0xE841, 0xE527, 0xE850, 0xE2F1
CORTINA = 0xF02A


class Partida:
    def __init__(self, m, vueltas=None):
        self.m, self.v = m, []
        m.enciende()
        for n, t in vueltas or []:
            self.aprieta(t, n)

    def aprieta(self, t, n=1):
        """n vueltas con esas teclas, y apuntadas."""
        self.m.pulsa(*(LETRA[c] for c in t))
        ok = self.m.vuelta(n)
        assert ok, "el juego no vuelve al bucle"
        if self.v and self.v[-1][1] == t:
            self.v[-1][0] += n
        else:
            self.v.append([n, t])

    def guarda(self, ruta):
        with open(ruta, "w", encoding="utf-8") as f:
            f.write(json.dumps(self.v, separators=(",", ":")))


class Jugador:
    def __init__(self, p, semilla=1, planes=26, largo=5):
        self.p, self.m, self.planes, self.largo = p, p.m, planes, largo
        self.rnd = random.Random(semilla)
        self.plan = None
        self.mem = p.m.mem
        self.tienda_hecha = -1
        self.t0 = time.time()

    # ---------------------------------------------------------------- leer la partida
    def dinero(self):
        return self.m.bcd(0xE20B)

    def precio(self, k):
        return self.m.bcd(0xE225 + 16 * k + 6)

    def cuantas(self, k):
        return self.mem[0xE225 + 16 * k + 12]

    def vida_bases(self):
        t = 0
        for k in range(6):
            a = BASES + 10 * k
            if self.mem[a]:
                t += 40 + self.mem[a + 9]
        return t

    def quiere_tienda(self):
        """Merece la pena entrar si da para una bomba pesada, y no se llevan ya diez."""
        if self.mem[M.VUELTA]:
            return False
        return self.dinero() >= self.precio(10) and self.cuantas(10) < 10

    # ---------------------------------------------------------------- lo que vale una situacion
    def nota(self, ini):
        """Cuanto ha mejorado desde `ini`."""
        mem = self.mem
        if mem[VIVA] != 1:
            return -1e6
        modo = mem[M.MODO]
        x, y = mem[0xE4A0], mem[0xE49F]
        s = 0.0
        d = self.dinero() - ini["dinero"]
        s += d * 0.02 if d >= 0 else 0
        s += (self.m.bcd(0xE205) - ini["puntos"]) * 0.03
        if modo == 2:
            return s + (4000 if ini["tienda"] else -3000)
        if modo == 3:
            return s + self.nota_culebra(ini)
        if modo != 1:
            return s + 5000
        if ini["jefe"]:
            return s + self.nota_jefe(ini)
        s += (ini["bases"] - self.vida_bases()) * 12
        # el globo de la tienda y las monedas
        for k in range(20):
            a = BICHOS + 32 * k
            if mem[a] == 1:
                c, bx, by = mem[a + 1], mem[0xE4CB + 4 * k + 1], mem[0xE4CB + 4 * k]
                dd = abs(bx - x) + abs(by - y)
                if c == 0x2E and ini["tienda"] or c == 0x2F and ini["piezas"]:
                    s -= 6 * dd - 800
                elif c in (0x2E, 0x2F):
                    s -= max(0, 60 - dd) * 5
                elif c < 3 and ini["moneda"]:
                    s += max(0, 160 - dd) * (0.9 if c != 2 else 0.3)
                elif 3 <= c < 0x32:                                       # un poco de aire con los enemigos
                    s -= max(0, 34 - dd) * 1.5
        for k in range(6):
            if mem[0xEB80 + 8 * k]:
                dd = abs(mem[0xE507 + 4 * k + 1] - x) + abs(mem[0xE507 + 4 * k] - y)
                s -= max(0, 26 - dd) * 1.5
        # hacia la base que toca
        s -= self.lejos(x, y)
        return s

    def lejos(self, x, y):
        mem = self.mem
        col = mem[0xE575] & 127
        mejor = 1e9
        for k in range(6):
            a = BASES + 10 * k
            if not mem[a]:
                continue
            f = self.fichas[k]
            bx = ((f["col_mapa"] - col) % 128) * 8 + f["ancho"] * 4
            by = f["y"]
            for q in (bx, bx - 1024):
                dx = q - x
                mira = mem[0xE521]
                ax = abs(abs(dx) - 44)
                pen = ax * 0.5 + abs(y + 6 - by) * 1.4 + (0 if (dx > 0) == bool(mira) else 22)
                mejor = min(mejor, pen)
        return mejor if mejor < 1e9 else 0

    def nota_jefe(self, ini):
        mem = self.mem
        x, y = mem[0xE4A0], mem[0xE49F]
        if not mem[CORTINA]:
            return 0
        if mem[0xEBE9] == 2:
            s = 6000
            for k in range(20):                                           # las monedas
                a = BICHOS + 32 * k
                if mem[a] == 1 and mem[a + 1] < 3:
                    dd = abs(mem[0xE4CB + 4 * k + 1] - x) + abs(mem[0xE4CB + 4 * k] - y)
                    s += max(0, 120 - dd) * 0.2
            return s
        r = mem[M.RONDA]
        bx, by = mem[0xEBED], mem[0xEBEC]
        dano = mem[0xEBFA] + 100 * mem[0xE545]
        for k in range(9):
            if mem[0xEE3F + 16 * k] == 1:
                dano += mem[0xEE3F + 16 * k + 6]
        s = (dano - ini["dano"]) * 14
        # el sitio desde el que la pesada cae encima, o a tiro
        if self.pesada():
            tx = max(0x12, bx - 0x0C)
            s -= abs(x - tx) * 1.2 + max(0, by + 0x50 - y) * 0.1
            for k in range(2):
                if mem[0xEAF0 + 16 * k] == 1 and mem[0xEAF1 + 16 * k] == 4 and bx - 7 < mem[0xE4A7 + 4 * k + 1] < bx + 0x2F and mem[0xE4A7 + 4 * k] < by + 0x50:
                    s += 900
        else:
            if r == 1 or r == 2:
                obj = [(mem[0xE4CB + (0 if r == 1 else 28) + 4 * k], mem[0xE4CB + (0 if r == 1 else 28) + 4 * k + 1]) for k in range(3 if r == 1 else 9)
                       if mem[0xEE3F + 16 * k] == 1]
                if obj:
                    s -= min(abs(y - 8 - a + 8) * 1.0 + abs(b - x - 60) * 0.4 for a, b in obj)
            else:
                s -= abs(y - by - 0x20) * 1.0 + abs(bx - x - 70) * 0.5
        s -= self.tiros_cerca(x, y)
        return s

    def tiros_cerca(self, x, y):
        mem, s = self.mem, 0
        for k in range(15):
            if mem[0xEECF + 16 * k]:
                dd = abs(mem[0xE4DB + 4 * k + 1] - x) + abs(mem[0xE4DB + 4 * k] - y)
                s += max(0, 30 - dd)
        return s

    def pesada(self):
        return self.mem[M.BOMBA] == 4

    def nota_culebra(self, ini):
        mem = self.mem
        x, y = mem[0xE4A0], mem[0xE49F]
        n = mem[0xED7B]
        if mem[0xED7D] == 2 or n == 9:
            return 60000
        s = ((n - ini["culebra"]) & 255) * 4000 if n != 255 else 0
        if mem[0xED7D] != 1:
            return s + 1500
        s += (mem[0xF046] - (ini["golpes"] if n == ini["culebra"] else 0)) * 60
        hx, hy = mem[0xE4CC], mem[0xE4CB]
        dx = hx - x
        s -= abs(y + 2 - hy) * 1.0 + abs(abs(dx) - 34) * 0.8
        if (dx > 0) != bool(mem[0xE521]):
            s -= 30
        return s

    def foto(self):
        m = self.mem
        dano = m[0xEBFA] + 100 * m[0xE545]
        for k in range(9):
            if m[0xEE3F + 16 * k] == 1:
                dano += m[0xEE3F + 16 * k + 6]
        return dict(dinero=self.dinero(), puntos=self.m.bcd(0xE205), bases=self.vida_bases(), jefe=m[JEFE], dano=dano, tienda=self.quiere_tienda(),
                    piezas=False, moneda=self.dinero() < 90000, culebra=m[0xED7B], golpes=m[0xF046])

    # ---------------------------------------------------------------- los planes
    def al_azar(self):
        r = self.rnd
        return [(r.choice(DIRS), r.choice((6, 8, 10, 14, 20))) for _ in range(self.largo)]

    def bombas(self):
        """Con la pesada puesta, la bomba solo para los jefes y las culebras."""
        if not self.pesada():
            return True
        if self.mem[M.MODO] == 3:
            return True
        return bool(self.mem[JEFE] and self.mem[CORTINA])

    usa = "fg"

    def botones(self, t, g):
        return ("f" if t & 1 == 0 and "f" in self.usa else "") + ("g" if g and t % 4 == 1 and "g" in self.usa else "")

    def corre(self, plan, tope, g):
        """Prueba el plan sin apuntar nada; devuelve las vueltas que vive."""
        m, mem, t = self.m, self.mem, 0
        for d, n in plan:
            k = 0
            while k < n and t < tope:
                pul = d + self.botones(t, g)
                m.pulsa(*(LETRA[c] for c in pul))
                m.vuelta(1)
                k += 1
                t += 1
                if mem[VIVA] != 1 and mem[M.MODO] in (1, 3):
                    return t
                if mem[M.MODO] not in (1, 3):
                    return tope
            if t >= tope:
                break
        return tope

    def paso(self, avanza=6, tope=54):
        m = self.m
        self.fichas = F.bases(self.mem[M.RONDA]) if self.mem[M.RONDA] < 7 else []
        ini = self.foto()
        e = m.guarda_corto()
        g = self.bombas()
        cand = []
        if self.plan:
            cand.append(self.plan)
            for _ in range(5):
                q = list(self.plan)
                q[self.rnd.randrange(len(q))] = (self.rnd.choice(DIRS), self.rnd.choice((6, 10, 16)))
                cand.append(q)
        for d in DIRS:
            cand.append([(d, 12), ("", 60)])
            cand.append([(d, 60)])
        while len(cand) < self.planes:
            cand.append(self.al_azar())
        mejor, mn = None, -1e18
        for q in cand:
            vive = self.corre(q, tope, g)
            n = -1e6 + vive * 1000 if vive < tope or (self.mem[VIVA] != 1 and self.mem[M.MODO] in (1, 3)) else self.nota(ini)
            m.recupera_corto(e)
            if n > mn:
                mejor, mn = q, n
        if mn < -5e5:                                                     # todos mueren: muchos mas
            for _ in range(140):
                q = self.al_azar()
                vive = self.corre(q, tope, g)
                n = -1e6 + vive * 1000 if vive < tope or self.mem[VIVA] != 1 else self.nota(ini)
                m.recupera_corto(e)
                if n > mn:
                    mejor, mn = q, n
                    if mn > -5e5:
                        break
        # las primeras `avanza` vueltas, de verdad
        t = 0
        resto = []
        for d, n in mejor:
            while n and t < avanza:
                pul = d + self.botones(t, g)
                self.p.aprieta(pul)
                t += 1
                n -= 1
                if self.mem[M.MODO] not in (1, 3) or self.mem[VIVA] != 1:
                    self.plan = None
                    return mn
            if n:
                resto.append((d, n))
        self.plan = (resto + [("", 10)])[:self.largo]
        return mn

    # ---------------------------------------------------------------- la tienda
    def tienda(self):
        """Compra y sale por el menu de piezas."""
        p, mem = self.p, self.mem
        while mem[M.MODO] == 2 and mem[0xE53A] != 1:
            p.aprieta("")
        lista = self.lista()
        for k in lista:
            if self.dinero() >= self.precio(k) and mem[0xE225 + 16 * k]:
                self.ve_a_pieza(k)
                p.aprieta("f")
                p.aprieta("")
        while not (0xA8 <= mem[0xE49F] <= 0xB4):
            p.aprieta("b")
        while not (0x6A <= mem[0xE4A0] <= 0x84):
            p.aprieta("d" if mem[0xE4A0] < 0x6A else "i")
        while mem[0xE539] == 0:
            p.aprieta("f")
            p.aprieta("")
        self.piezas()

    def lista(self):
        """Que comprar: el motor primero, y pesadas mientras lleguen. Antes de los jefes seguidos, lo mismo y el laser."""
        lista = []
        d = self.dinero()
        if self.cuantas(1) == 0 and self.mem[M.MOTOR] < 2 and d >= 1500:
            lista.append(1)
        lista += [10] * (10 - self.cuantas(10))
        if d > 60000 or self.mem[M.VUELTA]:
            lista.append(4)
        return lista

    def ve_a_pieza(self, k):
        p, mem = self.p, self.mem
        a = 0xE225 + 16 * k
        tx, ty = self.m.w(a + 10) + 0x18, mem[a + 9] - 0x14
        for _ in range(2000):
            x = mem[0xE538] * 8 + mem[0xE4A0]
            y = mem[0xE49F]
            t = ("d" if x < tx - 6 else "i" if x > tx + 10 else "") + ("b" if y < ty - 4 else "s" if y > ty + 4 else "")
            if not t:
                return
            p.aprieta(t)
        raise RuntimeError("no llega a la pieza")

    def piezas(self):
        """El menu: 0x331 dice de que grupo es cada linea y 0xE341 su valor. Se pone el mejor motor, la pesada y el arma que haya."""
        p, mem = self.p, self.mem
        while mem[0xE53A] != 1 and mem[M.MODO] == 2:
            p.aprieta("")
        n = mem[0xE351]
        lineas = [(mem[0xE331 + i], mem[0xE341 + i], i) for i in range(1, n)]
        quiero = []
        mot = [q for q in lineas if q[0] == 0]
        if mot:
            quiero.append(max(mot)[2])
        arm = [q for q in lineas if q[0] == 1]
        if self.mem[M.VUELTA] and len(arm) > 1:
            quiero.append(max(arm)[2])
        elif arm:
            quiero.append(min(arm)[2])
        bom = [q for q in lineas if q[0] == 2]
        if bom:
            quiero.append(max(bom)[2])
        for i in sorted(quiero) + [0]:
            while mem[0xE352] != i:
                p.aprieta("f")
                p.aprieta("")
            p.aprieta("g")
            p.aprieta("")
        while mem[M.MODO] == 2:
            p.aprieta("")

    # ---------------------------------------------------------------- hasta el final
    def juega(self, segundos=1e9, ruta=None, hasta=None):
        mem, p = self.mem, self.p
        avisa = 0
        ultimo = None
        while time.time() - self.t0 < segundos:
            modo = mem[M.MODO]
            quien = (mem[M.RONDA], mem[M.VUELTA], mem[JEFE], mem[M.NAVES], mem[0xED7B] if modo == 3 else 0)
            if quien != ultimo or time.time() - avisa > 30:
                avisa, ultimo = time.time(), quien
                print("cuadro %d  ronda %d%s%s naves %d  $%d  puntos %d  bases %d  pesadas %d  motor %d  culebra %d  (%d s)" % (
                    self.m.cuadro, mem[M.RONDA] + 1, " vuelta" if mem[M.VUELTA] else "", " JEFE" if mem[JEFE] else "", mem[M.NAVES], self.dinero(),
                    self.m.bcd(0xE205), sum(1 for k in range(6) if mem[BASES + 10 * k]), self.cuantas(10), mem[M.MOTOR], mem[0xED7B], time.time() - self.t0), flush=True)
                if ruta:
                    p.guarda(ruta)
            if hasta and hasta(self):
                break
            if modo == 2:
                self.tienda()
            elif modo in (1, 3) and mem[VIVA] == 1 and mem[0xED7D if modo == 3 else 0xE840] != (2 if modo == 3 else 0):
                if modo == 1 and mem[JEFE] and not mem[CORTINA]:
                    p.aprieta("")
                else:
                    self.paso()
            else:
                p.aprieta("")
                if modo == 0 and mem[0xE211] == 0 and mem[0xEBC9]:
                    print("la partida se ha acabado")
                    break
        if ruta:
            p.guarda(ruta)


def principio(p):
    """De la portada a la ronda 1."""
    p.aprieta("", 8)
    p.aprieta("f", 4)
    while not (p.mem_modo() == 1):
        p.aprieta("")


Partida.mem_modo = lambda self: self.m.mem[M.MODO]


def repite(ruta, cada=None):
    m = M.Maquina()
    p = Partida(m)
    for n, t in json.load(open(ruta, encoding="utf-8")):
        for _ in range(n):
            p.aprieta(t)
            if cada:
                cada(m)
    return m


def main(a):
    if a[1] == "ver":
        antes = [None]

        def cada(m):
            q = (m.mem[M.MODO], m.mem[M.RONDA], m.mem[M.VUELTA], m.mem[JEFE], m.mem[M.NAVES], m.mem[0xED7B], m.mem[0xED7D])
            if q != antes[0]:
                antes[0] = q
                print("cuadro %6d modo %d ronda %d vuelta %d jefe %d naves %d culebra %d/%d  $%d  %d puntos" % ((m.cuadro,) + q[:1] + (q[1] + 1,) + q[2:] + (m.bcd(0xE20B), m.bcd(0xE205))))
        repite(a[2], cada)
        return
    m = M.Maquina()
    viejo = json.load(open(a[1], encoding="utf-8")) if os.path.exists(a[1]) else None
    p = Partida(m, viejo)
    if not viejo:
        principio(p)
    j = Jugador(p, semilla=int(a[3]) if len(a) > 3 else 1)
    j.juega(float(a[2]) if len(a) > 2 else 1e9, a[1])


if __name__ == "__main__":
    main(sys.argv)
