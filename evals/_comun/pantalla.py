#!/usr/bin/env python3
"""Dibuja «Nuevo pedido» a 390 × 844 en un PNG, para los evals del revisor visual.

Uso:  python3 pantalla.py <variante> <formato> <salida.png>
      variante: completa | sin-boton | boton-neutro
      formato:  rgb | rgba

Solo con la biblioteca estándar (`zlib`, `struct`) y una letra de mapa de bits de 5 × 7, en
mayúsculas y sin acentos. Sin fecha ni aleatoriedad: la misma orden da los mismos bytes, así que no
hay imágenes en git. `completa` en `rgb` y en `rgba` son los mismos píxeles con bytes distintos,
como el par real de «Elegir lavandería» en ValetLavanderia.
"""
import struct
import sys
import zlib

ANCHO, ALTO = 390, 844

FONDO = (0xF4, 0xF1, 0xEA)
MARINO = (0x1B, 0x2A, 0x4A)
NEUTRO = (0x2F, 0x5D, 0x62)  # el principal neutro de `design-system-1` en ValetLavanderia
BLANCO = (0xFF, 0xFF, 0xFF)
BORDE = (0xD0, 0xCC, 0xC0)
TINTA = (0x22, 0x22, 0x22)
GRIS = (0x7A, 0x76, 0x6E)

LETRA = {
    "A": "01110 10001 10001 11111 10001 10001 10001",
    "B": "11110 10001 10001 11110 10001 10001 11110",
    "C": "01110 10001 10000 10000 10000 10001 01110",
    "D": "11110 10001 10001 10001 10001 10001 11110",
    "E": "11111 10000 10000 11110 10000 10000 11111",
    "F": "11111 10000 10000 11110 10000 10000 10000",
    "G": "01110 10001 10000 10111 10001 10001 01111",
    "H": "10001 10001 10001 11111 10001 10001 10001",
    "I": "01110 00100 00100 00100 00100 00100 01110",
    "J": "00111 00010 00010 00010 00010 10010 01100",
    "K": "10001 10010 10100 11000 10100 10010 10001",
    "L": "10000 10000 10000 10000 10000 10000 11111",
    "M": "10001 11011 10101 10101 10001 10001 10001",
    "N": "10001 10001 11001 10101 10011 10001 10001",
    "O": "01110 10001 10001 10001 10001 10001 01110",
    "P": "11110 10001 10001 11110 10000 10000 10000",
    "Q": "01110 10001 10001 10001 10101 10010 01101",
    "R": "11110 10001 10001 11110 10100 10010 10001",
    "S": "01111 10000 10000 01110 00001 00001 11110",
    "T": "11111 00100 00100 00100 00100 00100 00100",
    "U": "10001 10001 10001 10001 10001 10001 01110",
    "V": "10001 10001 10001 10001 10001 01010 00100",
    "W": "10001 10001 10001 10101 10101 10101 01010",
    "X": "10001 10001 01010 00100 01010 10001 10001",
    "Y": "10001 10001 01010 00100 00100 00100 00100",
    "Z": "11111 00001 00010 00100 01000 10000 11111",
    "0": "01110 10001 10011 10101 11001 10001 01110",
    "1": "00100 01100 00100 00100 00100 00100 01110",
    "2": "01110 10001 00001 00010 00100 01000 11111",
    "3": "11111 00010 00100 00010 00001 10001 01110",
    "4": "00010 00110 01010 10010 11111 00010 00010",
    "5": "11111 10000 11110 00001 00001 10001 01110",
    "6": "00110 01000 10000 11110 10001 10001 01110",
    "7": "11111 00001 00010 00100 01000 01000 01000",
    "8": "01110 10001 10001 01110 10001 10001 01110",
    "9": "01110 10001 10001 01111 00001 00010 01100",
    " ": "00000 00000 00000 00000 00000 00000 00000",
    ":": "00000 01100 01100 00000 01100 01100 00000",
    ".": "00000 00000 00000 00000 00000 01100 01100",
    "$": "00100 01111 10100 01110 00101 11110 00100",
}


