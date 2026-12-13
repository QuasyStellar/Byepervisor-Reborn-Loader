#include "../../include/config.h"
#include "boot_payload.h"
#include "utils.h"

/* Naked functions may only contain asm in current clang, so the whole entry
 * sequence is spelled out here. We arrive with CR3 already on the 1:1 map and
 * an unusable stack: read the initial APIC id, pick this core's stack in the
 * cave, then jump into the Payload boot code. */
__attribute__((section(".entry_point"), naked)) uint32_t main(void) {
  __asm__ volatile("movl $1, %%eax\n\t"
                   "cpuid\n\t"
                   "shrl $24, %%ebx\n\t"
                   "shlq $12, %%rbx\n\t"
                   "movq $0x110000000, %%rax\n\t" /* hv_base_rsp */
                   "addq %%rbx, %%rax\n\t"
                   "movq %%rax, %%rsp\n\t"
                   "movq %%rsp, %%rbp\n\t"
                   "jmp entry\n\t"
                   :
                   :
                   : "rax", "rbx", "rcx", "rdx", "memory");
}
