#include "../driver/hdmi.h"
#include "../driver/ps2.h"
#include "../driver/sound_drv.h"
#include "../driver/sys.h"

void run_pong(void)
{
    hdmi_clear(0x00);
    hdmi_draw_string(20, 10, "PONG - W/S", 0x1F);

    int pad_y = 100;
    int ball_x = 160, ball_y = 120;
    int ball_dx = 2, ball_dy = 2;

    while (1)
    {
        if (ps2_available())
        {
            char c = ps2_get_char();
            if (c == 'W' && pad_y > 24)
                pad_y -= 8;
            if (c == 'S' && pad_y < 190)
                pad_y += 8;
        }

        hdmi_draw_rect(ball_x, ball_y, 6, 6, 0x00);
        hdmi_draw_rect(10, pad_y - 8, 6, 46, 0x00);

        ball_x += ball_dx;
        ball_y += ball_dy;

        if (ball_y <= 22 || ball_y >= 234)
        {
            ball_dy = -ball_dy;
            sound_play_tone(440, 20);
        }

        if (ball_x >= 310)
        {
            ball_dx = -ball_dx;
            sound_play_tone(440, 20);
        }

        if (ball_x <= 16 && ball_y >= pad_y - 10 && ball_y <= pad_y + 35)
        {
            ball_dx = -ball_dx;
            sound_play_tone(660, 30);
        }
        else if (ball_x < 5)
        {
            sound_play_tone(150, 300);
            break;
        }

        hdmi_draw_rect(10, pad_y, 6, 30, 0xFF);
        hdmi_draw_rect(ball_x, ball_y, 6, 6, 0xE0);

        sys_delay_ms(25);
    }
}