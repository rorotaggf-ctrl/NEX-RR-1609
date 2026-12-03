#ifndef HDMI_H
#define HDMI_H

#include "../stdint.h"

#define FB_WIDTH    640
#define FB_HEIGHT   480
#define FRAMEBUFFER ((volatile uint16_t *)0x00000000)

#define COLOR_BLACK 0x0000
#define COLOR_WHITE 0xFFFF
#define COLOR_RED   0xF800
#define COLOR_GREEN 0x07E0
#define COLOR_BLUE  0x001F
#define COLOR_CYAN  0x07FF

uint16_t hdmi_rgb565(uint8_t r, uint8_t g, uint8_t b);
void hdmi_clear(uint16_t color);
void hdmi_draw_pixel(int x, int y, uint16_t color);
void hdmi_draw_rect(int x, int y, int w, int h, uint16_t color);
void hdmi_draw_char(int x, int y, char c, uint16_t color);
void hdmi_draw_string(int x, int y, const char* str, uint16_t color);

#endif