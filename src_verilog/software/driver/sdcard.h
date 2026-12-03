#ifndef SDCARD_H
#define SDCARD_H

#include "../stdint.h"

#define MMIO_SD_DATA (*((volatile uint32_t *)0x40000020))
#define MMIO_SD_STATUS (*((volatile uint32_t *)0x40000024))

int sdcard_init(void);
int sdcard_read_sector(uint32_t sector, uint8_t *buffer);

#endif