#include "sys.h"

uint32_t sys_get_core_id(void) {
    return REG_CORE_ID;
}

void sys_set_leds(uint8_t pattern) {
    REG_LEDS = (uint32_t)(~pattern & 0x3F);
}

void sys_delay_ms(uint32_t ms) {
    for (volatile uint32_t i = 0; i < ms * 4000; i++);
}