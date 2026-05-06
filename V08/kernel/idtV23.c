/* https://github.com/asido/OS/blob/master/x86/idt.c */

#include <stdint.h>

#define IRQBASE 0x50

extern void _pic_init(void);
extern void _update_int0x30(void);
extern void _update_int0x31(void);
extern void outb_p(uint16_t port, uint8_t value);

struct idt_entry {
    uint16_t base_lo;
    uint16_t sel;
    uint8_t  always0;
    uint8_t  flags;
    uint16_t base_hi;
} __attribute__((packed));

struct idt_ptr {
    unsigned short limit;
    void *base;
} __attribute__((packed));

struct interrupt_frame {
    uint16_t ip;
    uint16_t cs;
    uint16_t flags;
    uint16_t sp;
    uint16_t ss;
} __attribute__((packed));

struct idt_entry idt[IRQBASE + 2];
struct idt_ptr idtp;

void idt_set_gate(unsigned char num, unsigned long base) {
    idt[num].base_lo = base & 0xFFFF;
    idt[num].sel = 0x08;
    idt[num].always0 = 0;
    idt[num].flags = 0x8e;
    idt[num].base_hi = base >> 16;
}

/* IRQ0 timer handler -> INT 50h */
__attribute__((interrupt)) void int0x50(struct interrupt_frame* frame) {
    _update_int0x30();
    outb_p(0x20, 0x20);
    frame = frame;
}

/* IRQ1 keyboard handler -> INT 51h */
__attribute__((interrupt)) void int0x51(struct interrupt_frame* frame) {
    _update_int0x31();
    outb_p(0x20, 0x20);
    frame = frame;
}

void _setIDT(void) {
    _pic_init();

    idtp.limit = (sizeof(struct idt_entry) * (IRQBASE + 2)) - 1;
    idtp.base = idt;

    idt_set_gate(IRQBASE,     (unsigned long) int0x50);
    idt_set_gate(IRQBASE + 1, (unsigned long) int0x51);

    __asm__("cli");
    __asm__ volatile("lidtl %0" : : "m" (idtp));
    __asm__("sti");
}