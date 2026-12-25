# Fantasy Zone - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Fantasy Zone** (Sega / Pony Canyon, 1986) for the MSX, a 128 KB cartridge in sixteen banks.

- **100 %** of the binary explained: 18,504 bytes of code and 112,568 of named data; not one byte unassigned.
- **50.8 %** of the instructions commented, 839 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The seven rounds, whole and with their bases: [THE ROUNDS](docs/THE-ROUNDS.md). The seven bosses, one by one: [THE BOSSES](docs/THE-BOSSES.md).
- The trick of pressing STOP twenty times and the bombs that never run out: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/FantasyZone-disassembly/>
(in Spanish: <https://antxiko.github.io/FantasyZone-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `fantasyzone.rom` (sha1 `048737f9...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
