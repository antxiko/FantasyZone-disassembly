# Secrets and bugs

## Twenty STOPs to the ending

On the title, press **STOP twenty times** and start. You go **straight to the ending**, with its million points (`int_truco`, 0x4164). We checked it by running it.

## Bombs that never run out

![the counter wraps round](imagenes/fallo_bombas_sin_fin.gif)

When you use a bomb, the program takes one away **without looking whether there were any left** (`bomba_gasta`, 0x93CF). During the round it does not matter, because at zero it takes the bomb from you. But once the boss is destroyed, nobody checks.

Use the last one while the coins are falling and drop **one more**: the counter goes from 0 to **255**. The top line shows an odd figure, and you have bombs for the whole game. It works with the fire, smart and heavy ones. *The GIF was made by changing the memory.*

## Round 3 runs out of base enemies

Bases have two enemies out at most. When one leaves the screen it has to be taken off the count, and for that the program checks what kind of enemy it is. In round 3 it looks for kind **0xAA**, which does not exist; the right one is **0x11** (at 0x702F).

So it is never taken off. Once two have got away, **the bases of round 3 let out no more**.

## Small things

- The list of amounts that bring the shop out has $10,000 twice. The numbers are written in one format and read in another: read in their own they would be 10, 15, 20, 30, 40, 50, 60 and 80. That they were meant to be $10,000, 15,000, 20,000... is our guess.
- The shop window says **HEABY BOMB**; the menu, HEAVY BOMB.
- On entering the shop, for an instant, all twelve parts have the same picture.
- The smart bomb brings down round 8's snake **in one go**, wherever it is.

## What was left unused

- A sound nobody asks for: <audio controls src="audio/fx_sin_uso_0x15.mp3"></audio>
- A snake that **draws back** the way it came. It is all written, but nobody turns it on.
- The parts of bosses 2 and 3 have code to count hits in another way; nobody activates it.
- The music of the fallen boss and that of the game over have a loop written, and never repeat.

## Leftovers in the gaps

Among the data there are pieces of the programmers' disk that the game never reads:

- bits of the **original program**, with its comments: `;If Wait Count Not End Jmp`, `;Wait Flag OFF`;
- names of their files: `SBANK1.MAC`, `BANK3`, and a heading, `<<< Sound Data >>>`;
- messages from their assembler, such as `?Can't enter file`;
- pieces of another version of the program, and a second copy of the credits.
