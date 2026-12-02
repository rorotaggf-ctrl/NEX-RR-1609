#include "sound_drv.h"
#include "sys.h"

void sound_play_tone(uint32_t freq_hz, uint32_t duration_ms)
{
    if (freq_hz == 0)
    {
        sound_stop();
        return;
    }
    MMIO_SND_FREQ = 40500000 / freq_hz;
    MMIO_SND_CTRL = 1;
    if (duration_ms > 0)
    {
        sys_delay_ms(duration_ms);
        sound_stop();
    }
}

void sound_stop(void)
{
    MMIO_SND_CTRL = 0;
}