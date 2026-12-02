#include "ps2.h"

int ps2_available(void)
{
    return MMIO_PS2_STATUS & 0x01;
}

uint8_t ps2_read_raw(void)
{
    while (!ps2_available())
        ;
    return (uint8_t)(MMIO_PS2_DATA & 0xFF);
}

char ps2_get_char(void)
{
    static int is_break = 0;
    while (1)
    {
        uint8_t code = ps2_read_raw();
        if (code == 0xF0)
        {
            is_break = 1;
            continue;
        }
        if (is_break)
        {
            is_break = 0;
            continue;
        }

        switch (code)
        {
        case 0x1C:
            return 'A';
        case 0x32:
            return 'B';
        case 0x21:
            return 'C';
        case 0x23:
            return 'D';
        case 0x24:
            return 'E';
        case 0x2B:
            return 'F';
        case 0x34:
            return 'G';
        case 0x33:
            return 'H';
        case 0x43:
            return 'I';
        case 0x42:
            return 'K';
        case 0x4B:
            return 'L';
        case 0x3A:
            return 'M';
        case 0x31:
            return 'N';
        case 0x44:
            return 'O';
        case 0x4D:
            return 'P';
        case 0x2D:
            return 'R';
        case 0x1B:
            return 'S';
        case 0x2C:
            return 'T';
        case 0x3C:
            return 'U';
        case 0x2A:
            return 'V';
        case 0x1D:
            return 'W';
        case 0x22:
            return 'X';
        case 0x35:
            return 'Y';
        case 0x1A:
            return 'Z';
        case 0x45:
            return '0';
        case 0x16:
            return '1';
        case 0x1E:
            return '2';
        case 0x26:
            return '3';
        case 0x25:
            return '4';
        case 0x2E:
            return '5';
        case 0x36:
            return '6';
        case 0x3D:
            return '7';
        case 0x3E:
            return '8';
        case 0x46:
            return '9';
        case 0x29:
            return ' ';
        case 0x5A:
            return '\n';
        case 0x66:
            return '\b';
        default:
            return 0;
        }
    }
}