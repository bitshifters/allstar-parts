# Allstar Megademo parts (Acorn Archimedes)

Source code for the two parts Bitshifters contributed to the **Allstar Megademo**: the donut part and the space part. The megademo is by Bitshifters, Desire and Slipstream for the Acorn Archimedes, and won 1st place in the Oldschool Demo Compo at NOVA 2025.

- Prod page: https://bitshifters.github.io/posts/prods/bs-allstar.html
- Pouet: https://www.pouet.net/prod.php?which=104304
- Video: https://www.youtube.com/watch?v=o_cYrCembqg

This repository is a snapshot of the source for the released parts. It is cut down from the [archie-verse](https://github.com/kieranhj/archie-verse) demo framework to only the code, data and tools these two parts use. The full development history is in archie-verse under the tag `archive/allstar-parts-main`.

The rest of the megademo (the loader, menu and the other groups' parts) isn't in this repository.

## Credits

Megademo authors, as listed on the prod page: Kieran^Bitshifters, Progen^Desire, Enfys^Slipstream, Rhino^Torment, P_Malin^Bitshifters, Hammerfist^Desire, Maze^Desire, ne7^Triad.

The donut part plays `ne7-hammer_on.mod`; the space part plays `space_trip_fatman_10.mod`.

Powered by the [QTM](http://www.pi-star.co.uk/qtm/) MOD player and [RasterMan](http://www.pi-star.co.uk/rasterman/) by Phoenix^Quantum.

## Running

The megademo needs an 8 MHz ARM2 Archimedes with RISC OS 3.1 and at least 2 MB of RAM. Under emulation use [Arculator](http://b-em.bbcmicro.com/arculator/) v2.1 or later: emulate an A3020 and set the sound output filter to "more reduced".

The `!Donut` and `!Space` apps this repository builds run one part on its own, for testing.

## Building

Builds on Windows, from cmd or Windows Terminal (not Git Bash).

You need Python 3 on the PATH as `python.exe`, with the `pypng` package (the converters import it as `png`; a copy, `bin\png.py`, is included). The assembler (vasm), linker (vlink), LZ4, make (`snmake.exe`) and dos2unix are in `bin\`.

| Command | Builds |
|---|---|
| `make` or `make.bat` | Release build: `build\donut.bin` and `build\space.bin`, plus the `!Donut` and `!Space` test apps that run them. |
| `make.bat debug` | Both parts assembled with `_DEBUG=1`, in the same `!Donut` and `!Space` apps. |
| `make.bat deploy` | Copies `!Donut` and `!Space` to `..\arculator\hostfs\Builds`. Use `make.bat deploy HOSTFS=path` to copy somewhere else. |
| `make.bat clean` | Removes `build`, `!Donut` and `!Space`. |

`build\donut.bin` and `build\space.bin` are the parts as handed over to the megademo. Both load and run at `&10000`. The megademo packed them with exomizer (`raw -C -b -P13`) into `Parts.donutc` and `Parts.spacec`; that packing step isn't part of this repository.

## Verification against the release

The released `Parts.donutc` and `Parts.spacec` from `bs-allstar,ddc` decrunch, with `exomizer raw -d -C -b -P13`, to:

| Part | Released, decrunched | This repository |
|---|---|---|
| donut | 54,572 bytes | `build\donut.bin` is byte-identical, apart from 2 zero bytes the released file has at the end (padding to a word boundary). |
| space | 814,524 bytes | `build\space.bin` differs in 33 bytes: the space part was packed one commit earlier, before a fix to the exit code (stop the music after waiting for RasterMan) that the donut release includes. archie-verse commit `4aa4e81` builds it byte for byte. |

SHA-256 of the released files:

```
d74ef2ba0e16a28a2aa495f139560bfa0b04214ada2e2e5f1ae62294b7c73f5e  Parts.donutc
3b2b2f2e71a17c44fce8563561c397dcff7009e4c542bdd90b0e51ab4f7ac117  Parts.spacec
aa1f15bcc6422c8e0c695a22789ff6bdcdaa1e55328b9e4a960a06c697e98155  donutc, decrunched
5b2874fe976c648f6b23975093bfdeab6da2a16a620717841312c6fd37fec15a  spacec, decrunched
```

## Layout

| Path | Contents |
|---|---|
| `archie-verse.asm` | Entry point. `_DEMO_PART` picks the part: 0 = donut, 1 = space. |
| `src/app.asm`, `src/fx/` | The parts: 3D scene and scroller (donut), UV-table and rotate effects and the LUT scroller (space). |
| `src/data/sequence-data.asm` | The sequences that drive each part. |
| `src/data/three-dee/3d-meshes.asm` | Meshes for the donut part. |
| `src/rasters-donut.asm` | RasterMan raster table for the donut part. |
| `lib/` | The parts of the archie-verse framework library that these parts use. |
| `data/uvs/` | UV lookup tables (PNG) for the space part, converted by `bin/uv-shader-conv.py`. |
| `data/gfx/`, `data/font/` | Index images, logos and fonts (PNG), converted by the `bin/png2arc*.py` scripts. |
| `data/music/` | The two MODs. |
| `data/riscos/` | RasterMan v0.38, QTMTracker 1.49 (RasterMan build) and MemAlloc modules, as used by the megademo. |

## License

The code is MIT licensed (see `LICENSE`). The music, graphics and the RasterMan, QTM and MemAlloc modules belong to their authors.
