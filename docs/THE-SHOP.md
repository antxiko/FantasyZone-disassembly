# The shop

![the shop](imagenes/tienda.gif)

When your money reaches a certain amount, a balloon saying **SHOP** flies out. Touch it and you are in. You buy with the shot, on top of the part; the ship changes colour if you can afford it.

**Buying does not fit the part.** Leaving by EXIT takes you to a menu, PARTS SELECT, with what you own: there **the shot moves down a line and the bomb chooses**.

![the whole shop](imagenes/tienda_entera.png)

| Part | Price | Goes up | Limit | What it does |
|---|---|---|---|---|
| BIG WINGS | $100 | | 1 | engine: 7 pixels per step |
| JET ENGINE | $500 | | 1 | engine: 11 pixels |
| TURBO ENGINE | $5,000 | | 1 | engine: 13 pixels |
| ROCKET ENGINE | $30,000 | | 1 | engine: 15 pixels |
| LASER BEAM | $500 | $200 | 1 | damage 8, timed |
| WIDE BEAM | $1,000 | $600 | 1 | wide shot, damage 4, timed |
| 7 WAY SHOT | $2,500 | $2,000 | 1 | seven shots in a fan, damage 4 each, timed |
| TWIN BOMBS | $100 | $100 | 1 | two bombs in the air; they do not run out |
| FIRE BOMB | $1,000 | $500 | 10 | breaks the base it touches in one go |
| SMART BOMB | $1,000 | $300 | 10 | every enemy on screen falls, and their bullets |
| HEAVY BOMB | $1,000 | $500 | 10 | a 16 ton weight: breaks bases and bosses in one go, or one part if the boss has them |
| EXTRA SHIP | $2,500 | to $10,000, 25,000, 50,000 and 100,000 | 255 | one more ship |

Free from the start: small wings (5 pixels per step), twin shot (damage 2) and single bomb (damage 8).

![everything sold out](imagenes/tienda_agotada.png)

![the parts menu](imagenes/menu_de_piezas.png)

## When it comes

On reaching $2,000, 4,000, 6,000, 8,000, 10,000, 14,000, 20,000, 28,000, 32,000, 40,000, 50,000, 100,000, 114,000, 128,000 and 140,000 (`DATA_escalones`, 0x67A4). It does not come while you carry a timed weapon, nor within 450 turns of the last one.

## The timed weapons

The laser, the wide beam and the seven shots last **15 units of 28 turns** (`tiempo_arma`, 0x65D6): about 21 seconds flying around the round and about 15 with the boss, because the game runs faster there. When it is spent, the weapon goes back on sale, dearer, and a **SEL** balloon comes out that leads to the menu.

## The weapons

![twin shot](imagenes/arma_1_doble.gif)

![wide beam](imagenes/arma_2_ancha.gif)

![laser beam](imagenes/arma_3_laser.gif)

![7 way shot](imagenes/arma_4_siete_tiros.gif)

With the seven shots you cannot fire again until all of them are gone.

## The bombs

![single bomb](imagenes/bomba_1_sencilla.gif)

![twin bombs](imagenes/bomba_2_dobles.gif)

![fire bomb](imagenes/bomba_3_fuego.gif)

![smart bomb](imagenes/bomba_4_inteligente.gif)

![heavy bomb](imagenes/bomba_5_pesada.gif)

## The engines

![small wings](imagenes/motor_0_alas_pequenias.gif)

![big wings](imagenes/motor_1_alas_grandes.gif)

![jet engine](imagenes/motor_2_reaccion.gif)

![turbo engine](imagenes/motor_3_turbo.gif)

![rocket engine](imagenes/motor_4_cohete.gif)

*The GIFs of weapons, bombs and engines were made by changing the memory.*
