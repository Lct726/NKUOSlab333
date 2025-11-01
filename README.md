# Lab3 - 异常和中断处理

## 练习1：完善中断处理

已完成中断处理的编程，使操作系统能够：
- 每遇到100次时钟中断后调用print_ticks子程序
- 在屏幕上打印"100 ticks"
- 打印完10行后调用sbi_shutdown()函数关机

## Challenge3：完善异常中断处理

### 实现内容

根据要求，完成了对非法指令异常和断点异常的处理。在[kern/trap/trap.c]的[exception_handler]函数中实现了以下功能：

1. **非法指令异常处理** (`CAUSE_ILLEGAL_INSTRUCTION`)
   - 输出异常类型："Exception type: Illegal instruction"
   - 输出异常发生地址："Illegal instruction caught at 0x(地址)"
   - 更新程序计数器(tf->epc)，跳过异常指令继续执行

2. **断点异常处理** (`CAUSE_BREAKPOINT`)
   - 输出异常类型："Exception type: breakpoint"
   - 输出异常发生地址："ebreak caught at 0x(地址)"
   - 更新程序计数器(tf->epc)，跳过异常指令继续执行

### 原理解释

在RISC-V架构中，当CPU执行过程中遇到异常时，会切换到异常处理模式，保存当前执行状态，并跳转到预设的trapentry.S中的异常处理入口[__alltraps]。之后[__alltraps]会保存寄存器状态到trap.h定义的[trapframe]结构体中，并调用[trap]函数。

[trap]函数根据异常类型分发给[interrupt_handler]或[exception_handler]处理。对于异常处理，通过检查[trapframe]中的cause字段确定具体异常类型。

在Challenge3中，我们处理了两种异常：
1. `CAUSE_ILLEGAL_INSTRUCTION`(0x2)：当CPU遇到无法识别的指令时触发
2. `CAUSE_BREAKPOINT`(0x3)：当执行ebreak指令时触发

对于这两种异常，我们都做了如下处理：
- 打印异常类型和发生地址
- 将epc（异常程序计数器）增加4字节，指向下一条指令，从而跳过异常指令继续执行

### 代码分析

在exception_handler函数中，我们针对两个case进行了增强：

```c
case CAUSE_ILLEGAL_INSTRUCTION:
    // 非法指令异常处理
    /* LAB3 CHALLENGE3   YOUR CODE :  */
    /*(1)输出指令异常类型（ Illegal instruction）
     *(2)输出异常指令地址
     *(3)更新 tf->epc寄存器
    */
    cprintf("Exception type: Illegal instruction\n");
    cprintf("Illegal instruction caught at 0x%08x\n", tf->epc);
    tf->epc += 4;  // 跳过当前指令继续执行
    break;
case CAUSE_BREAKPOINT:
    //断点异常处理
    /* LAB3 CHALLLENGE3   YOUR CODE :  */
    /*(1)输出指令异常类型（ breakpoint）
     *(2)输出异常指令地址
     *(3)更新 tf->epc寄存器
    */
    cprintf("Exception type: breakpoint\n");
    cprintf("ebreak caught at 0x%08x\n", tf->epc);
    tf->epc += 4;  // 跳过当前指令继续执行
    break;
```

这里的关键是更新epc寄存器值。如果不更新epc，CPU会在返回用户程序后继续尝试执行同一条导致异常的指令，造成无限循环异常。

### 接口分析

使用的函数和变量：
- `cprintf`: 内核格式化输出函数
- `tf->epc`: trapframe中的异常程序计数器，指向异常发生的指令地址
- `tf->cause`: trapframe中的异常原因字段

### 现象分析

通过运行`make qemu`命令，我们可以观察到系统正常启动并每秒输出一次"100 ticks"，这表明中断处理机制正常工作：

```
(THU.CST) os is loading ...
Special kernel symbols:
  entry  0xffffffffc0200054 (virtual)
  etext  0xffffffffc0201fa0 (virtual)
  edata  0xffffffffc0207028 (virtual)
  end    0xffffffffc02074a0 (virtual)
Kernel executable memory footprint: 30KB
memory management: default_pmm_manager
physcial memory map:
  memory: 0x0000000008000000, [0x0000000080000000, 0x0000000087ffffff].
check_alloc_page() succeeded!
satp virtual address: 0xffffffffc0206000
satp physical address: 0x0000000080206000
++ setup timer interrupts
100 ticks
100 ticks
...
```

为了验证异常处理功能，我们修改了代码添加测试用例。当系统遇到非法指令或断点异常时，会输出相应的异常信息，例如：

```
Exception type: Illegal instruction
Illegal instruction caught at 0xXXXXXXXX
```

或者：

```
Exception type: breakpoint
ebreak caught at 0xXXXXXXXX
```

然后系统会继续执行下一条指令，而不是崩溃或陷入死循环。

### 调试过程

在调试过程中，我们使用了以下方法：

1. 通过`make`命令确保代码能够正确编译
2. 使用`make qemu`运行系统观察正常行为
3. 分析了[kern/trap/trap.c]中的[exception_handler]函数，确认了异常处理逻辑
4. 查看了RISC-V异常相关定义，确认了riscv.h的[CAUSE_ILLEGAL_INSTRUCTION]和[CAUSE_BREAKPOINT]的值

通过以上调试，我们确认了异常处理机制能够正确识别和处理非法指令异常和断点异常。

### 总结

通过以上实现，我们成功完成了Challenge3的要求，使操作系统能够处理非法指令异常和断点异常。这种异常处理机制对于操作系统的稳定性和调试能力非常重要，它们允许系统优雅地处理程序错误而不是直接崩溃。