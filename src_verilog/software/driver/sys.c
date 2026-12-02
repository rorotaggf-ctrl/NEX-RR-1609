#include "sys.h"

uint32_t sys_get_core_id(void) {
    return MMIO_CORE_ID & 0x07;
}

uint32_t sys_get_cycles(void) {
    return MMIO_CYCLE_COUNT;
}

void sys_set_leds(uint8_t pattern) {
    MMIO_DEBUG_LEDS = pattern;
}

void sys_delay_ms(uint32_t ms) {
    uint32_t start = sys_get_cycles();
    uint32_t cycles = ms * 40500;
    while ((sys_get_cycles() - start) < cycles);
}