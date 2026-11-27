##########################################################################
# ALLSTAR MEGADEMO PARTS MAKEFILE
# Run with bin\snmake.exe via make.bat (Windows, cmd.exe).
##########################################################################

RM_RF:=-cmd /c rd /s /q
MKDIR_P:=-cmd /c mkdir
COPY:=copy
VASM?=bin\vasmarm_std_win32.exe
VLINK?=bin\vlink.exe
LZ4?=bin\lz4.exe
PYTHON3?=python.exe
DOS2UNIX?=bin\dos2unix.exe

PNG2ARC=./bin/png2arc.py
PNG2ARC_FONT=./bin/png2arc_font.py
PNG2ARC_SPRITE=./bin/png2arc_sprite.py
PNG2ARC_DEPS:=./bin/png2arc.py ./bin/arc.py ./bin/png.py ./bin/png2arc_font.py ./bin/png2arc_sprite.py
UV_SHADER=./bin/uv-shader-conv.py

HOSTFS?=..\arculator\hostfs\Builds

# Release flags for a part (as delivered to the megademo).
PART_FLAGS=-D_DEBUG=0 -D_SMALL_EXE=1

##########################################################################
# RELEASE BUILD (default)
# build\donut.bin and build\space.bin are the parts as handed over to the
# megademo, which packed them with exomizer and loads them at &10000.
# !Donut and !Space run each part standalone for testing.
##########################################################################

.PHONY:release
release: !Donut !Space

.PHONY:!Donut
!Donut: build ./build/donut.bin ./build/!run.txt ./build/icon-donut.bin
	$(RM_RF) "$@"
	$(MKDIR_P) "$@"
	$(COPY) .\build\!run.txt "$@\!Run,feb"
	$(COPY) .\build\icon-donut.bin "$@\!Sprites,ff9"
	$(COPY) ".\data\riscos\RasterM38,ffa" "$@"
	$(COPY) ".\data\riscos\QTM149rm48,ffa" "$@"
	$(COPY) ".\data\riscos\MemAlloc,ffa" "$@"
	$(COPY) .\build\donut.bin "$@\!RunImage,ffd"

.PHONY:!Space
!Space: build ./build/space.bin ./build/!run.txt ./build/icon-space.bin
	$(RM_RF) "$@"
	$(MKDIR_P) "$@"
	$(COPY) .\build\!run.txt "$@\!Run,feb"
	$(COPY) .\build\icon-space.bin "$@\!Sprites,ff9"
	$(COPY) ".\data\riscos\RasterM38,ffa" "$@"
	$(COPY) ".\data\riscos\QTM149rm48,ffa" "$@"
	$(COPY) ".\data\riscos\MemAlloc,ffa" "$@"
	$(COPY) .\build\space.bin "$@\!RunImage,ffd"

# Debug builds of both parts (_DEBUG=1), in the same !Donut and !Space folders.
.PHONY:debug
debug: PART_FLAGS=-D_DEBUG=1 -D_SMALL_EXE=0
debug: release

# Copy the test apps to an Arculator hostfs (override HOSTFS=... as needed).
.PHONY:deploy
deploy:
	$(RM_RF) "$(HOSTFS)\!Donut"
	$(MKDIR_P) "$(HOSTFS)\!Donut"
	$(COPY) "!Donut\*.*" "$(HOSTFS)\!Donut\*.*"
	$(RM_RF) "$(HOSTFS)\!Space"
	$(MKDIR_P) "$(HOSTFS)\!Space"
	$(COPY) "!Space\*.*" "$(HOSTFS)\!Space\*.*"

build:
	$(MKDIR_P) "./build"

.PHONY:clean
clean:
	$(RM_RF) "build"
	$(RM_RF) "!Donut"
	$(RM_RF) "!Space"

##########################################################################
# CODE
##########################################################################

./build/donut.bin: build ./build/donut.o link_script.txt
	$(VLINK) -T link_script.txt -b rawbin1 -o $@ build/donut.o -Mbuild/link_donut.txt

./build/space.bin: build ./build/space.o link_script.txt
	$(VLINK) -T link_script.txt -b rawbin1 -o $@ build/space.o -Mbuild/link_space.txt

.PHONY:./build/donut.o ./build/space.o	# always build as source dependencies aren't tracked.
./build/donut.o: build archie-verse.asm ./build/assets.txt
	$(VASM) -L build/donut.txt -m250 -Fvobj -opt-adr -D_DEMO_PART=0 $(PART_FLAGS) -o build/donut.o archie-verse.asm

