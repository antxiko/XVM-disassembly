"""Lo que se afirma del cartucho, comprobado contra sus bytes y su listado.

Con la ROM delante se lee ella; sin ella (un clon del repositorio), el binario que sale de reensamblar
el listado (`make verify` lo deja en work/xvm.bin, igual que la ROM byte a byte).
"""

import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402

ASM = os.path.join(RAIZ, "src", "xvm.asm")
_D = {}


def m(a, n=1):
    if "rom" not in _D:
        _D["rom"] = F.Rom()
    return _D["rom"].m(a, n)


def lineas():
    if "asm" not in _D:
        with open(ASM, encoding="utf-8") as f:
            _D["asm"] = f.read().splitlines()
    return _D["asm"]


def instrucciones():
    if "ins" not in _D:
        out = {}
        for ln in lineas():
            g = re.match(r"^\t(\S.*?)\s*;([0-9a-f]{4})", ln)
            if g and not g.group(1).startswith("def"):
                out[int(g.group(2), 16)] = re.sub(r"\s+", " ", g.group(1)).strip()
        _D["ins"] = out
    return _D["ins"]


def quien_toca(texto):
    return sorted(a for a, i in instrucciones().items() if texto in i)


class Cartucho(unittest.TestCase):
    def test_cabecera_y_sobra(self):
        self.assertEqual(m(0x4000, 12), bytes([0x41, 0x42, 0x0C, 0x40] + [0] * 8))
        self.assertEqual(len(F.Rom().b), 0x8000)
        self.assertEqual(quien_toca("0bff1h"), [])

    def test_saltos_indirectos(self):
        self.assertEqual(quien_toca("jp (hl)"), [0x5AF1, 0x73F1])


class Fases(unittest.TestCase):
    def test_van_pegadas(self):
        """Cada fase acaba justo donde empieza la siguiente, y la tercera donde empiezan los objetivos."""
        self.assertEqual([F.fase(f)[1] + 1 for f in range(3)], [0x9284, 0xA691, 0xB8C7])
        self.assertEqual([len(F.fase(f)[0]) for f in range(3)], [384, 384, 388])

    def test_cuentas_de_la_web(self):
        for f, (aire, tierra, control) in enumerate([(73, 49, 9), (87, 39, 11), (125, 49, 9)]):
            s = [q[0] for _, _, suc in F.fase(f)[0] for q in suc]
            self.assertEqual((s.count("aire"), s.count("tierra"), s.count("guarda"), s.count("premio")), (aire, tierra, control, 0))

    def test_tipos_que_no_salen(self):
        salen = set().union(*(F.tipos_de_fase(f) for f in range(3)))
        self.assertEqual(set(range(1, 0x22)) - salen - set(F.SUELTA.values()), {0x09, 0x0B, 0x0D, 0x0F, 0x11, 0x14, 0x15})


class Secretos(unittest.TestCase):
    def test_la_ronda_solo_se_escribe(self):
        """0xC192 se pone a 1, se sube y se escribe en pantalla; 0x4E85 no la llama nadie."""
        self.assertEqual(quien_toca("0c192h"), [0x490B, 0x4A1C, 0x4E85, 0x4EA3])

    def test_el_volumen_que_cae_de_golpe(self):
        ins = instrucciones()
        self.assertEqual((ins[0x782C], ins[0x782F], ins[0x7830]), ("ld hl,0c41bh", "dec a", "cp b"))
        self.assertEqual((ins[0x785D], ins[0x7860], ins[0x7863]), ("ld hl,0c41bh", "call lee_voz", "dec a"))

    def test_la_grabacion(self):
        self.assertEqual(quien_toca("0e439h"), [0x5C96, 0x5CAC])
        self.assertEqual(0xE439 - 0xC439, 8192)


if __name__ == "__main__":
    unittest.main()
