"""El cartucho en marcha (tools/maquina.py). Necesita numpy, PIL y la BIOS de un MSX1 japones: sin ella, falla."""
import json
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import escenas as S  # noqa: E402
import espejo as E  # noqa: E402
import formatos as F  # noqa: E402
import jugador as J  # noqa: E402
import maquina as M  # noqa: E402
import presupuesto as P  # noqa: E402
import sonidos  # noqa: E402

PARTIDA = os.path.join(RAIZ, "tools", "partidas", "partida.json")
NADIE = [("b04", 0xBAB0, 0xBAC0), ("b09", 0xBAB0, 0xC000), ("b0A", 0xBAB0, 0xC000), ("b0B", 0xAE80, 0xBA80), ("b0B", 0xBAB0, 0xC000), ("b0C", 0xB360, 0xB800), ("b0D", 0xB236, 0xB800)]


class Partida(unittest.TestCase):
    """La partida entera, repetida una vez para todos."""

    @classmethod
    def setUpClass(cls):
        e = cls.e = E.Espejo()
        m = e.m.mem
        e.m.enciende()
        cls.clases, cls.naves, cls.modos, cls.rutas, cls.rutas_mal, cls.pesadas = {}, set(), [], 0, [], []
        antes = None
        for n, t in json.load(open(PARTIDA, encoding="utf-8")):
            e.m.pulsa(*(J.LETRA[c] for c in t))
            for _ in range(n):
                k = e.vuelta()
                cls.clases[k] = cls.clases.get(k, 0) + 1
                if m[M.MODO] in (1, 3):
                    cls.naves.add(m[M.NAVES])
                q = (m[M.MODO], m[M.RONDA], m[M.VUELTA])
                if not cls.modos or cls.modos[-1] != q:
                    cls.modos.append(q)
                cls.pesadas.append(m[0xE225 + 160 + 12])
                antes = cls.mira_rutas(m, antes) if k == "ronda" else None

    @classmethod
    def mira_rutas(cls, m, antes):
        """0x6F48 y 0x68F5: lo que se mueve cada enemigo vivo es su paso de la tabla, y ocho puntos mas si va con el decorado y este avanza."""
        ahora = [(bytes(m[J.BICHOS + 32 * k:J.BICHOS + 32 * k + 0x1A]), m[0xE4CB + 4 * k], m[0xE4CC + 4 * k]) for k in range(20)]
        if antes:
            corre = (8 if not m[0xE521] else -8) if m[0xE57D] and not m[0xF03E] else 0
            for (a, y, x), (b, y2, x2) in zip(antes, ahora):
                if a[0] == b[0] == 1 and a[5] == b[5] == 1 and a[1] == b[1] and a[1] >= 3 and a[0x0A] == 1:
                    t = F.w(F.w(0x7D62 + 2 * b[2]) + 2 * b[1]) + 2 * b[0x0D]
                    dy, dx = F.b(t), F.b(t + 1)
                    cls.rutas += 1
                    if ((y + dy) & 255, (x + dx + (corre if b[3] else 0)) & 255) != (y2, x2):
                        cls.rutas_mal.append((a[1], y, x, y2, x2, dy, dx, corre))
        return ahora

    def test_todas_las_pantallas_iguales(self):
        """Letras, dibujos, colores, sprites y borde: lo compuesto desde la ROM contra la VRAM, vuelta a vuelta."""
        self.assertGreater(self.e.cotejadas, 20000)
        self.assertEqual(self.e.malas, dict.fromkeys(E.TABLAS, 0), self.e.ejemplo)

    def test_de_la_ronda_1_al_final_sin_perder_nave(self):
        orden = [q for q in self.modos if q[0] in (1, 3)]
        sin_repetir = [q for i, q in enumerate(orden) if not i or q != orden[i - 1]]
        self.assertEqual(sin_repetir, [(1, r, 0) for r in range(7)] + [(1, r, 1) for r in range(7)] + [(3, 7, 0), (1, 0, 0)])
        self.assertEqual(self.naves, {2})

    def test_tienda_antes_de_los_jefes(self):
        self.assertIn((2, 0, 1), self.modos)

    def test_rutas_de_los_enemigos(self):
        self.assertGreater(self.rutas, 3000)
        self.assertEqual(self.rutas_mal[:5], [])

    def test_pesadas_dan_la_vuelta(self):
        """En esta partida pasa lo de 0x93CF: de 0 a 255."""
        self.assertIn((0, 255), set(zip(self.pesadas, self.pesadas[1:])))

    def test_lo_que_no_se_lee(self):
        """Los restos no los lee nadie en toda la partida."""
        for m, a, z in NADIE:
            o = F.dir_rom(a, int(m[1:], 16))
            self.assertFalse(any(self.e.m.leido_rom[o:o + z - a]), (m, hex(a)))


