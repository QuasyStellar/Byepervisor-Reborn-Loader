// This file is shared between kernel shellcode and hypervisor shellcode

typedef struct {
  uint64_t bzimage_pa;    // Already relocated by Kernel shellcode
  uint64_t initrd_pa;     // Already relocated by Kernel shellcode
  uint64_t payload_info_pa; // Already relocated by Kernel shellcode
} shellcode_hv_args;
