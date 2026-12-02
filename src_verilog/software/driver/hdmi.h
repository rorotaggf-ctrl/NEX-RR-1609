#ifndef HDMI_H
#define HDMI_H

#include <stdint.h>

#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 240
#define FRAMEBUFFER ((volatile uint8_t *)0x80000000)

void hdmi_clear(uint8_t color);
void hdmi_draw_pixel(int x, int y, uint8_t color);
void hdmi_draw_rect(int x, int y, int w, int h, uint8_t color);
void hdmi_draw_char(int x, int y, char c, uint8_t color);
void hdmi_draw_string(int x, int y, const char *str, uint8_t color);

#endif