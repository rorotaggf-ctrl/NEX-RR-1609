#ifndef PSRAM_H
#define PSRAM_H

#include "../stdint.h"

#define PSRAM_BASE 0x80000000
#define PSRAM_SIZE (8 * 1024 * 1024)

void psram_write32(uint32_t offset, uint32_t val);
uint32_t psram_read32(uint32_t offset);
void psram_copy(uint32_t dest, uint32_t src, uint32_t num_bytes);

#endif