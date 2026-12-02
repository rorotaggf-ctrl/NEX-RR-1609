#include "sdcard.h"

int sdcard_init(void)
{
    return (MMIO_SD_STATUS & 0x01) ? 0 : -1;
}

int sdcard_read_sector(uint32_t sector, uint8_t *buffer)
{
    MMIO_SD_DATA = sector;
    while (MMIO_SD_STATUS & 0x02)
        ;
    for (int i = 0; i < 512; i++)
    {
        buffer[i] = (uint8_t)(MMIO_SD_DATA & 0xFF);
    }
    return 0;
}