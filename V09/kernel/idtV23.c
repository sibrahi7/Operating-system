#include <stdint.h>

#define IRQBASE 0x30

extern void _pic_init(void);
extern void _update_int0x30(int paused);
extern void outb_p(uint16_t port, uint8_t value);
extern uint8_t inb_p(uint16_t port);

/* From fdcV23.c */
extern void int0x36_handler(void);

static volatile uint8_t ctrl_down = 0;
static volatile uint8_t paused = 0;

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
    uint32_t ip;
    uint32_t cs;
    uint32_t flags;
    uint32_t sp;
    uint32_t ss;
} __attribute__((packed));

struct idt_entry idt[IRQBASE + 1 + 6];
struct idt_ptr idtp;

void idt_set_gate(unsigned char num, unsigned long base) {
    idt[num].base_lo = base & 0xFFFF;
    idt[num].sel = 0x08;
    idt[num].always0 = 0;
    idt[num].flags = 0x8e;
    idt[num].base_hi = base >> 16;
}

__attribute__((interrupt)) void int0x30(struct interrupt_frame* frame) {
    frame = frame;
    _update_int0x30(paused);
    outb_p(0x20, 0x20);
}

__attribute__((interrupt)) void int0x31(struct interrupt_frame* frame) {
    frame = frame;

    uint8_t sc = inb_p(0x60);

    if (sc == 0x1D)
        ctrl_down = 1;
    else if (sc == 0x9D)
        ctrl_down = 0;
    else if (sc == 0x1F && ctrl_down)
        paused ^= 1;

    outb_p(0x20, 0x20);
}

/* IRQ6 floppy interrupt = 0x30 + 6 = 0x36 */
__attribute__((interrupt)) void int0x36(struct interrupt_frame* frame) {
    frame = frame;
    int0x36_handler();
    outb_p(0x20, 0x20);
}

void _setIDT(void) {
    _pic_init();

    idtp.limit = (sizeof(struct idt_entry) * (IRQBASE + 1 + 6)) - 1;
    idtp.base = idt;

    idt_set_gate(IRQBASE,     (unsigned long) int0x30);
    idt_set_gate(IRQBASE + 1, (unsigned long) int0x31);
    idt_set_gate(IRQBASE + 6, (unsigned long) int0x36);

    __asm__("cli");
    __asm__ volatile("lidtl %0" : : "m" (idtp));
    __asm__("sti");
}