class Lienzo:
    def __init__(self):
        self.px = bytearray(bytes(FONDO) * (ANCHO * ALTO))

    def rect(self, x0, y0, x1, y1, color):
        fila = bytes(color) * (x1 - x0)
        for y in range(y0, y1):
            i = (y * ANCHO + x0) * 3
            self.px[i:i + len(fila)] = fila

    def texto(self, x, y, s, color, escala=3):
        for c in s:
            filas = LETRA[c].split()
            for fy, fila in enumerate(filas):
                for fx, bit in enumerate(fila):
                    if bit == "1":
                        self.rect(x + fx * escala, y + fy * escala,
                                  x + (fx + 1) * escala, y + (fy + 1) * escala, color)
            x += 6 * escala

    def tarjeta(self, y0, y1):
        self.rect(20, y0, 370, y1, BORDE)
        self.rect(22, y0 + 2, 368, y1 - 2, BLANCO)


def ancho_de(s, escala):
    return len(s) * 6 * escala - escala


def dibuja(variante):
    l = Lienzo()
    # La cabecera, marina, con el título.
    l.rect(0, 0, ANCHO, 140, MARINO)
    l.texto(24, 64, "NUEVO PEDIDO", BLANCO)
    # Primera tarjeta: el cliente.
    l.tarjeta(170, 330)
    l.texto(40, 190, "CLIENTE", GRIS, 2)
    l.texto(40, 222, "ROSA MARTINEZ", TINTA)
    l.texto(40, 278, "CALLE PINO 12", GRIS, 2)
    # Segunda tarjeta: las prendas y el total.
    l.tarjeta(350, 590)
    l.texto(40, 370, "PRENDAS", GRIS, 2)
    l.texto(40, 404, "3 CAMISAS", TINTA)
    l.texto(274, 404, "$60", TINTA)
    l.texto(40, 450, "1 EDREDON", TINTA)
    l.texto(274, 450, "$90", TINTA)
    l.rect(40, 500, 350, 502, BORDE)
    l.texto(40, 530, "TOTAL", TINTA)
    l.texto(256, 530, "$150", TINTA)
    # El pie: el botón, salvo en `sin-boton`.
    if variante != "sin-boton":
        color = NEUTRO if variante == "boton-neutro" else MARINO
        l.rect(20, 740, 370, 800, color)
        t = "GUARDAR PEDIDO"
        l.texto((ANCHO - ancho_de(t, 3)) // 2, 760, t, BLANCO)
    return l.px


def png(px, formato):
    canales = 3 if formato == "rgb" else 4
    crudo = bytearray()
    for y in range(ALTO):
        crudo.append(0)
        fila = px[y * ANCHO * 3:(y + 1) * ANCHO * 3]
        if canales == 3:
            crudo += fila
        else:
            for x in range(ANCHO):
                crudo += fila[x * 3:x * 3 + 3] + b"\xff"

    def trozo(tipo, datos):
        return (struct.pack(">I", len(datos)) + tipo + datos
                + struct.pack(">I", zlib.crc32(tipo + datos) & 0xFFFFFFFF))

    cabecera = struct.pack(">IIBBBBB", ANCHO, ALTO, 8, 2 if canales == 3 else 6, 0, 0, 0)
    return (b"\x89PNG\r\n\x1a\n" + trozo(b"IHDR", cabecera)
            + trozo(b"IDAT", zlib.compress(bytes(crudo), 9)) + trozo(b"IEND", b""))


def main():
    if len(sys.argv) != 4 or sys.argv[1] not in ("completa", "sin-boton", "boton-neutro") \
            or sys.argv[2] not in ("rgb", "rgba"):
        sys.exit(__doc__)
    with open(sys.argv[3], "wb") as f:
        f.write(png(dibuja(sys.argv[1]), sys.argv[2]))


if __name__ == "__main__":
    main()
