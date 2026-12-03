#ifndef SYS_H
#define SYS_H

#include "../stdint.h"

#define REG_LEDS    (*(volatile uint32_t *)0x80000000)
#define REG_CORE_ID (*(volatile uint32_t *)0x80000010)

uint32_t sys_get_core_id(void);
void sys_set_leds(uint8_t pattern);
void sys_delay_ms(uint32_t ms);

#endif