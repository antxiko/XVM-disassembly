"""Lo que tools/formatos.py lee de la ROM, contra el cartucho ejecutado."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
from cartucho_run import Cartucho  # noqa: E402

SP = 0xEFF0


def llama(g, d, sp=SP):
    """`call d` con las interrupciones fuera."""
    g.sp = sp
    g._push(0xFFF0)
    g.pc = d
    n = 0
    while g.pc != 0xFFF0:
        g.paso()
        n += 1
        assert n < 9_000_000


def en_juego(f=0):
    """La maquina con la pantalla de la partida montada en la fase f (0-2)."""
    g = Cartucho(con_bios=False)
    llama(g, 0x4035)
    for a, d in ((0x4A22, 0),):
        g.mem[0xC17D] = F.FASES[f] & 255
        g.mem[0xC17E] = F.FASES[f] >> 8
    g.mem[0xC190], g.mem[0xC192] = f, 1
    g.mem[0xC18C] = 1                          # sin sonido ni vidas
    llama(g, 0x45AF)
    llama(g, 0x4CEB)
    llama(g, 0x535C)
    return g


def caracter(g, n, tercio):
    k = 0x800 * tercio + 8 * n
    return bytes(g.vdp.vram[k:k + 8]), bytes(g.vdp.vram[0x2000 + k:0x2008 + k])


class Fases(unittest.TestCase):
    def test_las_tres_fases_enteras(self):
        """Cada fila que baja (0x4779), casilla a casilla: el dibujo y el color, hasta el final de la fase."""
        for f in range(3):
            filas, fin = F.fase(f)
            g = en_juego(f)
            mal = casillas = 0
            for n, (_, linea, _) in enumerate(filas):
                if n >= 24:
                    g.mem[0xC0BE] = 1
                    llama(g, 0x4779)
                    fila = 0
                else:
                    fila = 23 - n
                if n < 23:
                    continue
                for y, (_, ln, _) in ([(23 - k, filas[k]) for k in range(24)] if n == 23 else [(0, filas[n])]):
                    for c, v in enumerate(ln):
                        ch = g.vdp.vram[0x1800 + 32 * y + c]
                        casillas += 1
                        mal += caracter(g, ch, y // 8) != tuple(F.casilla(v))
            self.assertEqual((f, mal), (f, 0))
            self.assertEqual(casillas, 22 * len(filas))
            self.assertEqual(g.mem[0xC185], 1)
            self.assertEqual(g.mem[0xC08F] | g.mem[0xC090] << 8, fin)

    def test_sprites(self):
        for f in range(3):
            g = Cartucho(con_bios=False)
            for d, s, n in ((0x3800, 0x6426, 0x400), (0x3F40, 0x6826, 0xC0)):
                g.vdp.vram[d:d + n] = F.ROM.m(s, n)
            g.mem[0xC190] = f
            llama(g, 0x4CEB)
            for n in range(0x80, 0xE8, 4):
                self.assertEqual(bytes(g.vdp.vram[0x3800 + 8 * n:0x3820 + 8 * n]), F.sprite(n, f))


class Aire(unittest.TestCase):
    def test_dibujo_color_y_puntos(self):
        """Cada tipo puesto en una ficha: 0x5A2F deja su dibujo y su color; 0x5AAB suma sus puntos."""
        for t in range(1, F.TIPOS_AIRE + 1):
            g = Cartucho(con_bios=False)
            _, puntos, color, dib = F.aire(t)
            g.mem[0xC179] = 3                  # el tiempo parado: no se mueve
            g.mem[0xC1D3] = 1                  # sin nave
            for e in range(len(dib)):
                g.mem[0xC30F:0xC317] = bytes([t, e, 60, 60, 0, 0, 1, 0])
                llama(g, 0x5A2F)
                self.assertEqual((t, e, g.mem[0xC313], g.mem[0xC314]), (t, e, dib[e], color))


class NuncaDispara(unittest.TestCase):
    def fichas_que_aparecen(self, tipo):
        """El tipo solo, con la nave a 48 puntos mas abajo desde que nace y en cada fila que pisa."""
        g = Cartucho(con_bios=False)
        g.mem[0xC1D3] = 1
        a = 0xC28F
        g.mem[a:a + 8] = bytes([tipo, 0, 30, 60, 0, 0, 1, 0])
        vistos = set()
        for _ in range(600):
            g.mem[0xC1DA], g.mem[0xC1DB] = (g.mem[a + 2] + 48) & 255, 60
            llama(g, 0x59BE)
            vistos |= {g.mem[a + 8 * k] for k in range(1, 16)}
        return sorted(vistos - {0})

    def test_el_1b_no_dispara_y_el_1a_si(self):
        self.assertEqual(self.fichas_que_aparecen(0x1B), [])
        self.assertEqual(self.fichas_que_aparecen(0x1A), [0x13])


class Sonido(unittest.TestCase):
    def test_pistas_pegadas(self):
        """Las 15 pistas ocupan de 0x7B3E a 0x7EDC sin huecos, quitando las dos tablas."""
        import sonidos as S
        tr = sorted((a, S.fin(a)) for a in S.pistas())
        self.assertEqual((tr[0][0], tr[-1][1]), (0x7B3E, 0x7EDC))
        huecos = [(a[1], b[0]) for a, b in zip(tr, tr[1:]) if a[1] != b[0]]
        self.assertEqual(huecos, [(0x7BE6, 0x7BF4)])


if __name__ == "__main__":
    unittest.main()
