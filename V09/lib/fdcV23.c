/*
read floppy sector without DMA example // 3. Wait for IRQ6 (Floppy interrupt) and
read data via DMA
fdc floppy no dma write sectors c example // int write_sector_no_dma
multiboot2 fdc floppy read write sectors c example kmain
multiboot2 fdc read sector c example
multiboot2 fdc floppy read write sectors c example
*/
#include <stdint.h>
extern void outb_p(uint16_t port, uint8_t value);
uint8_t inb_p(uint16_t port);
// I/O Port Definitions
#define FDC_DATA_REG 0x3F5 // DATA_FIFO
#define FDC_STATUS_REG 0x3F4
#define FDC_CMD_REG 0x3F5
#define FDC_DIGITAL_REG 0x3F2 // FDC_DOR_REG
#define FDC_CCR_REG 0x3F7
// Commands
#define FDC_CMD_READ_SECT 0xE6 // 0x46
#define FDC_CMD_WRITE_SECT 0xC5
#define FDC_CMD_RECALIBRATE 0x07
volatile int fdc_irq_fired = 0;
// Called by your assembly ISR stub
void int0x36_handler() {
fdc_irq_fired = 1;
//outb_p(0x20, 0x20); // Send EOI to PIC
}
void fdc_wait_irq() {
while (!fdc_irq_fired); // Add a timeout for safety
fdc_irq_fired = 0;
}
// Wait for FDC to be ready
void fdc_wait() {
while (!(inb_p(FDC_STATUS_REG) & 0x80)); // Wait for MSR_RQM
}
// Send command to FDC
void fdc_send_cmd(uint8_t cmd) {
fdc_wait();
outb_p(FDC_CMD_REG, cmd);
}
// PIO helper
void fdc_send_byte(uint8_t byte) {
fdc_wait();
outb_p(FDC_DATA_REG, byte);
}
// Read a result byte from the FDC
uint8_t fdc_read_byte() {
fdc_wait();
return inb_p(FDC_DATA_REG);
}
void fdc_motor_on() {
outb_p(FDC_DIGITAL_REG, 0x0C); // Motor on, DMA off, IRQ on, Drive A
outb_p(FDC_CCR_REG, 0x00); // Set 500Kbps data rate
}
void fdc_motor_off() {
outb_p(FDC_DIGITAL_REG, 0x00);
}
void fdc_init() {
fdc_motor_on();
// Reset controller
outb_p(FDC_DIGITAL_REG, 0x00);
outb_p(FDC_DIGITAL_REG, 0x0C);
// Recalibrate
fdc_send_cmd(FDC_CMD_RECALIBRATE);
fdc_send_cmd(0);
}
// Read sector (simplified - requires DMA transfer set up elsewhere)
void floppy_read_sector(uint8_t track, uint8_t head, uint8_t sector, uint8_t*
buffer) {
fdc_motor_on();
// 1. Send Command (Read Data = 0x06 or 0xE6)
fdc_send_cmd(FDC_CMD_READ_SECT);
// 2. Send Parameters
fdc_wait(); outb_p(FDC_DATA_REG, (head << 2) | 0); // Head & Drive
fdc_wait(); outb_p(FDC_DATA_REG, track);
fdc_wait(); outb_p(FDC_DATA_REG, head);
fdc_wait(); outb_p(FDC_DATA_REG, sector);
fdc_wait(); outb_p(FDC_DATA_REG, 2); // Sector size (2 = 512 bytes)
fdc_wait(); outb_p(FDC_DATA_REG, 0x12); // Last sector on track
fdc_wait(); outb_p(FDC_DATA_REG, 0x1B); // Gap 3 length
fdc_wait(); outb_p(FDC_DATA_REG, 0xFF); // Data length
// 3. Wait for IRQ6 (Floppy interrupt) and read data via DMA
// Simple PIO read/write helper (without DMA - slow)
// Reading 512 bytes for one sector
__asm__ volatile("cli");
for (int i = 0; i < 512; i++) {
// 1. Wait for RQM to be set and DIO to be 1 (ready to output)
while ((inb_p(FDC_STATUS_REG) & 0xC0) != 0xC0);
// 2. Read the byte from the Data Register
buffer[i] = inb_p(FDC_DATA_REG);
}
__asm__ volatile("sti");
// The FDC fires IRQ 6 after the last byte is read to signal Result Phase
fdc_wait_irq();
// 4. Read Result Phase (7 bytes)
for (int i = 0; i < 7; i++) {
fdc_read_byte();
}
fdc_motor_off();
}
// Write sector
void floppy_write_sector(uint8_t track, uint8_t head, uint8_t sector, uint8_t*
buffer) {
fdc_motor_on();
// 1. Send Command (Write Data = 0x05 or 0xC5)
fdc_send_cmd(FDC_CMD_WRITE_SECT);
// 2. Send Parameters (Same as read)
fdc_wait(); outb_p(FDC_DATA_REG, (head << 2) | 0);
fdc_wait(); outb_p(FDC_DATA_REG, track);
fdc_wait(); outb_p(FDC_DATA_REG, head);
fdc_wait(); outb_p(FDC_DATA_REG, sector);
fdc_wait(); outb_p(FDC_DATA_REG, 2);
fdc_wait(); outb_p(FDC_DATA_REG, 18);
fdc_wait(); outb_p(FDC_DATA_REG, 27);
fdc_wait(); outb_p(FDC_DATA_REG, 0xFF);
// 3. Wait for IRQ6 and transfer data via DMA
// Sending 512 bytes to the disk
__asm__ volatile("cli");
for (int i = 0; i < 512; i++) {
// Wait until RQM=1 and DIO=0
// If DIO becomes 1 here, an error occurred (check ST0)
while ((inb_p(FDC_STATUS_REG) & 0xC0) != 0x80);
// Send the next byte of the sector
outb_p(FDC_DATA_REG, buffer[i]);
}
__asm__ volatile("sti");
// 4. Read Result Phase (7 bytes)
for (int i = 0; i < 7; i++) {
fdc_read_byte();
}
fdc_motor_off();
__asm__("sti");
}
/* Detecting the Floppy Type (CMOS) */
#define CMOS_ADDR 0x70
#define CMOS_DATA 0x71
extern void terminal_writestring(const char* data);
const char * drive_types[8] = {
"none",
"360kB 5.25\"",
"1.2MB 5.25\"",
"720kB 3.5\"",
"1.44MB 3.5\"",
"2.88MB 3.5\"",
"unknown type",
"unknown type"
};
uint8_t get_RTC_register(uint32_t reg) {
outb_p(CMOS_ADDR, reg);
return inb_p(CMOS_DATA);
}
// Obviously you'd have this return the data, start drivers or something.
void floppy_detect_drives(void) {
uint8_t drives = get_RTC_register(0x10);
terminal_writestring(" - Floppy drive 0: ");
terminal_writestring(drive_types[drives >> 4]);
terminal_writestring(" - Floppy drive 1: ");
terminal_writestring(drive_types[drives & 0xf]);
}
/*void kmain(uint32_t mb_info) {
// Initialize Floppy (Motor on, reset controller)
outb(FDC_DIGITAL_REG, 0x1C);
// Example: Read Track 0, Head 0, Sector 1
// floppy_read_sector(0, 0, 1);
while(1);
}*/
