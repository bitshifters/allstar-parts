# Wrapper so that `make` works from PowerShell / Windows Terminal.
# GNU make runs recipes with cmd.exe here (no sh on PATH).
# The real build is Makefile.mk, run by bin\snmake.exe via make.bat.
.PHONY: all release debug deploy clean help
all: release

release debug deploy clean:
	cmd /c .\make.bat $@

help:
	@echo make        - release build: build\donut.bin, build\space.bin and the !Donut / !Space test apps
	@echo make debug  - both parts assembled with _DEBUG=1, in !Donut / !Space
	@echo make deploy - copy !Donut and !Space to ..\arculator\hostfs\Builds (make.bat deploy HOSTFS=path to override)
	@echo make clean  - remove build, !Donut and !Space
