#ifndef PS2_H
#define PS2_H

#include "../stdint.h"

#define REG_PS2_KBD (*(volatile uint32_t *)0x80000004)

uint8_t ps2_poll_scancode(void);
char ps2_get_char(void);

#endif