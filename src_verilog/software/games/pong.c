#include "../driver/hdmi.h"
#include "../driver/ps2.h"
#include "../driver/sys.h"
#include "../sound.h"

void run_pong(void) {
    hdmi_clear(COLOR_BLACK);
    hdmi_draw_string(20, 12, "PONG - W/S", COLOR_CYAN);

    int pad_y = 200;
    int ball_x = 320, ball_y = 240;
    int ball_dx = 4, ball_dy = 4;

    while (1) {
        char c = ps2_get_char();
        if (c == 'W' && pad_y > 32) pad_y -= 16;
        if (c == 'S' && pad_y < 400) pad_y += 16;

        hdmi_draw_rect(ball_x, ball_y, 10, 10, COLOR_BLACK);
        hdmi_draw_rect(20, pad_y - 16, 10, 92, COLOR_BLACK);

        ball_x += ball_dx;
        ball_y += ball_dy;

        if (ball_y <= 30 || ball_y >= 468) ball_dy = -ball_dy;
        if (ball_x >= 626) ball_dx = -ball_dx;

        if (ball_x <= 30 && ball_y >= pad_y - 10 && ball_y <= pad_y + 65) {
            ball_dx = -ball_dx;
        } else if (ball_x < 10) {
            break;
        }

        hdmi_draw_rect(20, pad_y, 10, 60, COLOR_WHITE);
        hdmi_draw_rect(ball_x, ball_y, 10, 10, COLOR_RED);

        sys_delay_ms(20);
    }
}