// 测试非法指令异常处理
void test_illegal_instruction() {
    // 插入一条非法指令
    asm volatile(".word 0x00000000");
}