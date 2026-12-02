#include "driver/hdmi.h"
#include "driver/ps2.h"
#include "driver/sound_drv.h"
#include "driver/sys.h"
#include "driver/psram.h"

extern void run_snake(void);
extern void run_pong(void);

static int str_eq(const char *a, const char *b)
{
    while (*a && *b)
    {
        if (*a != *b)
            return 0;
        a++;
        b++;
    }
    return (*a == 0 && *b == 0);
}

static void print_hex(int x, int y, uint32_t val, uint8_t color)
{
    char buf[9];
    const char hex[] = "0123456789ABCDEF";
    for (int i = 0; i < 8; i++)
    {
        buf[7 - i] = hex[val & 0xF];
        val >>= 4;
    }
    buf[8] = 0;
    hdmi_draw_string(x, y, buf, color);
}

void shell_main(void)
{
    char cmd_buf[32];
    int cmd_len = 0;
    int line_y = 64;

    hdmi_clear(0x03);
    hdmi_draw_string(16, 16, "NEX-RR-1609 RISC-V OS", 0xFF);
    hdmi_draw_string(16, 32, "COMMANDS: HELP, SNAKE, PONG, CORES, CLEAR", 0x1C);
    hdmi_draw_string(16, line_y, "> ", 0xFF);

    while (1)
    {
        char c = ps2_get_char();
        if (c == 0)
            continue;

        if (c == '\b' && cmd_len > 0)
        {
            cmd_len--;
            cmd_buf[cmd_len] = 0;
            hdmi_draw_rect(32 + cmd_len * 8, line_y, 8, 8, 0x03);
        }
        else if (c == '\n')
        {
            cmd_buf[cmd_len] = 0;
            line_y += 12;

            if (str_eq(cmd_buf, "SNAKE"))
            {
                run_snake();
                shell_main();
                return;
            }
            else if (str_eq(cmd_buf, "PONG"))
            {
                run_pong();
                shell_main();
                return;
            }
            else if (str_eq(cmd_buf, "CLEAR"))
            {
                shell_main();
                return;
            }
            else if (str_eq(cmd_buf, "CORES"))
            {
                hdmi_draw_string(16, line_y, "ACTIVE CORE ID: ", 0x1F);
                print_hex(144, line_y, sys_get_core_id(), 0xFF);
                line_y += 12;
            }
            else if (str_eq(cmd_buf, "CYCLES"))
            {
                hdmi_draw_string(16, line_y, "RDTSC: ", 0x1F);
                print_hex(72, line_y, sys_get_cycles(), 0xFF);
                line_y += 12;
            }
            else if (str_eq(cmd_buf, "HELP"))
            {
                hdmi_draw_string(16, line_y, "SNAKE PONG CORES CYCLES CLEAR", 0x1F);
                line_y += 12;
            }
            else if (cmd_len > 0)
            {
                hdmi_draw_string(16, line_y, "UNKNOWN CMD", 0xE0);
                line_y += 12;
            }

            if (line_y > 210)
            {
                shell_main();
                return;
            }

            cmd_len = 0;
            hdmi_draw_string(16, line_y, "> ", 0xFF);
        }
        else if (cmd_len < 30 && c >= ' ')
        {
            cmd_buf[cmd_len] = c;
            hdmi_draw_char(32 + cmd_len * 8, line_y, c, 0xFF);
            cmd_len++;
        }
    }
}