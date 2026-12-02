#include "../driver/hdmi.h"
#include "../driver/ps2.h"
#include "../driver/sound_drv.h"
#include "../driver/sys.h"

void run_snake(void)
{
    hdmi_clear(0x00);
    hdmi_draw_string(20, 10, "SNAKE - WASD", 0x1F);

    int snake_x = 20, snake_y = 20;
    int dir_x = 1, dir_y = 0;
    int food_x = 40, food_y = 30;

    while (1)
    {
        if (ps2_available())
        {
            char c = ps2_get_char();
            if (c == 'W' && dir_y == 0)
            {
                dir_x = 0;
                dir_y = -1;
            }
            if (c == 'S' && dir_y == 0)
            {
                dir_x = 0;
                dir_y = 1;
            }
            if (c == 'A' && dir_x == 0)
            {
                dir_x = -1;
                dir_y = 0;
            }
            if (c == 'D' && dir_x == 0)
            {
                dir_x = 1;
                dir_y = 0;
            }
        }

        hdmi_draw_rect(snake_x * 4, snake_y * 4, 4, 4, 0x00);
        snake_x += dir_x;
        snake_y += dir_y;

        if (snake_x < 0 || snake_x >= 80 || snake_y < 6 || snake_y >= 60)
        {
            sound_play_tone(150, 200);
            break;
        }

        if (snake_x == food_x && snake_y == food_y)
        {
            sound_play_tone(880, 50);
            food_x = (food_x + 17) % 70 + 5;
            food_y = (food_y + 11) % 45 + 8;
        }

        hdmi_draw_rect(food_x * 4, food_y * 4, 4, 4, 0xE0);
        hdmi_draw_rect(snake_x * 4, snake_y * 4, 4, 4, 0x1C);

        sys_delay_ms(80);
    }
}