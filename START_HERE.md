# allstar-parts: start here

Bitshifters' two parts (donut and space) for the Allstar Megademo for the Acorn Archimedes (ARM2, 2 MB), by Bitshifters, Desire and Slipstream; 1st place in the Oldschool Demo Compo at NOVA 2025. This repo is the clean release record: a single-commit snapshot cut down from archie-verse to only what the two parts use. The rest of the megademo (loader, menu, other groups' parts) isn't here.

| | |
|---|---|
| GitHub | https://github.com/bitshifters/allstar-parts (public) |
| Origin | Cut from 5dbb36c "Donut stability fixes." (2025-06-14, the donut release) on 2026-11-27. The previous repo history (all of archie-verse up to 2025-06-23, plus the later allstar-parts commits) is kept in kieranhj/archie-verse at tag `archive/allstar-parts-main`. |
| Local path | D:\bitshifters\allstar-parts |
| Branch | main (only branch) |
| Prod page | https://bitshifters.github.io/posts/prods/bs-allstar.html (download `bs-allstar,ddc`, the whole megademo) |

## What's in here

- `archie-verse.asm`: entry point; `_DEMO_PART` 0 = donut, 1 = space. `src\app.asm`, `src\fx\` (scene-3d, tipsy-scroller for donut; rotate, uv-table, lut-scroller for space), `src\data\`, `src\rasters-donut.asm`.
- `lib\`: the archie-verse library files the builds actually open (from vasm `-depend=list`, release and `_DEBUG`, both parts). Dead `.if` branches (embedded QTM, sync, ArchieKlang, the test part, unused lib modules, `.if 0`) were removed.
- `data\uvs` (UV LUT PNGs), `data\gfx`, `data\font`, `data\music` (the two MODs), `data\riscos` (RasterM38, QTM149rm48, MemAlloc), `data\lib` (sine/sqrt tables, debug font).
- `bin\`: vasm, vlink, lz4, snmake, dos2unix, and the Python 3 converters (ported 2026-11-22).

## Build and run

- `make` (or `make.bat`): `build\donut.bin` and `build\space.bin` (the parts as handed to the megademo, linked at `&10000`), plus the `!Donut` and `!Space` test apps that run one part standalone.
- `make debug` (`_DEBUG=1`), `make deploy` (to `..\arculator\hostfs\Builds`; override with `make.bat deploy HOSTFS=...`), `make clean`.
- Needs `python.exe` (Python 3) with pypng. Use cmd / Windows Terminal, not Git Bash.
- Verified 2026-11-27 from a fresh clone against `Parts.donutc` / `Parts.spacec` in `bs-allstar,ddc`, decrunched with exomizer 3.0.2 (`raw -d -C -b -P13`, `D:\tools\beeb\exomizer-3.0.2`): donut byte-identical (the release adds 2 zero pad bytes); space differs in 33 bytes because it was packed one commit earlier, before the exit-order fix in 5dbb36c (4aa4e81 builds it byte for byte). Re-crunching with exomizer 3.0.2 doesn't reproduce the packed files exactly, so a different exomizer build was used for the megademo.

## Local changes

- None.

## Status and next steps

- Done: release record, 2026-11-27.
- The old master's last commits ("Remove all unused assets and FX code", "More nits", 2025-06-23) broke the parts build (`3d-meshes.asm` deleted but still included); this snapshot starts from the last commit that builds instead.

## See also

- README.md; `D:\archie\mine\archie-verse` (framework, full history); `D:\bitshifters\chipo-django3`, `D:\bitshifters\push`.
