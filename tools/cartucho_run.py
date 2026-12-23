#!/usr/bin/env python3
"""XVM ejecutado entero en un Z80 escrito en Python (tools/z80run.py), con los ciclos de tools/ciclos.py.

La ROM son 32 KB en 0x4000-0xBFFF. El bucle del juego (0x4B5C) no espera a la pantalla: da las vueltas que el Z80 le
deja, asi que el tiempo importa. Con la ROM de una BIOS de MSX1 (variable XVM_BIOS, o la de la carpeta de abajo) se
ejecuta esa BIOS, instruccion a instruccion; sin ella, las llamadas las hace tools/bios.py y no gastan ciclos: se ve
lo mismo, pero mas deprisa.

Un cuadro: 262 lineas de 228 ciclos (59.736, 60 Hz) y una interrupcion.
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
from bios import Msx  # noqa: E402
from ciclos import ciclos  # noqa: E402

CICLOS_CUADRO = 228 * 262
BUCLE, VUELTA = 0x4B5C, 0x4C31
TECLA = {"espacio": (8, 0), "izq": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "der": (8, 7), "x": (5, 5), "z": (5, 7),
         "esc": (7, 2)}


def bios():
    """Los 16 KB de una BIOS de MSX1, o None."""
    for r in (os.environ.get("XVM_BIOS"), os.path.expanduser(
            "~/Documents/FERPECT/FERPECT MSX1/MSX MSX - Firmware/Sony HB-201P BASIC BIOS (1984)(Sony)(JP).rom")):
        if r and os.path.exists(r):
            with open(r, "rb") as f:
                return f.read()[:0x4000]
    return None


class Cartucho(Msx):
    def __init__(self, con_bios=True):
        from formatos import ROM
        super().__init__(ROM.b, 0x4000)
        self.mem[0xFD9A:0xFFCA] = bytes([0xC9]) * (0xFFCA - 0xFD9A)      # los ganchos
        self.mem[0xFCC1:0xFCC9] = bytes(8)                              # ninguna ranura expandida
        self.mem[0x0006] = self.mem[0x0007] = 0x98
        self.mem[0xF3E0] = 0xE0
        b = bios() if con_bios else None
        self.real = b is not None
        if self.real:
            self.mem[:0x4000] = b
        self.iff = True
        self.ciclos = self.total = 0
        self.cuadro = self.vueltas = 0
        self.ejecutado = set()
        self.psg_escr = []                                             # lo escrito en el PSG en este cuadro
        self.estado = 0
        self.ranuras = 0xD4                                            # BIOS, el cartucho en la 1 y RAM en la 3
        self._psg_reg = 0
        maq, escribe, lee = self.maq, self.maq.escribe, self.maq.lee

        def sale(p, v):
            p &= 0xFF
            if p == 0xA8:
                self.ranuras = v
            elif p == 0xA0:
                self._psg_reg = v & 15
            elif p == 0xA1 and self._psg_reg < 14:
                self.psg_escr.append((self._psg_reg, v))
            escribe(p, v)

        def entra(p):
            p &= 0xFF
            if p == 0x99:
                self.vdp.medio = None
                v, self.estado = self.estado, 0
                return v
            if p == 0xA8:
                return self.ranuras
            if p == 0xAA:
                return maq.fila
            return lee(p)
        maq.escribe, maq.lee = sale, entra
        self.sp = 0xF380
        self._push(0)
        self.pc = 0x400C

    def _escribir(self, d, v):
        d &= 0xFFFF
        if d >= 0xC000:
            self.mem[d] = v & 0xFF

    def _bios(self):
        pc = self.pc
        if pc == 0x0024:                                               # ENASLT
            self.pc = self._pop()
        elif pc == 0x0141:
            self.a = self.maq.teclado[self.a]
            self.pc = self._pop()
        elif pc == 0x00D5:                                             # GTSTCK: solo los cursores
            f = 0
            if self.a == 0:
                t = ~self.maq.teclado[8] >> 4
                f = {1: 7, 2: 1, 4: 5, 8: 3, 3: 8, 10: 2, 12: 4, 5: 6}.get(t & 15, 0)
            self.a = f
            self.pc = self._pop()
        elif pc == 0x00D8:
            self.a = 0
            self.pc = self._pop()
        else:
            super()._bios()
            if pc in (0x0047, 0x0050, 0x0053):
                self.iff = True

    def paso(self):
        pc = self.pc
        if pc < 0x4000 and not self.real:
            self._bios()
            return
        op = self.mem[pc]
        if op == 0xF3:
            self.iff = False
        elif op == 0xFB:
            self.iff = True
        if pc >= 0x4000:
            self.ejecutado.add(pc)
            if pc == VUELTA:
                self.vueltas += 1
        bc = self.bc
        self._una()
        self.ciclos += ciclos(self.mem, pc, self.pc, bc, self.bc)

    def interrumpe(self):
        self.iff = False
        self.estado = 0x80
        self._push(self.pc)
        if self.real:
            self.pc = 0x0038
            return
        af = self.a << 8 | self.f                                      # lo que apila la BIOS antes de H.KEYI
        for v in (self.hl, self.de, self.bc, af, self.hl_, self.de_, self.bc_, self.af_, self.iy, self.ix):
            self._push(v)
        self._push(0)
        self.pc = 0xFD9A

    def un_cuadro(self):
        self.psg_escr = []
        while self.ciclos < CICLOS_CUADRO:
            self.paso()
        self.ciclos -= CICLOS_CUADRO
        self.cuadro += 1
        pend = True
        while pend:                                                    # con las interrupciones cerradas, espera
            if self.iff and self.mem[(self.pc - 1) & 0xFFFF] != 0xFB:
                self.interrumpe()
                pend = False
            else:
                self.paso()

    def cuadros(self, n, cada=None):
        for _ in range(n):
            self.un_cuadro()
            if cada:
                cada(self)

    def hasta_vuelta(self, tope=4_000_000):
        """Hasta el principio de la vuelta siguiente (0x4B5C)."""
        n = 0
        while True:
            if self.ciclos >= CICLOS_CUADRO and self.iff and self.mem[(self.pc - 1) & 0xFFFF] != 0xFB:
                self.ciclos -= CICLOS_CUADRO
                self.cuadro += 1
                self.interrumpe()
            antes = self.pc
            self.paso()
            n += 1
            if self.pc == BUCLE and antes != 0x70A5:                   # volver de la interrupcion no es otra vuelta
                return
            assert n < tope, "no llega a 0x4B5C (pc %04X)" % self.pc

    def pulsa(self, *teclas):
        self.maq.teclado[:] = bytes([0xFF]) * 12
        for t in teclas:
            f, b = TECLA[t]
            self.maq.teclado[f] &= ~(1 << b) & 0xFF

    def foto(self, escala=1):
        import vdp
        return vdp.imagen(bytes(self.vdp.vram), bytes(self.vdp.regs), escala)


if __name__ == "__main__":
    g = Cartucho()
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 60
    g.cuadros(n)
    g.foto(2).save(sys.argv[2] if len(sys.argv) > 2 else "work/cuadro.png")
    print("cuadro", g.cuadro, "vueltas", g.vueltas, "pc %04X" % g.pc, "regs", bytes(g.vdp.regs).hex(" "), "BIOS" if g.real else "")
