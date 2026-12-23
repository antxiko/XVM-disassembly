#!/usr/bin/env python3
"""Las GIF de XVM, grabadas ejecutando el cartucho (tools/cartucho_run.py, con la BIOS para que el tiempo sea el suyo).

    aire_XX        cada tipo de enemigo solo, con el mapa quieto, desde que entra hasta que se va
    tierra_X       cada objetivo de tierra
    premios        S, P, T y O, cayendo y cogidos
    fase_X         el piloto de tools/partida.py jugando; fin_X, el final de cada fase y su mensaje
    ...            ver ESCENAS

Lo que se toca en la RAM se dice en cada funcion.

Uso: escenas.py <carpeta> [escena...]
"""
import os
import pickle
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
import partida as P  # noqa: E402
import vdp  # noqa: E402
from cartucho_run import BUCLE, CICLOS_CUADRO, Cartucho  # noqa: E402
from PIL import Image  # noqa: E402

WORK = os.path.join(os.path.dirname(AQUI), "work")
CAMPO = (0, 0, 176, 192)
REG = ("a", "f", "b", "c", "d", "e", "h", "l", "ix", "iy", "sp", "pc", "af_", "bc_", "de_", "hl_", "iff", "ciclos",
       "estado")


def guarda(g):
    return {"mem": bytes(g.mem), "vram": bytes(g.vdp.vram), "regs": bytes(g.vdp.regs), "dir": g.vdp.dir,
            "medio": g.vdp.medio, "z": {k: getattr(g, k) for k in REG}}


def repon(e):
    g = Cartucho()
    g.mem[:], g.vdp.vram[:], g.vdp.regs[:] = e["mem"], e["vram"], e["regs"]
    g.vdp.dir, g.vdp.medio = e["dir"], e["medio"]
    for k, v in e["z"].items():
        setattr(g, k, v)
    return g


def en_fase(f, control=None):
    """El bucle del juego recien empezada la fase f (0-2), o desde un punto de control: 0xC190 y 0xC17D tocados."""
    ruta = os.path.join(WORK, "estado_%d_%04X.pkl" % (f, control or 0))
    if not os.path.exists(ruta):
        g = P.empieza()
        p = control or F.FASES[f]
        g.mem[0xC190] = f
        g.mem[0xC17D], g.mem[0xC17E] = p & 255, p >> 8
        g.pc = 0x4A4F                                  # como al empezar otra vida
        g.paso()
        g.hasta_vuelta()
        with open(ruta, "wb") as h:
            pickle.dump(guarda(g), h)
    with open(ruta, "rb") as h:
        return repon(pickle.load(h))


