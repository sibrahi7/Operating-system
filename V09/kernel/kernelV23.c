#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

extern void _setIDT(void);
extern void floppy_read_sector(uint8_t track, uint8_t head, uint8_t sector, uint8_t* buffer);

/* Check compiler target */
#if defined(__linux__)
#error "You are not using a cross-compiler, you will most certainly run into trouble"
#endif

#if !defined(__i386__)
#error "This tutorial needs to be compiled with a ix86-elf compiler"
#endif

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
	while (str[len])
		len++;
	return len;
}

#define VGA_WIDTH   80
#define VGA_HEIGHT  25
#define VGA_MEMORY  0xB8000

#define CCX  40
#define CCY  3

#define CLK_X  72
#define CLK_Y  0
#define TICKS_PER_SEC 18

size_t terminal_row;
size_t terminal_column;
uint8_t terminal_color;
uint16_t* terminal_buffer = (uint16_t*)VGA_MEMORY;

static uint32_t tick_count = 0;
static uint32_t seconds = 0;

/* This buffer receives one 512-byte sector from a.img */
uint8_t sector_buffer[512];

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
	terminal_column = x;
	terminal_row = y;
}

void terminal_putentryat(char c, uint8_t color, size_t x, size_t y) {
	if (x >= VGA_WIDTH || y >= VGA_HEIGHT)
		return;

	const size_t index = y * VGA_WIDTH + x;
	terminal_buffer[index] = vga_entry(c, color);
}

void terminal_putchar(char c) {
	if (terminal_row >= VGA_HEIGHT)
		return;

	terminal_putentryat(c, terminal_color, terminal_column, terminal_row);

	if (++terminal_column == VGA_WIDTH) {
		terminal_column = 0;
		if (++terminal_row == VGA_HEIGHT)
			terminal_row = VGA_HEIGHT - 1;
	}
}

void terminal_write(const char* data, size_t size) {
	for (size_t i = 0; i < size; i++) {
		if (data[i] == '\0')
			break;

		if (data[i] == '\n') {
			terminal_column = 0;
			terminal_row++;
			if (terminal_row >= VGA_HEIGHT)
				return;
		}
		else if (data[i] == '\r') {
			terminal_column = 0;
		}
		else {
			terminal_putchar(data[i]);
		}
	}
}

void terminal_writestring(const char* data) {
	terminal_write(data, strlen(data));
}

static void render_clock(void) {
	uint8_t clr = vga_entry_color(VGA_COLOR_WHITE, VGA_COLOR_BLUE);

	uint32_t s = seconds % 60;
	uint32_t m = (seconds / 60) % 60;
	uint32_t h = (seconds / 3600) % 100;

	char buf[8];
	buf[0] = '0' + (h / 10);
	buf[1] = '0' + (h % 10);
	buf[2] = ':';
	buf[3] = '0' + (m / 10);
	buf[4] = '0' + (m % 10);
	buf[5] = ':';
	buf[6] = '0' + (s / 10);
	buf[7] = '0' + (s % 10);

	for (int i = 0; i < 8; i++)
		terminal_putentryat(buf[i], clr, CLK_X + i, CLK_Y);
}

void _update_int0x30(int paused) {
	terminal_setxy(CCY, CCX);

	const size_t index = CCY * VGA_WIDTH + CCX;
	terminal_putchar((char)(terminal_buffer[index] + 1));

	if (!paused) {
		if (++tick_count >= TICKS_PER_SEC) {
			tick_count = 0;
			seconds++;
		}
	}

	render_clock();
}

/* Display logo loaded from a.img sector */
static void render_logo_from_floppy(void) {
	/*
	   Assignment 9:
	   a.img is attached as floppy.
	   Assignment 1 logo is stored after boot sector.
	   CHS sector number starts from 1, so sector 2 = second physical sector.
	*/
	floppy_read_sector(0, 0, 2, sector_buffer);

	terminal_setcolor(vga_entry_color(VGA_COLOR_LIGHT_MAGENTA, VGA_COLOR_BLUE));
	terminal_setxy(8, 16);

	int row = 8;
int col = 16;

terminal_setcolor(vga_entry_color(VGA_COLOR_LIGHT_MAGENTA, VGA_COLOR_BLUE));
terminal_setxy(row, col);

for (int i = 0; i < 512; i++) {
    char c = sector_buffer[i];

    if (c == '\0') break;
    if (c == '\r') continue;

    if (c == '\n') {
        row++;
        col = 16;
        terminal_setxy(row, col);
    } else {
        terminal_putchar(c);
        col++;

        if (col >= 80) {
            row++;
            col = 16;
            terminal_setxy(row, col);
        }
    }
}
}

void kernel_main(void) {
	_setIDT();

	terminal_initialize();

	terminal_writestring("os423, a real OS, version 2.3 (c) 2007 in multiboot ...\n\n");

	terminal_setcolor(vga_entry_color(VGA_COLOR_BROWN, VGA_COLOR_GREEN));
	terminal_writestring("os423 Kernel written in asm in elf format\n");

	terminal_setcolor(vga_entry_color(VGA_COLOR_MAGENTA, VGA_COLOR_GREEN));
	terminal_writestring("Press a key to see changes ---> ");

	terminal_setcolor(vga_entry_color(VGA_COLOR_LIGHT_RED, VGA_COLOR_GREEN));
	terminal_setxy(CCY, CCX);
	terminal_putchar('a');

	render_logo_from_floppy();

	while (1) {
		__asm__ volatile("hlt");
	}
}