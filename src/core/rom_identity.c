#include "rom_identity.h"

#include <stdio.h>
#include <string.h>

#define HP48_ROM_NIBBLES 0x100000u
#define HP48_VERSION_ADDRESS 0x7ffbfu
#define HP48_VERSION_BYTES 6u

bool hp48_rom_version_text(const uint8_t *rom, size_t rom_size,
                           char version[7]) {
  if (!rom || !version || rom_size != HP48_ROM_NIBBLES) return false;

  for (size_t i = 0; i < HP48_VERSION_BYTES; ++i) {
    size_t address = HP48_VERSION_ADDRESS + i * 2u;
    uint8_t low = rom[address];
    uint8_t high = rom[address + 1u];
    if (low > 0x0fu || high > 0x0fu) return false;
    version[i] = (char)(low | (high << 4));
  }
  version[HP48_VERSION_BYTES] = '\0';
  return memcmp(version, "HP48-", 5u) == 0 &&
         version[5] >= 'A' && version[5] <= 'Z';
}

bool hp48_rom_display_label(const uint8_t *rom, size_t rom_size,
                            char *label, size_t label_size) {
  char version[7];
  if (!label || label_size == 0u ||
      !hp48_rom_version_text(rom, rom_size, version))
    return false;

  int written = snprintf(label, label_size, "HP 48GX %c", version[5]);
  return written >= 0 && (size_t)written < label_size;
}
