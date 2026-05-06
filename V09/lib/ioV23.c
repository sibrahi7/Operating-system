
#include <stdint.h>

void outb_p(uint16_t port, uint8_t value) {
  /* asm("":) known as extended asm, use %% as a prefix 
	outb val,al; outb 0x80,0=wait 
Intel Syntax
mov dx,port
mov al,value
out dx,al	*/
  asm volatile ("outb %%al,%%dx; outb %%al,$0x80;"
	: 
	:"d" (port), "a" (value) ); 

 /*__asm__ volatile ("outb %b0,%w1" : : "a"(value), "Nd"(port) : "memory"); */

}
 
uint8_t inb_p(uint16_t port) {
    uint8_t ret;
    __asm__ volatile ( "inb %w1, %b0"
                   : "=a"(ret)
                   : "Nd"(port)
                   : "memory");
    return ret;
}
