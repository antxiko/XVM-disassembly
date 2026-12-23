#!/usr/bin/env python3
"""EL CONTENIDO de la web de este cartucho: lo unico que es de este juego.

jekyll.py y make_web.py son la maquinaria y no llevan dentro el nombre de
ningun juego: lo leen de aqui.

Las cifras estan medidas con las herramientas de tools/: CODIGO y DATOS los imprime tools/presupuesto.py
(make sanity), sobre los 32 KB del cartucho; INSTRUCCIONES, COMENTARIOS y RUTINAS los da tools/densidad.py
(make densidad: "de N" rutinas, "N instrucciones, M comentarios").
"""

NOMBRE = "XVM"
EDITOR = "Namcot"
ANIO = 1989
REPOSITORIO = "https://github.com/antxiko/XVM-disassembly"
SHA1 = "802b4949ae57b7c9cc8f0a4df10b1dd592312c82"          # xvm.rom

CODIGO = 10537
DATOS = 22231
RUTINAS = 757
INSTRUCCIONES = 5317
COMENTARIOS = 2418


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {
    "es": "<em>XVM</em> es un juego de Namcot de 1989 para MSX, incluido en su <em>Disk NG 1</em>. Todos los derechos "
          "sobre el juego siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y "
          "documentaci&oacute;n, y la imagen de la ROM no se distribuye.",
    "en": "<em>XVM</em> is a 1989 Namcot game for the MSX, included in its <em>Disk NG 1</em>. All rights in the game "
          "remain with their holders. This is preservation, study and documentation work, and the ROM image is not "
          "distributed.",
}

PORTADA = {
    "es": dict(
        titulo="XVM - desensamblado comentado",
        claim="Una nave, disparos para el cielo y bombas para el suelo. El programa entero, 32 KB, desmontado y "
              "comentado: las tres fases completas, los 33 tipos de cosas que vuelan con su forma de moverse, y los "
              "premios, que no salen al azar. Y sus secretos: <b>la demo es tu &uacute;ltima partida</b>, hay un enemigo "
              "que nunca llega a disparar y la segunda ronda es igual que la primera.",
        ficha=["Namcot - <b>(c) 1989</b>", "del <b>Disk NG 1</b>", "<b>32 KB</b>", "<b>MSX</b>", "Volcado <b>802b4949...</b>"],
        aviso="<b>Aqu&iacute; no hay capturas.</b> Cada imagen sale de <b>leer la ROM</b> o de <b>ejecutarla</b> en un "
              "Z80 escrito en Python; las tres fases, comparadas casilla a casilla con lo que pinta el programa.",
    ),
    "en": dict(
        titulo="XVM - commented disassembly",
        claim="One ship, shots for the sky and bombs for the ground. The whole program, 32 KB, taken apart and "
              "commented: the three stages in full, the 33 kinds of flying things and how each one moves, and the items, "
              "which are not random. And its secrets: <b>the demo is your last game</b>, one enemy never manages "
              "to shoot and the second round is the same as the first.",
        ficha=["Namcot - <b>(c) 1989</b>", "from <b>Disk NG 1</b>", "<b>32 KB</b>", "<b>MSX</b>", "Dump <b>802b4949...</b>"],
        aviso="<b>There are no screenshots here.</b> Every picture comes from <b>reading the ROM</b> or <b>running it</b> "
              "on a Z80 written in Python; the three stages, compared tile by tile with what the program draws.",
    ),
}

PAGINAS = [
    [("THE-GAME.html", "LA-PARTIDA.html", "The game", "La partida",
      "the controls, the weapons, the four items and when each one comes out, dying and the points",
      "los mandos, las armas, los cuatro premios y cu&aacute;ndo sale cada uno, morir y los puntos"),
     ("THE-STAGES.html", "LAS-FASES.html", "The stages", "Las fases",
      "the three in full, with every enemy where it comes in, and their endings",
      "las tres enteras, con cada enemigo por donde entra, y sus finales"),
     ("THE-ENEMIES.html", "LOS-ENEMIGOS.html", "The enemies", "Los enemigos",
      "all of them, one by one and moving, with the ones that never appear",
      "todos, uno a uno y en movimiento, con los que no salen nunca"),
     ("THE-GRAPHICS.html", "LOS-DIBUJOS.html", "The graphics", "Los dibujos",
      "the ship, the weapons, the terrain, the letters and the title",
      "la nave, las armas, el terreno, las letras y el t&iacute;tulo"),
     ("THE-TEXTS.html", "LOS-TEXTOS.html", "The texts", "Los textos",
      "everything it writes, mistakes included", "todo lo que escribe, con sus faltas, traducido"),
     ("THE-SOUND.html", "EL-SONIDO.html", "The sound", "El sonido",
      "the seven tunes and the eight effects, in MP3", "las siete m&uacute;sicas y los ocho efectos, en MP3")],
    [("SECRETS-AND-BUGS.html", "SECRETOS-Y-FALLOS.html", "Secrets and bugs", "Secretos y fallos",
      "the demo that repeats your game, the enemy that never shoots and the round that changes nothing",
      "la demo que repite tu partida, el enemigo que nunca dispara y la ronda que no cambia nada")],
    [("UNDER-THE-HOOD.html", "POR-DENTRO.html", "Under the hood", "Por dentro",
      "the disk it comes from, rebuilding the ROM, the loop that waits for nobody, the memory and the tools",
      "el disquete del que sale, rehacer la ROM, el bucle que no espera a nadie, la memoria y las herramientas")],
]

# Repositorio nuevo: no hay paginas viejas que redirigir.
VIEJAS = {}

LOGOTIPO = "titulo.png"
