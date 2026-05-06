#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

extern void _setIDT(void);
extern uint8_t inb_p(uint16_t port);

static uint8_t DISP_FLAG = 0;

/* Check if wrong compiler */
#if defined(__linux__)
#error "You are not using a cross-compiler"
#endif

#if !defined(__i386__)
#error "Needs ix86-elf compiler"
#endif

/* VGA colors */
enum vga_color {
    VGA_COLOR_BLACK = 0,
    VGA_COLOR_BLUE = 1,
    VGA_COLOR_GREEN = 2,
    VGA_COLOR_CYAN = 3,
    VGA_COLOR_RED = 4,
    VGA_COLOR_MAGENTA = 5,
    VGA_COLOR_BROWN = 6,
    VGA_COLOR_LIGHT_GREY = 7,
    VGA_COLOR_DARK_GREY = 8,
    VGA_COLOR_LIGHT_BLUE = 9,
    VGA_COLOR_LIGHT_GREEN = 10,
    VGA_COLOR_LIGHT_CYAN = 11,
    VGA_COLOR_LIGHT_RED = 12,
    VGA_COLOR_LIGHT_MAGENTA = 13,
    VGA_COLOR_LIGHT_BROWN = 14,
    VGA_COLOR_WHITE = 15,
};

static inline uint8_t vga_entry_color(enum vga_color fg, enum vga_color bg) {
    return fg | bg << 4;
}

static inline uint16_t vga_entry(unsigned char uc, uint8_t color) {
    return (uint16_t) uc | (uint16_t) color << 8;
}

size_t strlen(const char* str) {
    size_t len = 0;
    while (str[len]) len++;
    return len;
}

#define VGA_WIDTH  80
#define VGA_HEIGHT 25
#define VGA_MEMORY 0xB8000

#define CCX 40
#define CCY 3

size_t terminal_row;
size_t terminal_column;
uint8_t terminal_color;
uint16_t* terminal_buffer = (uint16_t*) VGA_MEMORY;

/* ---------------- Terminal ---------------- */

void terminal_initialize(void) {
    terminal_row = 0;
    terminal_column = 0;
    terminal_color = vga_entry_color(VGA_COLOR_LIGHT_GREEN, VGA_COLOR_GREEN);

    for (size_t y = 0; y < VGA_HEIGHT; y++) {
        for (size_t x = 0; x < VGA_WIDTH; x++) {
            const size_t index = y * VGA_WIDTH + x;
            terminal_buffer[index] = vga_entry(' ', terminal_color);
        }
    }
}

void terminal_setcolor(uint8_t color) {
    terminal_color = color;
}

void terminal_setxy(size_t y, size_t x) {
    terminal_row = y;
    terminal_column = x;
}

void terminal_putentryat(char c, uint8_t color, size_t x, size_t y) {
    const size_t index = y * VGA_WIDTH + x;
    terminal_buffer[index] = vga_entry(c, color);
}

void terminal_putchar(char c) {
    terminal_putentryat(c, terminal_color, terminal_column, terminal_row);

    if (++terminal_column == VGA_WIDTH) {
        terminal_column = 0;
        if (++terminal_row == VGA_HEIGHT)
            terminal_row = 0;
    }
}

void terminal_write(const char* data, size_t size) {
    for (size_t i = 0; i < size; i++) {
        if (data[i] == '\n') {
            terminal_column = 0;
            terminal_row++;
        } else {
            terminal_putchar(data[i]);
        }
    }
}

void terminal_writestring(const char* data) {
    terminal_write(data, strlen(data));
}

/* ---------------- IRQ HANDLERS ---------------- */

void _update_int0x30(void) {
    terminal_setxy(CCY, CCX);
    const size_t index = CCY * VGA_WIDTH + CCX;

    if (DISP_FLAG == 1) {
        terminal_putchar(terminal_buffer[index] + 1);
    }
}

void _update_int0x31(void) {
    uint8_t scode = inb_p(0x60);

    char output[5] = {'0','x', 0, 0, 0};

    uint8_t upper = scode >> 4;
    uint8_t lower = scode & 0x0f;

    output[2] = (upper > 9) ? 'A' + upper - 10 : '0' + upper;
    output[3] = (lower > 9) ? 'A' + lower - 10 : '0' + lower;

    terminal_setcolor(vga_entry_color(VGA_COLOR_MAGENTA, VGA_COLOR_GREEN));
    terminal_setxy(3, 56);
    terminal_writestring(output);

    if (scode == 0x1C) {   // ENTER key
        DISP_FLAG = (DISP_FLAG == 1) ? 0 : 1;
    }
}

/* ---------------- MAIN ---------------- */

void kernel_main(void) {
    _setIDT();

    terminal_initialize();

    terminal_writestring("os423, a real OS, version 2.3 (c) 2007 in multiboot ...\n\n");

    terminal_setcolor(vga_entry_color(VGA_COLOR_BROWN, VGA_COLOR_GREEN));
    terminal_writestring("os423 Kernel written in asm in elf format\n");

    terminal_setcolor(vga_entry_color(VGA_COLOR_MAGENTA, VGA_COLOR_GREEN));
    terminal_writestring("Press ENTER to toggle animation ---> ");

    terminal_setcolor(vga_entry_color(VGA_COLOR_LIGHT_RED, VGA_COLOR_GREEN));
    terminal_setxy(CCY, CCX);
    terminal_putchar('a');
}