class Toma:
    """Una imagen cada `cada` cuadros de la pantalla."""

    def __init__(self, g, caja=None, cada=2):
        self.g, self.caja, self.cada = g, caja, cada
        self.gif, self.sig = vdp.Gif(), g.cuadro

    def mira(self):
        n = self.g.cuadro
        if n >= self.sig:
            im = self.g.foto()
            k = self.cada * max(1, (n - self.sig) // self.cada + 1)
            self.gif.pon(im.crop(self.caja) if self.caja else im, k)
            self.sig += k

    def vueltas(self, n, teclas=(), antes=None, hasta=None):
        for k in range(n):
            if antes:
                antes(k)
            self.g.pulsa(*(teclas(k) if callable(teclas) else teclas))
            self.g.hasta_vuelta()
            self.mira()
            if hasta and hasta():
                return True
        return False

    def cuadros(self, n):
        for _ in range(n):
            self.g.un_cuadro()
            self.mira()

    def guarda(self, sal, nombre):
        r = os.path.join(sal, nombre + ".gif")
        self.gif.guarda(r)
        print(nombre, len(self.gif), "imagenes", os.path.getsize(r) // 1024, "KB", flush=True)


def quieto(g):
    """El mapa no baja y no hay nadie: 0xC0BE siempre a tope y las 16 fichas vacias."""
    g.mem[0xC0BE] = 0xFF


def vacia(g):
    for a in range(0xC28F, 0xC30F):
        g.mem[a] = 0


def fase_de(t):
    f = next((k for k in range(3) if t in F.tipos_de_fase(k)), None)
    if f is None:
        quien = [a for a, b in F.SUELTA.items() if b == t]
        f = next((k for k in range(3) for q in quien if q in F.tipos_de_fase(k)), 0)
    return f


def aire(sal):
    """Cada tipo que mueve su propia rutina: 1-0x12 y 0x1A-0x20 puestos en la columna 40 como lo haria 0x471F."""
    for t in list(range(1, 0x13)) + list(range(0x1A, 0x21)):
        g = en_fase(fase_de(t))
        vacia(g)
        a = 0xC28F
        g.mem[a:a + 8] = bytes([t, 0, 0xF0, 40, 0, 0, 1, 0])
        g.mem[0xC1DA], g.mem[0xC1DB] = 150, 88
        toma = Toma(g, CAMPO)
        toma.vueltas(420, antes=lambda k: quieto(g), hasta=lambda: not any(g.mem[0xC28F + 8 * i] for i in range(16)))
        toma.guarda(sal, "aire_%02x" % t)


def tierra(sal):
    """Los cuatro objetivos, solos en su fase, hasta que la bomba da en ellos."""
    for t, f in ((0, 0), (1, 0), (2, 0), (3, 1)):
        g = en_fase(f)
        vacia(g)
        m = g.mem
        # como 0x462E: tipo, dibujo, fila, columna, primer caracter; y sus cuatro caracteres en la pantalla
        a = 0xC1F7
        m[a:a + 8] = bytes([t + 1, 0, 64, 72, 4, 1, 40, 0])
        for q in range(4):
            y, x = 9 - q // 2, 9 + q % 2
            g.vdp.vram[0x1800 + 32 * y + x] = 4 + q
            for ter in range(3):
                k = 0x800 * ter + 8 * (4 + q)
                pat, col = F.pieza(t, 0, q)
                g.vdp.vram[k:k + 8], g.vdp.vram[0x2000 + k:0x2008 + k] = pat, col
        m[0xC1DA], m[0xC1DB] = 150, 20
        toma = Toma(g, CAMPO)
        toma.vueltas(330, antes=lambda k: quieto(g))
        m[0xC1DA], m[0xC1DB] = 124, 72                   # y ahora la nave debajo, con la bomba
        m[0xC1D3] = 0
        vacia(g)
        toma.vueltas(110, teclas=lambda k: ["z"] if k == 2 else [], antes=lambda k: quieto(g))
        toma.guarda(sal, "tierra_%d" % t)


def premios(sal):
    """S, P, T y O: 0xC1EC puesto a mano 60 puntos por encima de la nave y 60 a su izquierda: se mece hacia ella."""
    for t, nombre in ((1, "velocidad"), (2, "laser"), (3, "tiempo"), (4, "vida")):
        g = en_fase(0)
        vacia(g)
        m = g.mem
        m[0xC1EC], m[0xC1EE], m[0xC1EF], m[0xC1ED], m[0xC1F1] = t, 90, 20, 0, 64
        m[0xC1DA] = 150
        if t == 3:                                     # con tres enemigos que se quedan clavados
            for k, x in enumerate((20, 100, 140)):
                m[0xC297 + 8 * k:0xC29F + 8 * k] = bytes([6, 0, 250 - 20 * k & 255, x, 0, 0, 1, 0])
        toma = Toma(g, None if t == 4 else CAMPO)

        def teclas(k):
            if t == 2 and k % 12 == 0:
                return ["espacio"]
            if t == 1 and k > 60:
                return [("izq", "arriba", "der", "abajo")[(k // 40) % 4]]
            return []
        toma.vueltas({1: 330, 2: 160, 3: 520, 4: 130}[t], teclas, antes=lambda k: quieto(g))
        toma.guarda(sal, "premio_" + nombre)


def muerte(sal):
    g = en_fase(0)
    vacia(g)
    g.mem[0xC28F:0xC297] = bytes([6, 0, 90, 80, 0, 0, 1, 0])
    toma = Toma(g, CAMPO)
    toma.vueltas(180, antes=lambda k: quieto(g))
    toma.guarda(sal, "muerte")


def armas(sal):
    """El disparo, y la bomba con su mira."""
    g = en_fase(0)
    vacia(g)
    toma = Toma(g, CAMPO)
    toma.vueltas(190, lambda k: ["espacio"] if k < 60 and k % 14 == 0 else ["z"] if k == 90 else [],
                 antes=lambda k: quieto(g))
    toma.guarda(sal, "armas")


def pausa(sal):
    g = en_fase(0)
    vacia(g)
    toma = Toma(g)
    toma.vueltas(20, antes=lambda k: quieto(g))
    g.pulsa("esc")
    toma.cuadros(10)
    g.pulsa()
    toma.cuadros(90)
    g.foto().save(os.path.join(sal, "pausa.png"))
    g.pulsa("esc")
    toma.cuadros(10)
    g.pulsa()
    toma.cuadros(40)
    toma.guarda(sal, "pausa")


def titulo(sal):
    """Encender, mover la flecha del menu y empezar una partida de dos jugadores."""
    g = Cartucho()
    g.cuadros(50)
    g.foto().save(os.path.join(sal, "titulo.png"))
    toma = Toma(g)
    toma.cuadros(50)
    for t in ("abajo", "arriba", "abajo", "espacio"):
        g.pulsa(t)
        toma.cuadros(8)
        g.pulsa()
        toma.cuadros(40)
    toma.cuadros(80)
    g.foto().save(os.path.join(sal, "ready.png"))
    toma.guarda(sal, "titulo")


def corre_a(g, *pcs):
    """Hasta una direccion del cartucho, con sus interrupciones."""
    while g.pc not in pcs:
        g.paso()
        if g.ciclos >= CICLOS_CUADRO and g.iff and g.mem[(g.pc - 1) & 0xFFFF] != 0xFB:
            g.ciclos -= CICLOS_CUADRO
            g.cuadro += 1
            g.interrumpe()


def mejores(sal):
    """Encender y no tocar nada: el menu espera 16.384 vueltas y salen los cinco mejores de fabrica."""
    g = Cartucho()
    corre_a(g, 0x526E)
    print("los cinco mejores, a los", g.cuadro, "cuadros")
    g.foto().save(os.path.join(sal, "mejores.png"))


def demo(sal):
    """Una partida, GAME OVER (la ultima vida, 0xC188, y el choque, puestos a mano a las 900 vueltas) y el menu sin tocar: la demo.
    A la izquierda la partida; a la derecha la demo, vuelta a vuelta."""
    g = P.empieza()
    m = g.mem
    n = 900
    pil, fotos, fichas = P.Piloto(g), [], []
    for k in range(n):
        pil.vuelta()
        fichas.append(bytes(m[0xC1DA:0xC1DC]) + bytes(m[0xC1E2:0xC1E8]) + bytes(m[0xC28F:0xC30F]))
        if k % 4 == 0:
            fotos.append(g.foto().crop(CAMPO))
    g.pulsa()
    m[0xC188] = 1
    m[0xC1D3], m[0xC1DC], m[0xC1D5] = 1, 1, 0xFF
    corre_a(g, 0x4911)
    corre_a(g, 0x4C31)
    igual = 0
    gif = vdp.Gif()
    for k in range(n):
        g.hasta_vuelta()
        f = bytes(m[0xC1DA:0xC1DC]) + bytes(m[0xC1E2:0xC1E8]) + bytes(m[0xC28F:0xC30F])
        igual += f == fichas[k]
        if k % 4 == 0:
            im = Image.new("P", (360, 192), 1)
            im.putpalette(fotos[0].getpalette())
            im.paste(fotos[k // 4], (0, 0))
            im.paste(g.foto().crop(CAMPO), (184, 0))
            gif.pon(im, 4)
    r = os.path.join(sal, "demo.gif")
    gif.guarda(r)
    print("la demo repite", igual, "vueltas de", n, "demo =", m[0xC18C], os.path.getsize(r) // 1024, "KB")


def nombre(sal):
    """La ultima vida perdida con 345.600 puntos (0xC1C6 y 0xC188 tocados): GAME OVER y el nombre, letra a letra."""
    g = en_fase(0)
    vacia(g)
    m = g.mem
    m[0xC1C6], m[0xC1C7], m[0xC188] = 3456 & 255, 3456 >> 8, 1
    m[0xC28F:0xC297] = bytes([6, 0, 130, 80, 0, 0, 1, 0])
    corre_a(g, 0x5043)
    toma = Toma(g)
    toma.cuadros(30)
    for letra in "MSX":
        c, ahora = ord(letra), 0x41
        while ahora != c:
            g.pulsa("der")
            toma.cuadros(3)
            g.pulsa()
            toma.cuadros(3)
            ahora += 1
        g.pulsa("espacio")
        toma.cuadros(4)
        g.pulsa()
        toma.cuadros(10)
    g.foto().save(os.path.join(sal, "nombre.png"))
    toma.guarda(sal, "nombre")


def juega(sal, nombre, g, vueltas, hasta=None, cada=4, caja=None):
    pil, toma = P.Piloto(g), Toma(g, caja, cada)
    for k in range(vueltas):
        pil.vuelta()
        toma.mira()
        if hasta and hasta(g):
            break
    m = g.mem
    print("  vueltas", k + 1, "puntos", (m[0xC1C6] | m[0xC1C7] << 8) * 100, "vidas", m[0xC188], "estalla", m[0xC1D3])
    return toma


def fases(sal):
    """El piloto jugando el principio de cada fase; nada tocado, salvo la fase."""
    for f in range(3):
        g = en_fase(f)
        t = juega(sal, "", g, 2600, hasta=lambda g: g.mem[0xC1D3])
        t.vueltas(60)
        t.guarda(sal, "jugada_%d" % (f + 1))


def quedan(m):
    return sum(m[a] not in (0, 0xFE, 0xFF) for a in range(0xC1F7, 0xC28F, 8))


def finales(sal, cuales=(0, 1, 2)):
    """La base de cada fase, hasta el mensaje entero. La nave lleva la velocidad (0xC1DE) al maximo y el laser (0xC1E0, 0xC1E1, 0xC1EA)
    puestos a mano. Juega el piloto con rebobinado: guarda el estado con cada objetivo destruido y, si muere o se pasa
    700 vueltas sin destruir otro, vuelve al ultimo (a los tres fallos, a uno mas atras) y va a por otro objetivo. Lo desechado no se graba."""
    for f in cuales:
        c = [s[1] for _, _, suc in F.fase(f)[0] for s in suc if s[0] == "guarda"][-1]
        g = en_fase(f, c)
        g.mem[0xC188] = 3
        pil, toma, mejor, intentos, desde, pila, fallos = P.Piloto(g), None, None, 0, 0, [], 0
        k = 0
        while True:
            m = g.mem
            if m[0xC1DE] != 0xFF and not m[0xC1D3]:
                m[0xC1DE], m[0xC1DD], m[0xC1E0], m[0xC1E1], m[0xC1EA], m[0xC1F0] = 0xFF, 7, 0x10, 1, 0xFF, 1
            if m[0xC185] and not toma:
                toma = Toma(g, None, 4)
            n = quedan(m)
            if not m[0xC1D3] and (mejor is None or (m[0xC185] and (not mejor[3] or n < mejor[0])) or
                                      (not m[0xC185] and k - desde >= 200)):
                mejor = (n, guarda(g), (list(toma.gif.imgs), list(toma.gif.durs), toma.sig, g.cuadro) if toma else None,
                         m[0xC185])
                pila.append(mejor)
                fallos, pil.otro = 0, 0
                desde = k
                print("  vuelta", k, "quedan", n, "base" if m[0xC185] else "", "rebobinados", intentos, flush=True)
            if m[0xC186] and m[0xC187] > 0xF0 and not m[0xC1D3]:
                break
            if m[0xC1D3] or (toma and k - desde > 700 and not m[0xC186]):
                intentos += 1
                fallos += 1
                if fallos % 3 == 0 and len(pila) > 1:
                    pila.pop()
                mejor = pila[-1]
                assert intentos < 400, "fase %d: no sale, quedan %d" % (f + 1, mejor[0])
                g = repon(mejor[1])
                pil = P.Piloto(g)
                pil.afan = (0.6, 1.5, 0.3, 2.5, 1.0, 0.15)[intentos % 6]
                pil.n, pil.otro = intentos, 7 * intentos
                toma, desde = None, k
                if mejor[2]:
                    imgs, durs, sig, g.cuadro = mejor[2]
                    toma = Toma(g, None, 4)
                    toma.gif.imgs, toma.gif.durs, toma.sig = list(imgs), list(durs), sig
                continue
            pil.vuelta()
            k += 1
            if toma:
                toma.mira()
        print("final", f + 1, "vueltas", k, "rebobinados", intentos, flush=True)
        g.pulsa()
        fin = 0x4E56 if f == 2 else 0x4E7D             # el de la tercera se borra en cuanto acaba (0x4E6B)
        while g.pc != fin:                             # el mensaje, letra a letra, y la espera de detras (0x4E74)
            corre_a(g, 0x4238, fin)
            toma.mira()
            if g.pc == 0x4238:
                g.paso()
        toma.sig = g.cuadro
        toma.mira()
        g.foto().save(os.path.join(sal, "mensaje_%d.png" % (f + 1)))
        toma.gif.durs[-1] += 1500
        toma.guarda(sal, "fin_%d" % (f + 1))


ESCENAS = dict(aire=aire, tierra=tierra, premios=premios, muerte=muerte, armas=armas, pausa=pausa, titulo=titulo,
               mejores=mejores, demo=demo, nombre=nombre, fases=fases, finales=finales,
               fin1=lambda s: finales(s, (0,)), fin2=lambda s: finales(s, (1,)), fin3=lambda s: finales(s, (2,)))

if __name__ == "__main__":
    for n in sys.argv[2:] or [e for e in ESCENAS if not e.startswith("fin") or e == "finales"]:
        ESCENAS[n](sys.argv[1])
