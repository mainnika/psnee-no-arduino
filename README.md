# Build and flash PSNee on Fedora

This directory contains a standalone copy of the PSNee firmware. It builds with Fedora’s AVR GCC toolchain and avr-libc. The default target is an **ATtiny25 running at 8 MHz**, with the status LED enabled and the generic PAL profile (`SCPH_xxx2`).

For a PAL SCPH-102, the default sends only the European disc authentication string (SCEE) to the CD controller and leaves the console BIOS and video mode alone. The optional `CONSOLE=SCPH_102` profile also enables a BIOS patch for imports, which this firmware implements on ATmega targets.

## Install the tools

```sh
sudo dnf install make avr-gcc avr-gcc-c++ avr-binutils avr-libc avrdude
```

## Build

From the repository root, run

```sh
cd psnee-src
make buile
```

The default firmware image is `build/attiny25/SCPH_xxx2/psnee.hex`. Both `make` and `make build` also build it. To select hardware, pass the AVR part name and the console profile on the command line. For example, to build for an 8 MHz ATtiny85 and a generic PAL console, run

```sh
make buile MCU=attiny85 CONSOLE=SCPH_xxx2
```

The build uses 8 MHz for ATtiny25/45/85 and 16 MHz for ATmega168/328-series and ATmega32U4 targets. The board’s oscillator and clock configuration must match. See the profile list at the top of [psnee.cpp](psnee.cpp) for the available console models. Profiles requiring a BIOS patch need an ATmega. The optional serial debug monitor requires Arduino libraries and is disabled in this standalone build.

## Flash with AVRDUDE

Connect a USBasp to the target’s ISP pins (MOSI, MISO, SCK, RESET, GND and target voltage). Check the target part number before programming. ISP flashing replaces the existing firmware, including an installed Arduino bootloader. Configure the target clock and reset-vector fuses for the board and application beforehand, especially when repurposing a bootloader-equipped board. The flash target programs and verifies flash memory only.

For the default ATtiny25 and USBasp, run

```sh
make flash
```

Repeat any `MCU` and `CONSOLE` settings from your build. The flash target builds the selected image if needed. For the ATtiny85 example above, run

```sh
make flash MCU=attiny85 CONSOLE=SCPH_xxx2
```

For an Arduino running the ArduinoISP sketch, set the programmer protocol, serial device and baud rate to match the programmer. For example, with the default firmware target, run

```sh
make flash PROGRAMMER=stk500v1 PORT=/dev/ttyACM0 BAUD=19200
```

Use `make -n flash` with the same options to preview the commands. Use `make clean` to remove generated images for all profiles.
