#include "../driver/hdmi.h"
#include "../driver/ps2.h"
#include "../driver/sys.h"
#include "../sound.h"

void run_snake(void) {
    hdmi_clear(COLOR_BLACK);
    hdmi_draw_string(20, 12, "SNAKE - WASD (ESC/Q TO EXIT)", COLOR_CYAN);

    int snake_x = 40, snake_y = 30;
    int dir_x = 1, dir_y = 0;
    int food_x = 60, food_y = 40;

    while (1) {
        char c = ps2_get_char();
        if (c == 'W' && dir_y == 0) { dir_x = 0; dir_y = -1; }
        if (c == 'S' && dir_y == 0) { dir_x = 0; dir_y = 1; }
        if (c == 'A' && dir_x == 0) { dir_x = -1; dir_y = 0; }
        if (c == 'D' && dir_x == 0) { dir_x = 1; dir_y = 0; }

        hdmi_draw_rect(snake_x * 8, snake_y * 8, 8, 8, COLOR_BLACK);
        snake_x += dir_x;
        snake_y += dir_y;

        if (snake_x < 0 || snake_x >= 80 || snake_y < 4 || snake_y >= 60) {
            break;
        }

        if (snake_x == food_x && snake_y == food_y) {
            bib_intro();
            food_x = (food_x + 17) % 70 + 5;
            food_y = (food_y + 11) % 45 + 6;
        }

        hdmi_draw_rect(food_x * 8, food_y * 8, 8, 8, COLOR_RED);
        hdmi_draw_rect(snake_x * 8, snake_y * 8, 8, 8, COLOR_GREEN);

        sys_delay_ms(60);
    }
}