# The game

![the title and the start](imagenes/portada_y_empieza.gif)

You fly **Opa-Opa**, a ship with wings and, when it lands, legs. There are seven worlds that **wrap around**: keep going right and you are back at the start. Each has **six bases**. When the last one breaks, a curtain closes and the boss appears.

![the curtain](imagenes/cortina.gif)

Enemies, bases and bosses drop **coins**, which buy engines, weapons and bombs in [the shop](THE-SHOP.html). After the seven bosses comes a different kind of [round 8](THE-ENDING.html).

## The controls

| | Keyboard | Joystick |
|---|---|---|
| Fly | arrows | stick |
| Shot | space bar | button 1 |
| Bomb | GRAPH | button 2 |
| Pause | STOP | |

While you touch the keyboard, the joystick does not count. Two players take turns with the same controls.

The ship always stays near the centre and it is the scenery that moves: slowly if you are in the middle, at the engine's pace if you push to one side. On the ground, it walks.

![walking on the ground](imagenes/nave_en_el_suelo.gif)

## What scores

| | |
|---|---|
| An enemy | 100 |
| A base | 1,000 |
| A boss | 10,000 |
| Finishing the game | 1,000,000 |

The top lines show the points, the money, the weapon and what is left of it, the bomb, the round and the ships. This version has **no radar** to tell you where the bases are, so we have marked them in [the rounds](THE-ROUNDS.html).

## How you lose

You have **three ships**. You lose one by hitting an enemy, a bullet, a base or a boss. Hitting a base destroys the base too (`choque_nave_base`, 0x7532).

![the ship blows up](imagenes/nave_estalla_y_game_over.gif)

The engine, the weapon and the bombs go with the ship. The bases you had broken stay broken, but prices that had gone up **do not come down**. There are no free ships for points: you buy them.

## The difficulty

Nobody shoots in rounds 1 and 2. From round 3 on, each enemy fires **one bullet** as it appears, aimed at you in one of sixteen directions (`direccion_a_la_nave`, 0x439B).

After the ending you are back in round 1 with your money and your parts. The game does not count laps: **the second is exactly as hard**.

## The complete game

It is played from the title to the ending and on to round 1 again, with keys alone and without losing a ship: **15 minutes 43 seconds**. A program of ours found it by trying plans on a copy of the machine. It makes use of [the endless bombs](SECRETS-AND-BUGS.html). The GIFs of the rounds, the shop and the ending come from it.

For the others we **changed the memory** to go straight to what they show: the formations, the bosses on their own page, the weapons, the bombs, the engines and the ship walking or blowing up.
