#include "psram.h"

void psram_write32(uint32_t offset, uint32_t val)
{
    *((volatile uint32_t *)(PSRAM_BASE + offset)) = val;
}

uint32_t psram_read32(uint32_t offset)
{
    return *((volatile uint32_t *)(PSRAM_BASE + offset));
}

void psram_copy(uint32_t dest, uint32_t src, uint32_t num_bytes)
{
    volatile uint8_t *d = (volatile uint8_t *)(PSRAM_BASE + dest);
    volatile uint8_t *s = (volatile uint8_t *)(PSRAM_BASE + src);
    for (uint32_t i = 0; i < num_bytes; i++)
    {
        d[i] = s[i];
    }
}