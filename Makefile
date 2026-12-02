MCU ?= attiny25
CONSOLE ?= SCPH_xxx2
PROGRAMMER ?= usbasp
AVRDUDE ?= avrdude

ifneq ($(filter attiny25 attiny45 attiny85,$(MCU)),)
  clock := 8000000UL
  bios_profiles := SCPH_1000 SCPH_3000 SCPH_3500_5000_5500 SCPH_7000_7500_9000 SCPH_100 SCPH_102
  ifneq ($(filter $(bios_profiles),$(CONSOLE)),)
    $(error $(CONSOLE) requires an ATmega for BIOS patching)
  endif
else
  clock := 16000000UL
endif

out := build/$(MCU)/$(CONSOLE)
elf := $(out)/psnee.elf
hex := $(out)/psnee.hex

.PHONY: build buile flash clean
.DELETE_ON_ERROR:

build: $(hex)
buile: build

# MCU.h uses AVR registers and interrupt macros before its own includes.
$(elf): PSNee/psnee.cpp PSNee/MCU.h PSNee/settings.h Makefile
	mkdir -p $(@D)
	avr-g++ -mmcu=$(MCU) -DF_CPU=$(clock) -D$(CONSOLE) -include avr/interrupt.h -std=gnu++11 -Os -o $@ $<

$(hex): $(elf)
	avr-objcopy -O ihex -j .text -j .data $< $@

flash: $(hex)
	$(AVRDUDE) -p $(MCU) -c $(PROGRAMMER) $(if $(PORT),-P $(PORT)) $(if $(BAUD),-b $(BAUD)) -U flash:w:$<:i

clean:
	$(RM) -r build
