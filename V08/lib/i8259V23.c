/* https://github.com/grahamedgecombe/arc/blob/master/kernel/arc/intr/pic.c */

#include <stdint.h>

/* the I/O ports for the master and slave PICs */
#define PIC1_CMD  0x0020
#define PIC1_DATA 0x0021
#define PIC2_CMD  0x00A0
#define PIC2_DATA 0x00A1

/* ICW1 flags */
#define ICW1_IC4  0x1
#define ICW1_SNGL 0x2
#define ICW1_ADI  0x4
#define ICW1_LTIM 0x8
#define ICW1_MB1  0x10 /* must be set to 1 */

/*
 * ICW2: interrupt vector offset
 * ICW3: for the master, bits indicate which IRx lines are connected to slaves,
 *       for slaves, the number of the IRx line the slave is connected to on
 *       the master.
 */

/* ICW4 flags */
#define ICW4_8086 0x1
#define ICW4_AEOI 0x2
#define ICW4_M    0x4  /* don't care if BUF not set */
#define ICW4_BUF  0x8
#define ICW4_SFNM 0x10

/* OCW2 flags */
#define OCW2_EOI 0x20
#define OCW2_SL  0x40
#define OCW2_R   0x80

/* OCW3 flags */
#define OCW3_RIS  0x1
#define OCW3_RR   0x2
#define OCW3_P    0x4
#define OCW3_MB1  0x8  /* must be set to 1 */
#define OCW3_SMM  0x20
#define OCW3_ESMM 0x40

#define IRQ0	0x50	/* map IRQ0 to int 30h */
#define IRQ8	0x58

extern void outb_p(uint16_t port, uint8_t value);

/* remaps the PICs so IRQ0 -> IRQ15 do not clash with CPU exceptions */
void _pic_init(void) {
  /* start initialising the PICs */
  outb_p(PIC1_CMD, ICW1_MB1 | ICW1_IC4);
  outb_p(PIC2_CMD, ICW1_MB1 | ICW1_IC4);

  /* set the offsets */
  outb_p(PIC1_DATA, IRQ0);
  outb_p(PIC2_DATA, IRQ8);

  /* tell the PICs how they are wired to each other */
  outb_p(PIC1_DATA, 0x04); /* IRQ2 has slave */
  outb_p(PIC2_DATA, 0x02); /* connected to IRQ2 of master */

  /* change the PICs to use 8086 mode */
  outb_p(PIC1_DATA, ICW4_8086 | ICW4_M);
  outb_p(PIC2_DATA, ICW4_8086);

  /* mask every IRQ by default except IRQ0 which is used for cascading */
  outb_p(PIC1_DATA, 0xFC);
  outb_p(PIC2_DATA, 0xFF);
}

