"""Lo que se comprueba solo con los ficheros: sin numpy ni PIL."""
import hashlib
import json
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import bancos as B  # noqa: E402
import cartucho as C  # noqa: E402
import formatos as F  # noqa: E402
import presupuesto as P  # noqa: E402

SHA = "6c489e7bc5e68ba7e8585ab1a52e88778a740f91d9b701dbf17b7c60b1b0e903"


class Listado(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.d, cls.ts, _, _ = B.todo()

    def test_rom(self):
        self.assertEqual(hashlib.sha256(F.ROM).hexdigest(), SHA)

    def test_reensamblada(self):
        with open(os.path.join(RAIZ, "work", "reensamblada.rom"), "rb") as f:
            self.assertEqual(f.read(), F.ROM)

    def test_trazado_al_dia(self):
        for m in C.ORDEN:
            with open(os.path.join(RAIZ, "work", m + ".trace.json")) as f:
                self.assertEqual(json.load(f)["report"]["code_bytes"], sum(self.ts[m].mark), m)

    def test_ni_un_byte_sin_explicar(self):
        for m in C.ORDEN:
            self.assertEqual(P.huecos(m)[0], [], m)

    def test_ningun_dato_encima_de_codigo(self):
        for m in C.ORDEN:
            org = C.MODULOS[m][2]
            for a, z, n in P.rangos_d(m):
                self.assertFalse(any(self.ts[m].mark[a - org:z - org]), (m, n))

    def test_comentarios_y_nombres(self):
        n = c = 0
        for m in C.ORDEN:
            i, k, sin = P.comentarios(m)
            n, c = n + i, c + k
            self.assertEqual(sin, set(), m)
        self.assertGreaterEqual(c * 2, n)

    def test_saltos_indirectos_resueltos(self):
        ciegos = {(m, a) for m in C.ORDEN for a, _ in self.ts[m].blind}
        self.assertEqual(ciegos, {("b00", a) for a in (0x43E2, 0x49FB, 0x4B88, 0x4CB2, 0x6958, 0x9AA5)})

    def test_solo_se_cambia_la_ventana_a000(self):
        """Tras el arranque, ninguna instruccion escribe otro registro del mapper."""
        otros = []
        for m in C.ORDEN:
            t = self.ts[m]
            for a in t.starts:
                if t.byte(a) == 0x32 and 0x6000 <= t.word(a + 1) < 0x7800 and not 0x4046 <= a < 0x405A:
                    otros.append((m, a))
        self.assertEqual(otros, [])

    def test_no_hay_azar(self):
        """Ningun `ld a,r`: la misma serie de teclas da la misma partida."""
        for m in C.ORDEN:
            t = self.ts[m]
            self.assertFalse([a for a in t.starts if t.byte(a) == 0xED and t.byte(a + 1) == 0x5F], m)

    def test_nadie_escribe_la_vuelta_atras_de_la_culebra(self):
        """0xF017 solo se lee (b0D:A16E) y se limpia con su vecindad."""
        t = self.ts["b0D"]
        self.assertEqual([a for a in sorted(t.starts) if t.byte(a) in (0x32, 0x3A) and t.word(a + 1) == 0xF017], [0xA16E])

    def test_fallo_de_la_cuenta_de_enemigos(self):
        """0x702F compara con 0xAA donde 0x6FE0 compara con 0x11."""
        self.assertEqual((F.lee(0x6FE0, 2), F.lee(0x702F, 2)), (b"\xFE\x11", b"\xFE\xAA"))
        self.assertEqual(F.ENEMIGO_BASE[2], 0x11)

    def test_escalones_sin_bcd(self):
        """La tabla 0x67A4 no esta en BCD: el quinto y el sexto escalon son el mismo dinero."""
        self.assertEqual(F.GLOBO, [2000, 4000, 6000, 8000, 10000, 10000, 14000, 20000, 28000, 32000, 40000, 50000, 100000, 114000, 128000, 140000])

    def test_tienda(self):
        self.assertEqual([(f["precio"], f["subida"], f["tope"]) for f in F.tienda()],
                         [(100, 0, 1), (500, 0, 1), (5000, 0, 1), (30000, 0, 1), (500, 200, 1), (1000, 600, 1), (2500, 2000, 1), (100, 100, 1), (1000, 500, 10), (1000, 300, 10), (1000, 500, 10), (2500, 0, 255)])
        self.assertEqual(F.precios_nave(), [2500, 10000, 25000, 50000, 100000, 100000, 100000])

    def test_heaby(self):
        """La tienda dice HEABY BOMB y el menu de piezas HEAVY BOMB."""
        s = F.lee(0xBDE0, 0x220, 4) + F.lee(0xBDE0, 0x220, 5)
        t = F.texto_tienda(s)
        self.assertIn("HEAVY BOMB", F.texto_tienda(F.lee(0xA399, 183, 0x0C)))
        rotulos = "".join(chr(65 + x - 0x40) if 0x40 <= x <= 0x59 else " " for x in s)
        self.assertIn("HEABY", rotulos)
        self.assertNotIn("HEAVY", rotulos)
        del t

    def test_restos_del_ensamblador(self):
        for x in (b"SBANK1.MAC", b"Sound Data", b"MACRELCRFPRN", b"Unterminated", b"TABLEF", b";Wait Count -1"):
            self.assertIn(x, F.ROM)

    def test_sin_nombres_ajenos(self):
        """Ningun nombre de otro juego de la serie en lo propio."""
        malos = re.compile(r"dragon ?buster|zoom ?909|zaxxon|kendo|butamaru|hockey|castillo|princesa", re.I)
        for carpeta in ("src", "tests", "tools"):
            for f in sorted(os.listdir(os.path.join(RAIZ, carpeta))):
                r = os.path.join(RAIZ, carpeta, f)
                if f in ("test_listado.py", "test_web.py") or not f.endswith((".asm", ".notes", ".mano", ".entries", ".py", ".c")):
                    continue
                with open(r, encoding="utf-8") as g:
                    self.assertIsNone(malos.search(g.read()), f)


if __name__ == "__main__":
    unittest.main()
