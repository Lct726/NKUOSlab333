#include <trap.h>
#include <riscv.h>
#include <stdio.h>

// 测试异常处理的函数
void test_exceptions(void) {
    cprintf("Testing illegal instruction exception...\n");
    // 触发非法指令异常
    asm volatile(".word 0x00000000");
    
    cprintf("Testing breakpoint exception...\n");
    // 触发断点异常
    asm volatile("ebreak");
    
    cprintf("Exception tests completed.\n");
}