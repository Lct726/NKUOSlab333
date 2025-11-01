.text
.globl _start
_start:
    # 测试非法指令异常
    .word 0x00000000    # 无效指令
    
    # 测试断点异常
    ebreak              # 断点指令
    
    # 正常退出
    li a7, 10           # sys_exit syscall number
    ecall               # 调用系统调用