#pragma once

#include <mach/mach.h>
#include <sys/sysctl.h>
#include <stdio.h>
#include <stdint.h>

struct memory {
  host_t host;
  mach_msg_type_number_t count;
  vm_size_t page_size;
  uint64_t total_bytes;

  int used_percent;
  double used_gb;
  double total_gb;
};

static inline void memory_init(struct memory* memory) {
  memory->host = mach_host_self();
  memory->count = HOST_VM_INFO64_COUNT;
  host_page_size(memory->host, &memory->page_size);

  uint64_t mem_size = 0;
  size_t len = sizeof(mem_size);
  sysctlbyname("hw.memsize", &mem_size, &len, NULL, 0);

  memory->total_bytes = mem_size;
  memory->total_gb = (double)mem_size / (1024.0 * 1024.0 * 1024.0);
}

static inline void memory_update(struct memory* memory) {
  vm_statistics64_data_t vm_stat;
  kern_return_t error = host_statistics64(memory->host,
                                          HOST_VM_INFO64,
                                          (host_info64_t)&vm_stat,
                                          &memory->count               );

  if (error != KERN_SUCCESS) {
    printf("Error: Could not read vm statistics.\n");
    return;
  }

  // Active + wired + compressed pages are counted as "used" memory, matching
  // the way Activity Monitor reports memory pressure/usage on macOS.
  uint64_t used_pages = vm_stat.active_count
                       + vm_stat.wire_count
                       + vm_stat.compressor_page_count;

  uint64_t used_bytes = used_pages * (uint64_t)memory->page_size;

  memory->used_gb = (double)used_bytes / (1024.0 * 1024.0 * 1024.0);
  memory->used_percent = (int)((double)used_bytes
                                / (double)memory->total_bytes * 100.0);
}
