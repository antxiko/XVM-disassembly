#!/usr/bin/env python3
"""Los quince sonidos de XVM, sacados ejecutando el motor del cartucho (0x70CA para pedirlo y 0x70BB, sesenta veces por
segundo): lo que escribe en el PSG va a tools/psg_sintesis.py. Las del nombre, la fase y el final de la fase no acaban nunca (llevan
la orden 0xFD): van dos vueltas y se apagan.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402

LARGO = {0xF1: 2, 0xF2: 1, 0xF3: 1, 0xF4: 1, 0xF5: 1, 0xF6: 1, 0xF8: 1, 0xF9: 1, 0xFA: 1, 0xFC: 1, 0xFF: 1}


def pistas():
    return [F.ROM.w(0x7B2E + 2 * k) for k in range(8)] + [F.ROM.w(0x7BE6 + 2 * k) for k in range(7)]


def fin(a):
    """El byte de detras del 0xFE que acaba la pista."""
    while True:
        v = F.ROM.c(a)
        a += 1 + LARGO.get(v, 0)
        if v == 0xFE:
            return a


def repite(a):
    """Lleva la orden 0xFD?"""
    f = fin(a)
    while a < f:
        v = F.ROM.c(a)
        if v == 0xFD:
            return True
        a += 1 + LARGO.get(v, 0)
    return False


def captura(numero, vueltas=2, tope=30000):
    from cartucho_run import Cartucho
    g = Cartucho(con_bios=False)

    def llama(d):
        g.sp = 0xEFF0
        g._push(0xFFF0)
        g.pc = d
        while g.pc != 0xFFF0:
            g.paso()
    llama(0x7053)
    g.a, g.psg_escr = numero, []
    llama(0x70CA)
    out, n, antes = [g.psg_escr], 0, g.mem[0xC319]
    for _ in range(tope):
        g.psg_escr = []
        llama(0x70BB)
        out.append(g.psg_escr)
        if numero < 0x80:
            if not g.mem[0xC3DE] & 1:
                return out, False
        else:
            if antes and not g.mem[0xC319]:
                n += 1
                if not g.mem[0xC3DD]:
                    return out, False
                if n == vueltas:
                    return out, True
            antes = g.mem[0xC319]
    raise RuntimeError("no acaba")


def mp3s(carpeta):
    import numpy as np
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for nombre, num in [("fx_" + n, k + 1) for k, n in enumerate(F.EFECTOS)] + [(n, 0x80 + k) for k, n in enumerate(F.MUSICAS)]:
        cuadros, sinfin = captura(num)
        assert not ps.sonido_mudo(cuadros), nombre
        largo = len(cuadros)
        onda = ps.sintetiza(cuadros + [[]] * 6, 60, {7: 0xB8})
        if sinfin:
            onda = onda.astype(float)
            onda[-88200:] *= np.linspace(1, 0, 88200)
            onda = onda.astype(np.int16)
        ps.a_mp3(onda, os.path.join(carpeta, nombre + ".mp3"))
        print(nombre, largo, "cuadros", "%.1f s" % (largo / 60), "dos vueltas" if sinfin else "")


if __name__ == "__main__":
    mp3s(sys.argv[1] if len(sys.argv) > 1 else "docs/audio")
