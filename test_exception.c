#include <stdio.h>

int main() {
    // 插入非法指令测试
    asm volatile(".word 0x00000000");  // 显然无效的指令
    
    // 插入断点指令测试
    asm volatile("ebreak");
    
    return 0;
}