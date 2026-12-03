#include "driver/hdmi.h"
#include "driver/ps2.h"
#include "driver/sys.h"
#include "sound.h"

extern void run_snake(void);
extern void run_pong(void);

static int str_eq(const char* a, const char* b) {
    while (*a && *b) {
        if (*a != *b) return 0;
        a++; b++;
    }
    return (*a == 0 && *b == 0);
}

void shell_main(void) {
    char cmd_buf[32];
    int cmd_len = 0;
    int line_y = 80;

    hdmi_clear(hdmi_rgb565(0, 0, 8));
    hdmi_draw_string(20, 20, "NEX-RR-1609 6-CORE RISC-V OS (640X480 RGB565)", COLOR_WHITE);
    hdmi_draw_string(20, 40, "COMMANDS: SNAKE, PONG, DOOM, STARWARS, MONEY, CLEAR", COLOR_CYAN);
    hdmi_draw_string(20, line_y, "> ", COLOR_WHITE);

    while (1) {
        char c = ps2_get_char();
        if (c == 0) continue;

        if (c == '\b' && cmd_len > 0) {
            cmd_len--;
            cmd_buf[cmd_len] = 0;
            hdmi_draw_rect(36 + cmd_len * 8, line_y, 8, 8, hdmi_rgb565(0, 0, 8));
        } else if (c == '\n') {
            cmd_buf[cmd_len] = 0;
            line_y += 14;

            if (str_eq(cmd_buf, "SNAKE")) {
                run_snake();
                shell_main();
                return;
            } else if (str_eq(cmd_buf, "PONG")) {
                run_pong();
                shell_main();
                return;
            } else if (str_eq(cmd_buf, "DOOM")) {
                doom_intro();
            } else if (str_eq(cmd_buf, "STARWARS")) {
                starwars_intro();
            } else if (str_eq(cmd_buf, "MONEY")) {
                money_intro();
            } else if (str_eq(cmd_buf, "CLEAR")) {
                shell_main();
                return;
            } else if (cmd_len > 0) {
                hdmi_draw_string(20, line_y, "UNKNOWN CMD", COLOR_RED);
                line_y += 14;
            }

            if (line_y > 440) {
                shell_main();
                return;
            }

            cmd_len = 0;
            hdmi_draw_string(20, line_y, "> ", COLOR_WHITE);
        } else if (cmd_len < 30 && c >= ' ') {
            cmd_buf[cmd_len] = c;
            hdmi_draw_char(36 + cmd_len * 8, line_y, c, COLOR_WHITE);
            cmd_len++;
            sys_set_leds(cmd_len);
        }
    }
}