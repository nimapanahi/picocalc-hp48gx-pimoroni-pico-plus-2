#include <assert.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "rom_identity.h"

#define ROM_NIBBLES 0x100000u
#define VERSION_ADDRESS 0x7ffbfu

static void set_version(uint8_t *rom, const char version[7]) {
  for (size_t i = 0; i < 6u; ++i) {
    rom[VERSION_ADDRESS + i * 2u] = (uint8_t)version[i] & 0x0fu;
    rom[VERSION_ADDRESS + i * 2u + 1u] = (uint8_t)version[i] >> 4;
  }
}

int main(int argc, char **argv) {
  assert(argc == 1 || argc == 3);
  uint8_t *rom = calloc(ROM_NIBBLES, 1u);
  assert(rom);

  char version[7];
  char label[16];
  set_version(rom, "HP48-P");
  assert(hp48_rom_version_text(rom, ROM_NIBBLES, version));
  assert(strcmp(version, "HP48-P") == 0);
  assert(hp48_rom_display_label(rom, ROM_NIBBLES, label, sizeof(label)));
  assert(strcmp(label, "HP 48GX P") == 0);

  set_version(rom, "HP48-R");
  assert(hp48_rom_display_label(rom, ROM_NIBBLES, label, sizeof(label)));
  assert(strcmp(label, "HP 48GX R") == 0);
  assert(!hp48_rom_display_label(rom, ROM_NIBBLES, label, 4u));

  set_version(rom, "HP49-X");
  assert(!hp48_rom_version_text(rom, ROM_NIBBLES, version));
  assert(!hp48_rom_display_label(rom, ROM_NIBBLES, label, sizeof(label)));
  assert(!hp48_rom_version_text(rom, ROM_NIBBLES - 1u, version));

  if (argc == 3) {
    FILE *input = fopen(argv[1], "rb");
    assert(input);
    assert(fread(rom, 1u, ROM_NIBBLES, input) == ROM_NIBBLES);
    assert(fgetc(input) == EOF);
    assert(fclose(input) == 0);
    assert(hp48_rom_display_label(rom, ROM_NIBBLES, label, sizeof(label)));
    assert(strcmp(label, argv[2]) == 0);
    printf("actual-rom-label=%s\n", label);
  }

  free(rom);
  return 0;
}