class Casos(unittest.TestCase):
    def test_truco_de_stop(self):
        """0x4164: STOP veinte veces en la portada, y la partida va derecha al final."""
        e = E.Espejo()
        e.m.enciende()
        e.vuelta()
        for k in range(20):
            self.assertEqual(e.m.mem[0xE200], 0)
            e.m.toca("stop", dura=3)
        self.assertEqual(e.m.mem[0xE200], 1)
        e.m.toca("espacio")
        while e.m.mem[M.MODO] != 3:
            e.m.vuelta()
        e.m.vuelta(3)
        self.assertEqual((e.m.mem[M.RONDA], e.m.mem[0xED7D], e.m.bcd(0xE205)), (7, 2, 1000000))

    def test_dos_jugadores_y_game_over(self):
        """Cada jugador guarda lo suyo; se turnan al perder nave y los letreros coinciden con la VRAM."""
        e = E.Espejo()
        vistos = []
        e.al_esperar = lambda s, que, n: vistos.append((que, s.mem[0xE211], n))
        e.m.enciende()
        e.vuelta()
        e.m.pulsa("abajo")
        for _ in range(4):
            e.vuelta()
        e.m.pulsa("espacio")
        e.vuelta()
        e.m.pulsa()
        turnos = []
        for _ in range(9000):
            e.vuelta()
            m = e.m.mem
            if m[M.MODO] == 1 and m[0xE841] == 1 and m[0xE840]:
                m[0xE841] = 2                                         # como si la tocaran (0x6553)
            if m[0xE211] and (not turnos or turnos[-1] != m[0xE211]):
                turnos.append(m[0xE211])
            if turnos and not m[0xE211]:
                break
        self.assertEqual(turnos, [2, 3, 2, 3, 2, 3])
        self.assertEqual([v for v in vistos if v[0] == "game over"], [("game over", 2, 560), ("game over", 3, 560)])
        self.assertEqual(e.malas, dict.fromkeys(E.TABLAS, 0), e.ejemplo)

    def test_presentacion(self):
        e = E.Espejo()
        e.m.enciende()
        n = 0
        for _ in range(4000):
            n += e.vuelta() == "presentacion"
            if n and not e.m.mem[0xF028]:
                break
        self.assertGreater(n, 73 * 30 - 5)
        self.assertEqual(e.malas, dict.fromkeys(E.TABLAS, 0), e.ejemplo)

    def test_lo_que_dura_un_arma(self):
        """15 de 28 vueltas: 420, y vuelve el disparo doble."""
        e = S.en_ronda(E.Espejo(), 0, {M.ARMA: 2, M.TIEMPO: 0x15}, xEBB4=9)
        n = 0
        while e.m.mem[M.ARMA]:
            e.m.mem[0xEBB1] = 0
            e.vuelta()
            n += 1
        self.assertTrue(418 <= n <= 421, n)

    def test_lo_que_aguanta_una_base(self):
        """0x7487: 32 de vida; cae al bajar de cero: 5 bombas de 8, 17 tiros dobles de 2, 9 anchos de 4 y 5 de laser."""
        for clase, golpes in ((0, 5), (5, 17), (6, 9), (7, 5), (8, 9)):
            vida, n = F.bases(0)[0]["vida"], 0
            while vida >= 0:
                vida, n = vida - F.DANIO[clase], n + 1
            self.assertEqual(n, golpes)
            e = S.en_ronda(E.Espejo(), 0, xEBB4=9)
            m, n = e.m.mem, 0
            while m[0xE2F1] == 1 or m[0xE2F1] == 2:
                m[0xEBB1] = 0
                a, s = (0xEAF0, 0xE4A7) if clase < 5 else (0xEB10, 0xE4AF)
                m[M.ARMA], m[M.TIEMPO] = max(0, clase - 5), 0x15
                m[a:a + 16] = [1, clase] + [0] * 14
                m[s], m[s + 1] = m[0xE2F5], m[0xE2F6]
                antes = m[0xE2FA]
                e.m.hasta(0x7419)
                e.m.vuelta()
                n += m[0xE2FA] != antes or m[0xE2F1] == 0
                self.assertLess(n, 40)
            self.assertEqual(n, golpes, clase)

    def test_tras_perder_nave(self):
        """0x51C0: las bases caidas siguen caidas; motor, arma y bombas se pierden; el precio que habia subido se queda."""
        e = S.en_ronda(E.Espejo(), 0, xEBB4=9)
        m = e.m.mem
        m[0xE2F1], m[M.MOTOR], m[M.BOMBA], m[0xE225 + 160 + 12], m[0xE225 + 160 + 6], m[0xE225 + 160 + 7] = 0, 3, 4, 3, 0x50, 0x02
        m[0xE841] = 2
        while not (m[M.NAVES] == 1 and m[M.MODO] == 1):
            e.m.vuelta()
        self.assertEqual((m[0xE2F1], m[M.MOTOR], m[M.BOMBA], m[0xE225 + 160 + 12], e.m.bcd(0xE225 + 166)), (0, 0, 0, 0, 2500))

    def test_enemigos_de_base_de_la_ronda_3(self):
        """0x702F: los de la ronda 3 que se salen no se descuentan, y tras dos ya no sale ninguno mas; en la ronda 2, si."""
        def cuenta(r):
            e = S.en_ronda(E.Espejo(), r)
            m = e.m.mem
            m[0xEBB4] = 0
            total = previo = 0
            for _ in range(2600):
                m[0xEBB1] = 0
                m[0xE57C] = m[0xE521] = 1
                m[0xE841] = 0 if m[0xE841] == 2 else m[0xE841]
                e.m.pulsa()
                m[0xE4A0], m[0xE49F] = 0x68, 0x9F                     # posada, lejos de sus bases
                viva = [m[J.BICHOS + 32 * k] == 1 and m[J.BICHOS + 32 * k + 1] == F.ENEMIGO_BASE[r] for k in range(14)]
                total += sum(viva) > previo
                previo = sum(viva)
                e.m.vuelta()
            return total, m[0xEBB4], previo
        t3, vivos3, quedan3 = cuenta(2)
        t2, _, _ = cuenta(1)
        self.assertEqual((t3, vivos3, quedan3), (2, 2, 0))
        self.assertGreater(t2, 3)

    def test_inteligente_contra_la_culebra(self):
        """b0D:A7CF: en la ronda 8 la bomba inteligente hace caer la culebra este donde este la nave."""
        e = S.en_ronda(E.Espejo(), 7, {M.BOMBA: 3, 0xE225 + 144 + 12: 5})
        m = e.m.mem
        while not (m[0xED7D] == 1 and m[0xF010]):
            e.m.vuelta()
        antes = m[0xED7B]
        e.m.pulsa("graph")
        e.m.vuelta(3)
        e.m.pulsa()
        e.m.vuelta(3)
        self.assertEqual(m[0xED7B], antes + 1)

    def test_perder_en_la_ronda_8(self):
        """0xAFB7: a la tienda y al primero de los siete jefes."""
        e = S.en_ronda(E.Espejo(), 7)
        e.m.vuelta(5)
        e.m.mem[0xE841] = 2
        while e.m.mem[M.MODO] != 2:
            e.m.vuelta()
        self.assertEqual((e.m.mem[M.RONDA], e.m.mem[M.VUELTA], e.m.mem[M.NAVES]), (0, 1, 1))

    def test_musica_contra_las_listas(self):
        """Las notas que salen por el canal A son las de los patrones de la lista, en su orden."""
        mo = sonidos.Motor()
        for nombre, n, datos in sonidos.MUSICAS:
            if n != 1:
                continue
            m = F.lee(datos[1], 0x800, datos[0])
            lista = []
            for o in (5, 0x27):                                       # la lista y, si acaba en 0xFE, la de la vuelta
                while m[o] < 0xF0:
                    lista.append(m[o])
                    o += 1
                if m[o] == 0xFF:
                    break
            esperado = []
            for p in lista:
                q = 0xD0 + 34 * (p - 1) + 1
                while m[q] != 7:
                    if m[q] == 6:
                        q += 1
                    else:
                        esperado.append((m[q], m[q + 1]))
                        q += 2
            c, _ = mo.captura(n, datos)
            sale, fino = [], None
            for cuadro in c:
                for r, v in cuadro:
                    if r == 0:
                        fino = v
                    if r == 1:
                        sale.append((fino, v))
            self.assertGreater(len(esperado), 5, nombre)
            self.assertEqual(sale[:len(esperado)], esperado, nombre)


del P
if __name__ == "__main__":
    unittest.main()
