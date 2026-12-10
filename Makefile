.PHONY: all build test bench install clean

PREFIX ?= $(HOME)/.local
HLC ?= hlc
UNAME_M := $(shell uname -m)
ifeq ($(UNAME_M),x86_64)
HLC_CPU ?= x86-64-v3
endif
HLC_OPT := -O3 $(if $(HLC_CPU),--cpu $(HLC_CPU),)

all: build

build:
	mkdir -p build
	$(HLC) build $(HLC_OPT) $(HLC_FLAGS) -o build/hlinfer

test:
	$(HLC) test $(if $(HLC_CPU),--cpu $(HLC_CPU),) $(HLC_FLAGS) tests/

bench: build
	./build/hlinfer bench

install: build
	mkdir -p $(PREFIX)/bin $(PREFIX)/share/man/man1
	cp build/hlinfer $(PREFIX)/bin/hlinfer
	chmod +x $(PREFIX)/bin/hlinfer
	cp man/man1/hlinfer.1 $(PREFIX)/share/man/man1/hlinfer.1

clean:
	rm -rf build
