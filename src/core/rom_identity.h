#pragma once

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

/* Read the six-character HP48-x identifier stored as unpacked Saturn
 * nibbles. The caller supplies seven bytes so the result is NUL-terminated. */
bool hp48_rom_version_text(const uint8_t *rom, size_t rom_size,
                           char version[7]);

/* Format the model label shown by the platform chrome. Keeping this boundary
 * separate lets a future calculator core supply labels such as "HP 50G 2.15"
 * without putting model-specific text back into the UI renderer. */
bool hp48_rom_display_label(const uint8_t *rom, size_t rom_size,
                            char *label, size_t label_size);
