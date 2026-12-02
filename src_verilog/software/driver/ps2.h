#ifndef PS2_H
#define PS2_H

#include <stdint.h>

#define MMIO_PS2_DATA (*((volatile uint32_t *)0x40000000))
#define MMIO_PS2_STATUS (*((volatile uint32_t *)0x40000004))

int ps2_available(void);
uint8_t ps2_read_raw(void);
char ps2_get_char(void);

#endif