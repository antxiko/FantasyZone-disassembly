#!/usr/bin/env python3
"""Las imagenes fijas, dibujadas con los datos de la ROM (tools/formatos.py y pinta.py) sin ejecutar nada. A tamano real; de las grandes sale ademas
una reducida (_peq) para ensenar.

Uso:  imagenes.py <carpeta>
"""
import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import espejo as E  # noqa: E402
import formatos as F  # noqa: E402
import pinta as P  # noqa: E402

DEST = "work/web"
FUENTE = P.letras(F.patrones_titulo(), F.colores_titulo(), 1)
HECHAS = []


def guarda(m, nombre, escala=1, peq=0):
    im = P.imagen(m, escala)
    im.save(os.path.join(DEST, nombre + ".png"), optimize=True)
    if peq:
        im.convert("RGB").resize((im.width // peq, im.height // peq), Image.BOX).save(os.path.join(DEST, nombre + "_peq.png"), optimize=True)
    HECHAS.append(nombre)


def rotulo(im, y, x, texto, color=15, fondo=1):
    """Con las letras de la propia portada, de un solo color."""
    for c in texto.upper():
        n = 0 if c == " " else ord(c) - 64 if "A" <= c <= "Z" else ord(c) - 48 + 0x1B if c.isdigit() else {"$": 0x25, "!": 0x26, "(": 0x27, ")": 0x28, ".": 0x29, ":": 0x2A, "-": 0xF4, ",": 0x34, "/": 0x35}[c]
        g = FUENTE[n]
        if 0 <= x and x + 8 <= im.shape[1] and 0 <= y and y + 8 <= im.shape[0]:
            im[y:y + 8, x:x + 8] = np.where(g == 1, fondo, color)
        x += 8


def pantalla(nom, L):
    return P.mosaico(np.asarray(nom).reshape(-1, 32), L)


# ------------------------------------------------------------------------ pantallas
def pantallas():
    guarda(pantalla(E.PORTADA, FUENTE), "portada", 2)
    guarda(pantalla(E.PRESENTA[24:73], FUENTE), "presentacion_texto", 1)
    L8 = P.letras_ronda(7)
    guarda(pantalla(E.GIGANTE, L8), "final_nave_gigante", 2)
    guarda(pantalla(E.CREDITOS[22:22 + 98], L8), "creditos_texto", 1)
    # el destello de la cabina: quince dibujos
    q = np.concatenate([pantalla(np.concatenate([E.A(F.lee(0xACC1 + 16 * k, 16, 0x0D)).reshape(4, 4), np.full((4, 28), 0x6C, np.uint8)], 1), L8)[:, :32] for k in range(15)], axis=1)
    guarda(q, "destello_dibujos", 2)
    Lt = P.letras(F.patrones_tienda(), F.colores_tienda(), 2)
    g = E.TIENDA.copy()
    guarda(P.mosaico(g, Lt), "tienda_entera", 2)
    s = g.reshape(-1)
    for k, f in enumerate(F.tienda()):                                 # las doce, agotadas
        d = f["pantalla"] - 0xCB00
        s[d + 0x83:d + 0x88], s[d + 0xC3:d + 0xC8] = E.A(F.lee(0xA763, 5, 0x0C)), E.A(F.lee(0xA768, 5, 0x0C))
    guarda(P.mosaico(g, Lt), "tienda_agotada", 1)
    # el menu de piezas con todo
    n = np.full(768, 0x3F, np.uint8)
    n[0x6A:0x76], n[0xCD:0xEB] = E.A(F.lee(0xA343, 12, 0x0C)), E.A(F.lee(0xA34F, 30, 0x0C))
    for k in range(14):
        d = 0xED + 32 * k
        n[d:d + 13] = E.A(F.lee(F.w(0xA37D + 2 * k, 0x0C), 13, 0x0C))
    n[0xED + 160 - 10:0xED + 160 - 2] = E.A(F.lee(0xA36D, 8, 0x0C))
    n[0xED + 288 - 10:0xED + 288 - 2] = E.A(F.lee(0xA375, 8, 0x0C))
    guarda(pantalla(n, Lt)[16:], "menu_de_piezas", 2)
    for i, (d, nm) in enumerate(((0xB06C, "game_over"), (0xB07E, "game_over_1"), (0xB090, "game_over_2"))):
        guarda(P.mosaico([F.lee(d, 18)], FUENTE), nm, 2)
    for d, nm in ((0x58B0, "letrero_player_1"), (0x58BE, "letrero_player_2")):
        guarda(P.mosaico([F.lee(d, 14)], FUENTE), nm, 2)


def rondas():
    for r in range(7):
        g = P.ronda(r)
        guarda(g, "ronda_%d" % (r + 1), 1, 2)
        # las bases: numero, vida y la moneda que deja
        m = np.concatenate([np.full((16, 1024), 1, np.uint8), g, np.full((20, 1024), 1, np.uint8)])
        val = F.moneda_base(r)[1]
        rotulo(m, 4, 8, "RONDA %d: 128 X 22 LETRAS. VIDA DE CADA BASE: %d. MONEDA: %d" % (r + 1, F.bases(r)[0]["vida"], val), 11)
        for k, f in enumerate(F.bases(r)):
            x, y, w, h = f["col_mapa"] * 8, f["fila_mapa"] * 8 + 16, f["ancho"] * 8, f["alto"] * 8
            for q in range(2):
                m[y - q - 1 if y - q - 1 >= 16 else 16, max(0, x - 1):x + w + 1] = m[y + h + q, max(0, x - 1):x + w + 1] = 1
                m[y:y + h, max(0, x - 1 - q)] = m[y:y + h, min(1023, x + w + q)] = 1
            rotulo(m, y + h + 3, min(x + w // 2 - 4, 1016), str(k + 1), 15)
            rotulo(m, 16 + 176 + 6, max(0, min(x, 1024 - 40)), "%d:%d" % (k + 1, f["col_mapa"]), 7)
        guarda(m, "ronda_%d_bases" % (r + 1), 1, 2)


def hoja_letras():
    todo = [("portada", FUENTE), ("tienda", P.letras(F.patrones_tienda(), F.colores_tienda(), 2))] + [("ronda_%d" % (r + 1), P.letras_ronda(r)) for r in range(8)]
    for n, L in todo:
        guarda(P.mosaico(np.arange(256).reshape(8, 32), L), "letras_" + n, 2)


def tira(v, ns, color, fondo, paso=18):
    im = np.full((paso, paso * len(ns)), fondo, np.uint8)
    for i, n in enumerate(ns):
        P.pon(im, v, (paso - 16) // 2, i * paso + (paso - 16) // 2, n, color if color != fondo else 1)
    return im


CLASES = {r: [] for r in range(7)}


def clases():
    for r in range(7):
        vis = [F.ENEMIGO_BASE[r]]
        for k in range(8):
            for x in F.formacion(r, k)["enemigos"]:
                if x[0] not in vis:
                    vis.append(x[0])
        CLASES[r] = vis


def enemigos():
    """Una fila por clase: los cuatro dibujos yendo a la izquierda y los cuatro yendo a la derecha."""
    clases()
    for r in range(7):
        v, filas = F.fila_vram_sprites(r), []
        f = F.FONDO[r]
        for t in CLASES[r]:
            a, c = F.dibujos_enemigo(t, 0)
            b, _ = F.dibujos_enemigo(t, 1)
            t1 = np.full((18, 32), f, np.uint8)
            rotulo(t1, 5, 4, "%02X" % t, 15 if f not in (14, 7, 11) else 1, f)
            filas.append(np.concatenate([t1, tira(v, a, c, f), np.full((18, 8), f, np.uint8), tira(v, b, c, f)], 1))
        guarda(np.concatenate(filas), "enemigos_ronda_%d" % (r + 1), 3)


def monedas_y_globos():
    v = F.fila_vram_sprites()
    filas = [tira(v, F.dibujos_enemigo(t, 1)[0], F.b(0x6EA0), 1) for t in range(3)] + [tira(v, [0x20, 0x20, 0x24, 0x24], 11, 1), tira(v, [F.b(0x6B89 + k) for k in range(4)], 14, 1)]
    guarda(np.concatenate(filas), "monedas_globos_y_estallido", 3)
    guarda(np.concatenate([tira(v, list(range(0x14, 0x5C, 4)), 15, 1), tira(v, list(range(0xEC, 0x100, 4)) + [0xFF] * 0 + [0x50] * 13, 15, 1)[:, :18 * 18]]), "sprites_comunes", 3)
    for r in range(7):
        v = F.fila_vram_sprites(r)
        guarda(np.concatenate([tira(v, list(range(0x60, 0x98, 4)), 15, 1), tira(v, list(range(0x98, 0xD0, 4)), 15, 1)]), "sprites_ronda_%d" % (r + 1), 2)


def nave_en(im, y, x, arriba, abajo, c1=4, c2=12):
    v = bytearray(0x800)
    v[0x20:0x40], v[0x40:0x60] = F.nave_patrones(arriba, abajo)
    P.pon(im, v, y, x, 4, c1)
    P.pon(im, v, y + 16, x, 8, c2)


def nave():
    """Cinco motores; por fila: volando, de pie y andando a la derecha, y lo mismo a la izquierda (dos dibujos de cada)."""
    im = np.full((5 * 30, 12 * 24), 14, np.uint8)
    for mot in range(5):
        x = 0
        for lado in (0, 0x14):                                        # 0x5BDA: 20 bytes despues, a la izquierda
            for t in (0x5D2C, 0x5CDC, 0x5D04):
                for k in range(2):
                    d = t + lado + 4 * mot + 2 * k
                    nave_en(im, mot * 30 - 4, x * 24 + 4, F.b(d), F.b(d + 1))
                    x += 1
    guarda(im, "nave_motores", 3)


def disparos():
    """Los siete dibujos de disparos y bombas (0x6105) y, debajo, las llamas de la bomba de fuego."""
    v = bytearray(F.fila_vram_sprites())
    im = np.full((20, 20 * 9), 1, np.uint8)
    for k in range(7):
        w = bytearray(0x800)
        w[0:32] = F.lee(F.w(0x6105 + 2 * k), 32)
        P.pon(im, w, 2, 2 + 20 * k, 0, 15)
    P.pon(im, v, 2, 142, 0x14, 6)
    P.pon(im, v, 2, 162, 0x18, 6)
    guarda(im, "disparos_y_bombas", 4)


def jefe_montado(r, dano=0, cuadro=0, tamano=(176, 200)):
    """El cuerpo, sus piezas (jefes 2 y 3) y el color del danio, sobre su fondo. b00:9DFD, 9F85, A3FE y A522."""
    col = np.frombuffer(F.colores(r)[:2048], np.uint8).copy()
    E.jefe_colores(r, dano, col)
    L = P.letras(F.patrones(r), col.tobytes(), E.BORDE_JEFE[r])
    cuerpo = P.mosaico(E.jefe_dibujo(r, cuadro), L)
    lisa = P.mosaico(np.full((tamano[0] // 8, tamano[1] // 8), E.LISA[r], np.uint8), L)
    y0, x0 = 8, 88 if r in (1, 2) else 32
    if r in (1,):
        y0, x0 = 16, 40
    if r == 5:
        y0 = 32
    lisa[y0:y0 + cuerpo.shape[0], x0:x0 + cuerpo.shape[1]] = cuerpo
    v = F.fila_vram_sprites(r)
    by, bx, _, d = F.b(0x9AED + 5 * r), F.b(0x9AEE + 5 * r), 0, F.w(0x9AF0 + 5 * r)
    # la y de un sprite es una linea menos, y el bufer empieza en la fila 2 de la pantalla
    oy, ox = y0 - (d // 32 * 8 + 16) + 1, x0 - d % 32 * 8
    if r == 1:
        for k in range(1, 4):
            q = F.b(0xA63C + k)
            P.pon(lisa, v, by + F.b(0xA5E2 + 2 * q) + oy, (bx + F.b(0xA5E3 + 2 * q) & 255) + ox, 0xAC, 7)
    if r == 2:
        for k in range(9, 0, -1):
            P.pon(lisa, v, by + F.b(0xA50E + 2 * k) + oy, (bx + F.b(0xA50F + 2 * k) & 255) + ox, 0x9C, 0x0B)
    return lisa


def jefes():
    for r in range(7):
        t = (176, 200) if r == 1 else (112, 176) if r == 2 else (96, 152)
        if r == 1:
            guarda(jefe_montado(r, 0, 0, (152, 200)), "jefe_%d_montado" % (r + 1), 3)
            continue
        p = [jefe_montado(r, 0, 0, t)]
        if r != 2 and F.w(0xA017 + 2 * r):
            p += [jefe_montado(r, k, 0, t) for k in range(1, 5)]
        guarda(p[0], "jefe_%d_montado" % (r + 1), 3)
        if len(p) > 1:
            guarda(np.concatenate(p, 1), "jefe_%d_danio" % (r + 1), 2)
        q = F.w(0x9B53 + 2 * r)
        if q:
            ns = sorted({F.b(q + k) for k in range(40)})
            guarda(np.concatenate([jefe_montado(r, 0, k, t) for k in ns], 1), "jefe_%d_dibujos" % (r + 1), 2)


def culebras():
    """Los nueve recorridos (b0D:A22F), con flechas de numero de orden: por donde sale, claro, y donde acaba, oscuro."""
    L = P.letras_ronda(7)
    paneles = []
    for k in range(9):
        m = np.full((22, 32), 0x2F, np.uint8)
        for i in range(9):
            m[7 + i, 30], m[7 + i, 31] = F.b(0xA12B + i, 0x0D), F.b(0xA134 + i, 0x0D)
        im = P.mosaico(m, L)
        p, t = 0xE6DE - 0xE580, F.w(0xA22F + 2 * k, 0x0D)
        pasos = []
        while F.b(t, 0x0D) != 0xFF:
            d = F.w(0xA20E + 2 * F.b(t, 0x0D), 0x0D)
            for _ in range(F.b(t + 1, 0x0D)):
                p += d - 0x10000 if d > 0x7FFF else d
                pasos.append(p)
            t += 2
        for i, q in enumerate(pasos):
            y, x = q // 32 * 8, q % 32 * 8
            c = (15, 7, 5, 4, 1)[min(4, i * 5 // len(pasos))]
            im[y + 1:y + 7, x + 1:x + 7] = c
        cab = np.full((12, 256), 1, np.uint8)
        rotulo(cab, 2, 4, "%d: VIDA %d, %d LETRAS A %d" % (k + 1, F.VIDA_FINAL[k], len(pasos), F.b(0xA226 + k, 0x0D)), 15)
        paneles.append(np.concatenate([cab, im, np.full((4, 256), 1, np.uint8)]))
    guarda(np.concatenate([np.concatenate(paneles[i:i + 3], 1) for i in (0, 3, 6)]), "culebras_recorridos", 1)


def main(dest):
    global DEST
    DEST = dest
    os.makedirs(dest, exist_ok=True)
    pantallas()
    rondas()
    hoja_letras()
    enemigos()
    monedas_y_globos()
    nave()
    disparos()
    jefes()
    culebras()
    print(len(HECHAS), "imagenes:", " ".join(HECHAS))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web")
