#!/usr/bin/env python3
"""Quien juega en las GIF: un piloto que decide con las reglas del listado y las fichas de la RAM.

    la nave          0xC1DA y 0xC1DB; un punto por vuelta segun 0xC1DE (0x5B65), hasta la fila 176 y la columna 160
    el choque        a menos de 14 puntos en las dos direcciones de cualquier ficha del aire (0x5B29)
    el disparo       solo al pulsar (0x44FF): una vuelta si y otra no; da a menos de 14 puntos de lado (0x5AF2)
    la bomba         sale 8 puntos por delante, sube 50 vueltas y da a menos de 16 (0x5615, 0x55B5, 0x58A4)
    el premio        a menos de 16 puntos (0x5554)

Las fichas se llevan en linea recta con lo que se han movido en las ultimas vueltas, y de los nueve rumbos se coge el que
no choca en las 40 siguientes y deja la nave mejor puesta.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cartucho_run import Cartucho  # noqa: E402

RUMBOS = [(dy, dx) for dy in (0, -1, 1) for dx in (0, -1, 1)]


def empieza():
    """Del encendido al bucle del juego: espacio en el menu (0x43A9) y la musica de empezar (0x4B2E)."""
    g = Cartucho()
    g.cuadros(60)
    g.pulsa("espacio")
    g.cuadros(20)
    g.pulsa()
    g.hasta_vuelta()
    return g


class Piloto:
    def __init__(self, g):
        self.g, self.antes, self.n = g, {}, 0
        self.rumbo = (0, 0)
        self.otro = 0
        self.afan = 1.0                                # cuanto pesa el objetivo frente al peligro

    def fichas(self):
        """[(y, x, vy, vx)] del aire: la velocidad, la media de las ultimas 8 vueltas."""
        m, ahora, out = self.g.mem, {}, []
        for k in range(16):
            a = 0xC28F + 8 * k
            t = m[a]
            if t in (0, 0xFF):
                continue
            y, x = m[a + 2], m[a + 3]
            y = y - 256 if y >= 0xEF else y
            h = [q for q in self.antes.get(k, []) if q[0] == t][-8:]
            if h and (abs(h[-1][1] - y) > 4 or abs(h[-1][2] - x) > 4):
                h = []
            vy, vx = ((y - h[0][1]) / len(h), (x - h[0][2]) / len(h)) if h else (1.0, 0.0)
            ahora[k] = h + [(t, y, x)]
            out.append((y, x, vy, vx, t))
        self.antes = ahora
        return out

    def quiere(self, fs):
        """La columna y la fila que convienen: el premio, el objetivo de tierra mas cercano o el enemigo de delante."""
        m = self.g.mem
        y, x = m[0xC1DA], m[0xC1DB]
        if m[0xC1EC]:
            return max(60, min(170, m[0xC1EE] + 10)), m[0xC1EF], 3.0
        tierra = [(m[a + 2], m[a + 3]) for a in range(0xC1F7, 0xC28F, 8) if m[a] not in (0, 0xFE, 0xFF)]
        tierra = [(q, p) for q, p in tierra if q < 0xC0 and 20 < q + 68 < 172]
        if tierra:
            if self.otro:                              # tras un fallo, otro objetivo
                q, p = sorted(tierra)[self.otro % len(tierra)]
            else:
                q, p = max(tierra, key=lambda t: (t[0] // 16, -abs(t[1] - x)))
            return q + 11 + 58, p, 4.0
        aire = [f for f in fs if f[0] < y - 20 and f[4] not in (0x13, 0x14, 0x16, 0x17, 0x18, 0x21)]
        if aire:
            return 150, max(aire)[1], 1.0
        return 150, 80, 0.5

    def teclas(self):
        m = self.g.mem
        self.n += 1
        fs = self.fichas()
        y, x, v = m[0xC1DA], m[0xC1DB], m[0xC1DE] / 256
        if self.n % 3 == 1:
            ty, tx, peso = self.quiere(fs)
            mejor = None
            for dy, dx in RUMBOS:
                coste = 0.05 if (dy, dx) != self.rumbo else 0
                for t in range(1, 41):
                    py = min(176, max(0, y + dy * v * min(t, 32)))
                    px = min(160, max(0, x + dx * v * min(t, 32)))
                    for fy, fx, vy, vx, _ in fs:
                        a, b = abs(fy + vy * t - py), abs(fx + vx * t - px)
                        if a < 17 and b < 17:
                            coste += (41 - t) ** 2 / 40 * (1 if a < 15 and b < 15 else 0.1)
                ny, nx = min(176, max(0, y + dy * 10)), min(160, max(0, x + dx * 10))
                coste += self.afan * peso * (abs(ny - ty) * 0.03 + abs(nx - tx) * 0.05)
                if mejor is None or coste < mejor[0]:
                    mejor = (coste, (dy, dx))
            self.rumbo = mejor[1]
        k = []
        dy, dx = self.rumbo
        k += ["arriba"] if dy < 0 else ["abajo"] if dy > 0 else []
        k += ["izq"] if dx < 0 else ["der"] if dx > 0 else []
        if self.n % 2:
            k.append("espacio")
            for a in range(0xC1F7, 0xC28F, 8):
                if m[a] not in (0, 0xFE, 0xFF) and abs(m[a + 3] - x) < 13 and abs(m[a + 2] + 14 - (y - 58)) < 13:
                    k.append("z")
                    break
        return k

    def vuelta(self):
        self.g.pulsa(*self.teclas())
        self.g.hasta_vuelta()
