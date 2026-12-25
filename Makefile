# Fantasy Zone (Sega; Pony Canyon, 1986) para MSX - desensamblado
#
# MegaROM ASCII de 8 KB, 128 KB, 16 bancos. b00 son los bancos 0 a 3 seguidos (0x4000-0xBFFF); b04 a b0F, uno cada uno
# en la ventana 0xA000 (tools/cartucho.py).
#
# El orden: trazar el flujo -> generar los listados -> comprobar que vuelven a dar la ROM byte a byte -> lo que el
# reensamblado no ve. La ROM no se distribuye: hace falta en la raiz como fantasyzone.rom.

ROM      = fantasyzone.rom
SHA      = 6c489e7bc5e68ba7e8585ab1a52e88778a740f91d9b701dbf17b7c60b1b0e903
SRC      = src
WORK     = work
TITULO   = Fantasy Zone (Sega; Pony Canyon, 1986) - MSX - MegaROM de 128 KB
MODULOS  = 00 04 05 06 07 08 09 0A 0B 0C 0D 0E 0F

all: listado verify sanity test

$(ROM):
	@echo "=================================================================="
	@echo " Falta $(ROM), y este repositorio NO lo distribuye."
	@echo " Es Fantasy Zone (Sega; Pony Canyon, 1986) para MSX, 131072 bytes."
	@echo " Ponlo aqui con ese nombre. Para comprobar que es el mismo:"
	@echo "     sha256sum $(ROM)"
	@echo "     $(SHA)"
	@echo "=================================================================="
	@false

comprueba: $(ROM)
	@echo "$(SHA)  $(ROM)" | sha256sum -c -

$(WORK)/b00.bin: $(ROM)
	@mkdir -p $(WORK)
	python3 tools/cartucho.py parte

trace: $(WORK)/b00.bin
	python3 tools/bancos.py

listado: trace
	@for b in $(MODULOS); do \
	  python3 tools/mkasm.py $(WORK)/b$$b.bin `python3 tools/cartucho.py org $$b` \
	        $(WORK)/b$$b.trace.json $(SRC)/b$$b.notes $(WORK)/msx.sym $(SRC)/fantasyzone_b$$b.asm \
	        "$(TITULO) - b$$b" || exit 1; \
	done

# Cada modulo reensambla a sus bytes, y todos juntos dan el fichero entero.
verify: $(WORK)/b00.bin
	@for b in $(MODULOS); do \
	  sh tools/verify_build.sh $(SRC)/fantasyzone_b$$b.asm $(WORK)/b$$b.bin \
	     `python3 tools/cartucho.py org $$b` $(WORK)/b$$b.out.bin || exit 1; \
	done
	@cat $(foreach b,$(MODULOS),$(WORK)/b$(b).out.bin) > $(WORK)/reensamblada.rom
	@echo "$(SHA)  $(WORK)/reensamblada.rom" | sha256sum -c -

# Lo que el reensamblado no caza: trazado viejo, bytes sin explicar y rutinas llamadas sin nombre.
sanity: $(WORK)/b00.bin
	@python3 tools/bancos.py
	@python3 tools/presupuesto.py

.PHONY: all comprueba trace listado verify sanity

JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	python3 tools/check_enlaces.py $(WORK)/_site

.PHONY: web
