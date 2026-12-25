"""El mapa del cartucho para tools/bancos.py, medido en los bytes de la ROM.

MegaROM ASCII de 8 KB, 128 KB, 16 bancos. El arranque (0x4043-0x405B) pone los bancos 0, 1, 2 y 3 en 0x4000, 0x6000,
0x8000 y 0xA000, y despues solo se escribe el registro 0x7800: la ventana 0xA000. Hay codigo que cruza de un banco al
siguiente, asi que los cuatro primeros son UN modulo de 32 KB (b00) y cada uno de los otros doce, uno de 8 KB en 0xA000.
"""
TAM = 0x2000
ROM = "fantasyzone.rom"
MODULOS = {"b00": (0, 0x8000, 0x4000)}
MODULOS.update({"b%02X" % b: (b * TAM, TAM, 0xA000) for b in range(4, 16)})
ORDEN = list(MODULOS)
REG = 0x7800              # el unico registro del mapper que se escribe tras el arranque

# (modulo, pc de la llamada) -> banco, donde la busqueda hacia atras no vale.
BANCO_A_MANO = {}

# Tablas de saltos: (modulo, tabla, entradas[, banco de los destinos en 0xA000])
TABLAS = []


if __name__ == "__main__":
    import sys
    a = sys.argv
    if a[1] == "org":
        print("%#06x" % MODULOS["b" + a[2].upper()][2])
    elif a[1] == "parte":
        d = open(ROM, "rb").read()
        for m, (o, n, _) in MODULOS.items():
            open("work/%s.bin" % m, "wb").write(d[o:o + n])
