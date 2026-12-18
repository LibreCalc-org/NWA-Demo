# SPDX-License-Identifier: 0BSD
# Builds the demo against the LibreCalc SDK that every LibreCalc release ships.
# To build with NumWorks' eadk.h instead, pass EADK_INCLUDE=/path/to/the/folder/holding/eadk.
#   make                 build/demo.nwa, which runs on Epsilon (nwlink) and on LibreCalc
#   make install         install it over USB while the calculator shows Home
#   make dfu             build/demo.dfu, for the bootloader's DFU mode
# SDK=../LibreCalc/build/librecalc-sdk uses one from `make sdk` in a LibreCalc checkout instead.

LIBRECALC_REPO ?= LibreCalc-org/OS
LIBRECALC_VERSION ?= latest
SDK ?= sdk
EADK_INCLUDE ?= $(SDK)/include
LCNWA := python3 $(SDK)/tools/lcnwa.py --eadk $(SDK)/lib/eadk.a
CC := arm-none-eabi-gcc

ifeq ($(LIBRECALC_VERSION),latest)
SDK_URL := https://github.com/$(LIBRECALC_REPO)/releases/latest/download/librecalc-sdk.tar.gz
else
SDK_URL := https://github.com/$(LIBRECALC_REPO)/releases/download/$(LIBRECALC_VERSION)/librecalc-sdk.tar.gz
endif

# nwlink eadk-cflags-device / eadk-ldflags-device
CFLAGS := -mthumb -mfloat-abi=hard -mcpu=cortex-m7 -mfpu=fpv5-sp-d16 -DPLATFORM_DEVICE=1
CFLAGS += -I$(EADK_INCLUDE) -I$(SDK)/include
CFLAGS += -Os -Wall -Wno-unused-parameter -ffunction-sections -fdata-sections
LDFLAGS := -Wl,--relocatable -nostartfiles -nostdlib

.PHONY: all install dfu clean distclean
.DELETE_ON_ERROR:
all: build/demo.nwa

build/demo.nwa: build/main.o build/icon.o
	$(CC) $(CFLAGS) $(LDFLAGS) $^ -o $@

build/main.o: main.c $(SDK)/VERSION | build
	$(CC) $(CFLAGS) -c $< -o $@

build/icon.o: icon.png $(SDK)/VERSION | build
	$(LCNWA) icon $< -o $@

install: build/demo.nwa
	$(LCNWA) install $<

dfu: build/demo.nwa
	$(LCNWA) dfu $< -o build/demo.dfu --firmware $(SDK)/librecalc-firmware.bin

$(SDK)/VERSION:
	rm -rf $(SDK) && mkdir -p $(SDK)
	curl -fsSL --retry 3 -o $(SDK)/sdk.tar.gz $(SDK_URL)
	tar -xzf $(SDK)/sdk.tar.gz --strip-components=1 -C $(SDK)
	rm $(SDK)/sdk.tar.gz
	@echo "LibreCalc SDK $$(cat $@)"

build:
	mkdir -p $@

clean:
	rm -rf build

distclean: clean
	rm -rf sdk
