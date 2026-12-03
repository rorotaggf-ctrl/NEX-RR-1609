#include "sound.h"
#include "driver/sys.h"

extern void shell_main(void);

void main(void) {
    uint32_t core_id = sys_get_core_id();

    if (core_id == 0) {
        sys_set_leds(0x3F);
        sound_init();
        bib_intro();
        shell_main();
    } else {
        while (1);
    }
}