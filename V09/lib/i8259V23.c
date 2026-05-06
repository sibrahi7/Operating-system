#include <stdint.h>

/* I/O ports for master and slave PICs */
#define PIC1_CMD   0x0020
#define PIC1_DATA  0x0021
#define PIC2_CMD   0x00A0
#define PIC2_DATA  0x00A1

/* ICW1 flags */
#define ICW1_IC4   0x01
#define ICW1_MB1   0x10   /* must be set */

/* ICW4 flags */
#define ICW4_8086  0x01
#define ICW4_M     0x04

/* Interrupt offsets */
#define IRQ0 0x30   /* Master PIC starts at 0x30 */
#define IRQ8 0x38   /* Slave PIC starts at 0x38 */

extern void outb_p(uint16_t port, uint8_t value);

/*
 * Initialize and remap the PIC
 * Enable:
 *   IRQ0 = Timer
 *   IRQ1 = Keyboard
 *   IRQ6 = Floppy
 */
void _pic_init(void) {

    /* Start initialization sequence */
    outb_p(PIC1_CMD, ICW1_MB1 | ICW1_IC4);
    outb_p(PIC2_CMD, ICW1_MB1 | ICW1_IC4);

    /* Set interrupt vector offsets */
    outb_p(PIC1_DATA, IRQ0);
    outb_p(PIC2_DATA, IRQ8);

    /* Tell Master PIC that Slave is at IRQ2 */
    outb_p(PIC1_DATA, 0x04);

    /* Tell Slave PIC its cascade identity */
    outb_p(PIC2_DATA, 0x02);

    /* Set 8086/88 mode */
    outb_p(PIC1_DATA, ICW4_8086 | ICW4_M);
    outb_p(PIC2_DATA, ICW4_8086);

    /*
     * Interrupt mask:
     * 0 = enable, 1 = disable
     *
     * Bit layout:
     * IRQ7 IRQ6 IRQ5 IRQ4 IRQ3 IRQ2 IRQ1 IRQ0
     *
     * Enable:
     *   IRQ0 (timer)
     *   IRQ1 (keyboard)
     *   IRQ6 (floppy)
     *
     * Binary: 10111100 = 0xBC
     */
    outb_p(PIC1_DATA, 0xBC);

    /* Disable all interrupts on slave PIC */
    outb_p(PIC2_DATA, 0xFF);
}