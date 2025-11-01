# Challenge3 异常处理测试教程

## 简介

本教程将指导您如何测试 Challenge3 中实现的异常处理功能，包括非法指令异常和断点异常的处理。

## 测试文件说明

项目中提供了以下测试文件：

- `test_illegal_inst.c` - 测试非法指令异常
- `test_breakpoint.c` - 测试断点异常
- `test_exception.c` - 综合测试两种异常
- `user_test.S` - 汇编程序测试两种异常

## 测试步骤

### 1. 编译内核

```bash
make
```

预期结果：内核成功编译，无错误信息。

### 2. 运行基本功能测试

```bash
make qemu
```

预期结果：系统启动并显示以下信息，每100个时钟周期输出一次"100 ticks"：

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

### 3. 验证异常处理代码

查看内核反汇编文件确认异常处理代码存在：

```bash
grep -A 20 "exception_handler" obj/kernel.asm
```

预期结果：能看到非法指令和断点异常的处理代码。

### 4. 验证预期输出字符串

检查内核中是否包含预期的输出字符串：

```bash
strings bin/kernel | grep -E "(Exception type|Illegal instruction|ebreak caught)"
```

预期结果：
```
Exception type: Illegal instruction
Illegal instruction caught at 0x%08x
Exception type: breakpoint
ebreak caught at 0x%08x
```

### 5. 验证测试文件内容

查看测试文件中的关键指令：

```bash
# 查看汇编测试文件
cat user_test.S

# 查看C语言测试文件
cat test_illegal_inst.c
cat test_breakpoint.c
cat test_exception.c
```

预期结果：
- `user_test.S` 包含 `.word 0x00000000` 和 `ebreak` 指令
- `test_illegal_inst.c` 包含 `.word 0x00000000` 指令
- `test_breakpoint.c` 包含 `ebreak` 指令
- `test_exception.c` 同时包含两种指令

## 预期输出

当系统正确处理异常时，应该能看到如下输出：

```
Exception type: Illegal instruction
Illegal instruction caught at 0xXXXXXXXX

Exception type: breakpoint
ebreak caught at 0xXXXXXXXX
```

其中 `XXXXXXXX` 是具体的地址值。

## 测试完成

完成以上步骤后，您已经成功验证了 Challenge3 的异常处理功能实现。