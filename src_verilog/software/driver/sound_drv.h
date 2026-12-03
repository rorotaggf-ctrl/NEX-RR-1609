#ifndef SOUND_DRV_H
#define SOUND_DRV_H

#include "../stdint.h"

#define MMIO_SND_FREQ (*((volatile uint32_t *)0x40000010))
#define MMIO_SND_CTRL (*((volatile uint32_t *)0x40000014))

void sound_play_tone(uint32_t freq_hz, uint32_t duration_ms);
void sound_stop(void);

#endif