./build/space.o: build archie-verse.asm ./build/assets.txt
	$(VASM) -L build/space.txt -m250 -Fvobj -opt-adr -D_DEMO_PART=1 $(PART_FLAGS) -o build/space.o archie-verse.asm

##########################################################################
# ASSETS
##########################################################################

UVS:=$(foreach n,2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17,./build/paul$(n)_uv.lz4)
INDEXES:=ShipIndex CloudIndex DiskIndex RocketIndex SpaceIndex SpaceIndex_512 \
	ApolloIndex ApolloIndex_384 WarpIndex GreetsIndex

./build/assets.txt: build $(UVS) $(foreach i,$(INDEXES),./build/$(i).lz4) \
	./build/nasa-font.lz4 ./build/three-logo.bin ./build/donut-font.bin
	echo done > $@

# Space: UV lookup tables.
./build/paul2_uv.bin: ./data/uvs/LUT02.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

./build/paul3_uv.bin: ./data/uvs/LUT03.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

./build/paul4_uv.bin: ./data/uvs/LUT04.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

./build/paul5_uv.bin: ./data/uvs/LUT05.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

./build/paul6_uv.bin: ./data/uvs/LUT06.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

./build/paul7_uv.bin: ./data/uvs/LUT07.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

./build/paul8_uv.bin: ./data/uvs/LUT08.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

./build/paul9_uv.bin: ./data/uvs/LUT09.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

./build/paul10_uv.bin: ./data/uvs/LUT10.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

./build/paul11_uv.bin: ./data/uvs/LUT11.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

./build/paul12_uv.bin: ./data/uvs/LUT12.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

./build/paul13_uv.bin: ./data/uvs/LUT13.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

./build/paul14_uv.bin: ./data/uvs/LUT14.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

./build/paul15_uv.bin: ./data/uvs/LUT15.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

./build/paul16_uv.bin: ./data/uvs/LUT16.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

./build/paul17_uv.bin: ./data/uvs/LUT17.png $(UV_SHADER)
	$(PYTHON3) $(UV_SHADER) -o $@ --tex-size 128 $<

# Space: index images (index in red).
./build/GreetsIndex.bin: ./data/gfx/GreetsIndex_Blank.png $(PNG2ARC_DEPS)
	$(PYTHON3) $(PNG2ARC) --loud -o $@ --double-pixels --is-index $< 9

./build/%Index.bin: ./data/gfx/%Index.png $(PNG2ARC_DEPS)
	$(PYTHON3) $(PNG2ARC) --loud -o $@ --double-pixels --is-index $< 9

./build/%Index_512.bin: ./data/gfx/%Index_512.png $(PNG2ARC_DEPS)
	$(PYTHON3) $(PNG2ARC) --loud -o $@ --double-pixels --is-index $< 9

./build/%Index_384.bin: ./data/gfx/%Index_384.png $(PNG2ARC_DEPS)
	$(PYTHON3) $(PNG2ARC) --loud -o $@ --double-pixels --is-index $< 9

./build/nasa-font.bin: ./data/font/font_sprite_sheet_2.png $(PNG2ARC_DEPS)
	$(PYTHON3) $(PNG2ARC_FONT) -o $@ --glyph-dim 24 24 --store-as-byte-cols --double-pixels --flip-y --proportional build/nasa-prop.asm $< 9

# Donut.
./build/three-logo.bin: ./data/gfx/3-logos-v0.21.png $(PNG2ARC_DEPS)
	$(PYTHON3) $(PNG2ARC) -o $@ -p $@.pal $< 9

./build/donut-font.bin: ./data/font/donut-font-v2-final.png $(PNG2ARC_DEPS)
	$(PYTHON3) $(PNG2ARC_FONT) -o $@ --loud --glyph-dim 8 8 $< 9

%.lz4 : %.bin
	$(LZ4) --best -f $< $@

##########################################################################
# RISC OS APP FILES
##########################################################################

./build/icon-donut.bin: ./data/gfx/aklang_icon16.png $(PNG2ARC_DEPS)
	$(PYTHON3) $(PNG2ARC_SPRITE) --name !donut -o $@ $< 9

./build/icon-space.bin: ./data/gfx/aklang_icon16.png $(PNG2ARC_DEPS)
	$(PYTHON3) $(PNG2ARC_SPRITE) --name !space -o $@ $< 9

./build/!run.txt: ./data/text/!run.txt
	$(DOS2UNIX) -n $< $@
