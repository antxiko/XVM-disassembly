# The sound

Seven tunes and eight effects, on the three PSG channels. Everything comes from running the cartridge's engine 60 times a second and synthesising what it writes to the PSG (`tools/sonidos.py`); it is not recorded from an MSX.

| Tune | |
|---|---|
| Before each life (0x7C66) | <audio controls src="audio/empezar.mp3"></audio> |
| While playing; it repeats (0x7BF4) | <audio controls src="audio/fase.mp3"></audio> |
| The base at the end; it repeats (0x7E55) | <audio controls src="audio/final_de_fase.mp3"></audio> |
| The ship explodes (0x7B87) | <audio controls src="audio/muerte.mp3"></audio> |
| The pause (0x7BA1) | <audio controls src="audio/pausa.mp3"></audio> |
| GAME OVER (0x7DFC) | <audio controls src="audio/game_over.mp3"></audio> |
| Entering the name; it repeats (0x7D26) | <audio controls src="audio/nombre.mp3"></audio> |

The ones that repeat play twice and fade out.

| Effect | |
|---|---|
| The shot (0x7B65) | <audio controls src="audio/fx_disparo.mp3"></audio> |
| The laser (0x7B3E) | <audio controls src="audio/fx_laser.mp3"></audio> |
| A bomb leaves (0x7B53) | <audio controls src="audio/fx_bomba.mp3"></audio> |
| The bomb explodes (0x7B5B) | <audio controls src="audio/fx_explosion.mp3"></audio> |
| An enemy shot down (0x7B7B) | <audio controls src="audio/fx_derribo.mp3"></audio> |
| Catching an item (0x7BB0) | <audio controls src="audio/fx_premio.mp3"></audio> |
| The clock while time is stopped (0x7EC8) | <audio controls src="audio/fx_tic.mp3"></audio> |
| Each letter of the messages (0x7BDA) | <audio controls src="audio/fx_tecla.mp3"></audio> |

## The engine

It has six voices: three for the music and three for the effect, on the same three channels. While an effect holds a channel the music keeps counting, but it is not heard there (`nota_musica`, 0x7654). Between two effects, the one with the lower number wins (`motor_efecto`, 0x70EC).

Each voice may carry an instrument: a short list with vibrato, tremolo, pitch slide, volume decay or a four-part envelope (`instrumento`, 0x746E). There are nine instruments and four envelopes. One of the four parts of the envelope [has a bug](SECRETS-AND-BUGS.html).

The demo is silent (`suena`, 0x48D0).
