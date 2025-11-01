
bin/kernel:     file format elf64-littleriscv


Disassembly of section .text:

ffffffffc0200000 <kern_entry>:
    .globl kern_entry
kern_entry:
    # a0: hartid
    # a1: dtb physical address
    # save hartid and dtb address
    la t0, boot_hartid
ffffffffc0200000:	00007297          	auipc	t0,0x7
ffffffffc0200004:	00028293          	mv	t0,t0
    sd a0, 0(t0)
ffffffffc0200008:	00a2b023          	sd	a0,0(t0) # ffffffffc0207000 <boot_hartid>
    la t0, boot_dtb
ffffffffc020000c:	00007297          	auipc	t0,0x7
ffffffffc0200010:	ffc28293          	addi	t0,t0,-4 # ffffffffc0207008 <boot_dtb>
    sd a1, 0(t0)
ffffffffc0200014:	00b2b023          	sd	a1,0(t0)

    # t0 := 三级页表的虚拟地址
    lui     t0, %hi(boot_page_table_sv39)
ffffffffc0200018:	c02062b7          	lui	t0,0xc0206
    # t1 := 0xffffffff40000000 即虚实映射偏移量
    li      t1, 0xffffffffc0000000 - 0x80000000
ffffffffc020001c:	ffd0031b          	addiw	t1,zero,-3
ffffffffc0200020:	037a                	slli	t1,t1,0x1e
    # t0 减去虚实映射偏移量 0xffffffff40000000，变为三级页表的物理地址
    sub     t0, t0, t1
ffffffffc0200022:	406282b3          	sub	t0,t0,t1
    # t0 >>= 12，变为三级页表的物理页号
    srli    t0, t0, 12
ffffffffc0200026:	00c2d293          	srli	t0,t0,0xc

    # t1 := 8 << 60，设置 satp 的 MODE 字段为 Sv39
    li      t1, 8 << 60
ffffffffc020002a:	fff0031b          	addiw	t1,zero,-1
ffffffffc020002e:	137e                	slli	t1,t1,0x3f
    # 将刚才计算出的预设三级页表物理页号附加到 satp 中
    or      t0, t0, t1
ffffffffc0200030:	0062e2b3          	or	t0,t0,t1
    # 将算出的 t0(即新的MODE|页表基址物理页号) 覆盖到 satp 中
    csrw    satp, t0
ffffffffc0200034:	18029073          	csrw	satp,t0
    # 使用 sfence.vma 指令刷新 TLB
    sfence.vma
ffffffffc0200038:	12000073          	sfence.vma
    # 从此，我们给内核搭建出了一个完美的虚拟内存空间！
    #nop # 可能映射的位置有些bug。。插入一个nop
    
    # 我们在虚拟内存空间中：随意将 sp 设置为虚拟地址！
    lui sp, %hi(bootstacktop)
ffffffffc020003c:	c0206137          	lui	sp,0xc0206

    # 我们在虚拟内存空间中：随意跳转到虚拟地址！
    # 1. 使用临时寄存器 t1 计算栈顶的精确地址
    lui t1, %hi(bootstacktop)
ffffffffc0200040:	c0206337          	lui	t1,0xc0206
    addi t1, t1, %lo(bootstacktop)
ffffffffc0200044:	00030313          	mv	t1,t1
    # 2. 将精确地址一次性地、安全地传给 sp
    mv sp, t1
ffffffffc0200048:	811a                	mv	sp,t1
    # 现在栈指针已经完美设置，可以安全地调用任何C函数了
    # 然后跳转到 kern_init (不再返回)
    lui t0, %hi(kern_init)
ffffffffc020004a:	c02002b7          	lui	t0,0xc0200
    addi t0, t0, %lo(kern_init)
ffffffffc020004e:	05428293          	addi	t0,t0,84 # ffffffffc0200054 <kern_init>
    jr t0
ffffffffc0200052:	8282                	jr	t0

ffffffffc0200054 <kern_init>:
void test_exceptions(void);

int kern_init(void) {
    extern char edata[], end[];
    // 先清零 BSS，再读取并保存 DTB 的内存信息，避免被清零覆盖（为了解释变化 正式上传时我觉得应该删去这句话）
    memset(edata, 0, end - edata);
ffffffffc0200054:	00007517          	auipc	a0,0x7
ffffffffc0200058:	fd450513          	addi	a0,a0,-44 # ffffffffc0207028 <free_area>
ffffffffc020005c:	00007617          	auipc	a2,0x7
ffffffffc0200060:	44460613          	addi	a2,a2,1092 # ffffffffc02074a0 <end>
int kern_init(void) {
ffffffffc0200064:	1141                	addi	sp,sp,-16
    memset(edata, 0, end - edata);
ffffffffc0200066:	8e09                	sub	a2,a2,a0
ffffffffc0200068:	4581                	li	a1,0
int kern_init(void) {
ffffffffc020006a:	e406                	sd	ra,8(sp)
    memset(edata, 0, end - edata);
ffffffffc020006c:	759010ef          	jal	ra,ffffffffc0201fc4 <memset>
    dtb_init();
ffffffffc0200070:	412000ef          	jal	ra,ffffffffc0200482 <dtb_init>
    cons_init();  // init the console
ffffffffc0200074:	400000ef          	jal	ra,ffffffffc0200474 <cons_init>
    const char *message = "(THU.CST) os is loading ...\0";
    //cprintf("%s\n\n", message);
    cputs(message);
ffffffffc0200078:	00002517          	auipc	a0,0x2
ffffffffc020007c:	f6050513          	addi	a0,a0,-160 # ffffffffc0201fd8 <etext+0x2>
ffffffffc0200080:	094000ef          	jal	ra,ffffffffc0200114 <cputs>

    print_kerninfo();
ffffffffc0200084:	0e0000ef          	jal	ra,ffffffffc0200164 <print_kerninfo>

    // grade_backtrace();
    idt_init();  // init interrupt descriptor table
ffffffffc0200088:	7b6000ef          	jal	ra,ffffffffc020083e <idt_init>

    pmm_init();  // init physical memory management
ffffffffc020008c:	78a010ef          	jal	ra,ffffffffc0201816 <pmm_init>

    idt_init();  // init interrupt descriptor table
ffffffffc0200090:	7ae000ef          	jal	ra,ffffffffc020083e <idt_init>

    clock_init();   // init clock interrupt
ffffffffc0200094:	39e000ef          	jal	ra,ffffffffc0200432 <clock_init>
    intr_enable();  // enable irq interrupt
ffffffffc0200098:	79a000ef          	jal	ra,ffffffffc0200832 <intr_enable>

    // 添加测试异常处理的代码
    test_exceptions();
ffffffffc020009c:	15b010ef          	jal	ra,ffffffffc02019f6 <test_exceptions>
    
    /* do nothing */
    while (1)
ffffffffc02000a0:	a001                	j	ffffffffc02000a0 <kern_init+0x4c>

ffffffffc02000a2 <cputch>:
/* *
 * cputch - writes a single character @c to stdout, and it will
 * increace the value of counter pointed by @cnt.
 * */
static void
cputch(int c, int *cnt) {
ffffffffc02000a2:	1141                	addi	sp,sp,-16
ffffffffc02000a4:	e022                	sd	s0,0(sp)
ffffffffc02000a6:	e406                	sd	ra,8(sp)
ffffffffc02000a8:	842e                	mv	s0,a1
    cons_putc(c);
ffffffffc02000aa:	3cc000ef          	jal	ra,ffffffffc0200476 <cons_putc>
    (*cnt) ++;
ffffffffc02000ae:	401c                	lw	a5,0(s0)
}
ffffffffc02000b0:	60a2                	ld	ra,8(sp)
    (*cnt) ++;
ffffffffc02000b2:	2785                	addiw	a5,a5,1
ffffffffc02000b4:	c01c                	sw	a5,0(s0)
}
ffffffffc02000b6:	6402                	ld	s0,0(sp)
ffffffffc02000b8:	0141                	addi	sp,sp,16
ffffffffc02000ba:	8082                	ret

ffffffffc02000bc <vcprintf>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want cprintf() instead.
 * */
int
vcprintf(const char *fmt, va_list ap) {
ffffffffc02000bc:	1101                	addi	sp,sp,-32
ffffffffc02000be:	862a                	mv	a2,a0
ffffffffc02000c0:	86ae                	mv	a3,a1
    int cnt = 0;
    vprintfmt((void*)cputch, &cnt, fmt, ap);
ffffffffc02000c2:	00000517          	auipc	a0,0x0
ffffffffc02000c6:	fe050513          	addi	a0,a0,-32 # ffffffffc02000a2 <cputch>
ffffffffc02000ca:	006c                	addi	a1,sp,12
vcprintf(const char *fmt, va_list ap) {
ffffffffc02000cc:	ec06                	sd	ra,24(sp)
    int cnt = 0;
ffffffffc02000ce:	c602                	sw	zero,12(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
ffffffffc02000d0:	1c5010ef          	jal	ra,ffffffffc0201a94 <vprintfmt>
    return cnt;
}
ffffffffc02000d4:	60e2                	ld	ra,24(sp)
ffffffffc02000d6:	4532                	lw	a0,12(sp)
ffffffffc02000d8:	6105                	addi	sp,sp,32
ffffffffc02000da:	8082                	ret

ffffffffc02000dc <cprintf>:
 *
 * The return value is the number of characters which would be
 * written to stdout.
 * */
int
cprintf(const char *fmt, ...) {
ffffffffc02000dc:	711d                	addi	sp,sp,-96
    va_list ap;
    int cnt;
    va_start(ap, fmt);
ffffffffc02000de:	02810313          	addi	t1,sp,40 # ffffffffc0206028 <boot_page_table_sv39+0x28>
cprintf(const char *fmt, ...) {
ffffffffc02000e2:	8e2a                	mv	t3,a0
ffffffffc02000e4:	f42e                	sd	a1,40(sp)
ffffffffc02000e6:	f832                	sd	a2,48(sp)
ffffffffc02000e8:	fc36                	sd	a3,56(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
ffffffffc02000ea:	00000517          	auipc	a0,0x0
ffffffffc02000ee:	fb850513          	addi	a0,a0,-72 # ffffffffc02000a2 <cputch>
ffffffffc02000f2:	004c                	addi	a1,sp,4
ffffffffc02000f4:	869a                	mv	a3,t1
ffffffffc02000f6:	8672                	mv	a2,t3
cprintf(const char *fmt, ...) {
ffffffffc02000f8:	ec06                	sd	ra,24(sp)
ffffffffc02000fa:	e0ba                	sd	a4,64(sp)
ffffffffc02000fc:	e4be                	sd	a5,72(sp)
ffffffffc02000fe:	e8c2                	sd	a6,80(sp)
ffffffffc0200100:	ecc6                	sd	a7,88(sp)
    va_start(ap, fmt);
ffffffffc0200102:	e41a                	sd	t1,8(sp)
    int cnt = 0;
ffffffffc0200104:	c202                	sw	zero,4(sp)
    vprintfmt((void*)cputch, &cnt, fmt, ap);
ffffffffc0200106:	18f010ef          	jal	ra,ffffffffc0201a94 <vprintfmt>
    cnt = vcprintf(fmt, ap);
    va_end(ap);
    return cnt;
}
ffffffffc020010a:	60e2                	ld	ra,24(sp)
ffffffffc020010c:	4512                	lw	a0,4(sp)
ffffffffc020010e:	6125                	addi	sp,sp,96
ffffffffc0200110:	8082                	ret

ffffffffc0200112 <cputchar>:

/* cputchar - writes a single character to stdout */
void
cputchar(int c) {
    cons_putc(c);
ffffffffc0200112:	a695                	j	ffffffffc0200476 <cons_putc>

ffffffffc0200114 <cputs>:
/* *
 * cputs- writes the string pointed by @str to stdout and
 * appends a newline character.
 * */
int
cputs(const char *str) {
ffffffffc0200114:	1101                	addi	sp,sp,-32
ffffffffc0200116:	e822                	sd	s0,16(sp)
ffffffffc0200118:	ec06                	sd	ra,24(sp)
ffffffffc020011a:	e426                	sd	s1,8(sp)
ffffffffc020011c:	842a                	mv	s0,a0
    int cnt = 0;
    char c;
    while ((c = *str ++) != '\0') {
ffffffffc020011e:	00054503          	lbu	a0,0(a0)
ffffffffc0200122:	c51d                	beqz	a0,ffffffffc0200150 <cputs+0x3c>
ffffffffc0200124:	0405                	addi	s0,s0,1
ffffffffc0200126:	4485                	li	s1,1
ffffffffc0200128:	9c81                	subw	s1,s1,s0
    cons_putc(c);
ffffffffc020012a:	34c000ef          	jal	ra,ffffffffc0200476 <cons_putc>
    while ((c = *str ++) != '\0') {
ffffffffc020012e:	00044503          	lbu	a0,0(s0)
ffffffffc0200132:	008487bb          	addw	a5,s1,s0
ffffffffc0200136:	0405                	addi	s0,s0,1
ffffffffc0200138:	f96d                	bnez	a0,ffffffffc020012a <cputs+0x16>
    (*cnt) ++;
ffffffffc020013a:	0017841b          	addiw	s0,a5,1
    cons_putc(c);
ffffffffc020013e:	4529                	li	a0,10
ffffffffc0200140:	336000ef          	jal	ra,ffffffffc0200476 <cons_putc>
        cputch(c, &cnt);
    }
    cputch('\n', &cnt);
    return cnt;
}
ffffffffc0200144:	60e2                	ld	ra,24(sp)
ffffffffc0200146:	8522                	mv	a0,s0
ffffffffc0200148:	6442                	ld	s0,16(sp)
ffffffffc020014a:	64a2                	ld	s1,8(sp)
ffffffffc020014c:	6105                	addi	sp,sp,32
ffffffffc020014e:	8082                	ret
    while ((c = *str ++) != '\0') {
ffffffffc0200150:	4405                	li	s0,1
ffffffffc0200152:	b7f5                	j	ffffffffc020013e <cputs+0x2a>

ffffffffc0200154 <getchar>:

/* getchar - reads a single non-zero character from stdin */
int
getchar(void) {
ffffffffc0200154:	1141                	addi	sp,sp,-16
ffffffffc0200156:	e406                	sd	ra,8(sp)
    int c;
    while ((c = cons_getc()) == 0)
ffffffffc0200158:	326000ef          	jal	ra,ffffffffc020047e <cons_getc>
ffffffffc020015c:	dd75                	beqz	a0,ffffffffc0200158 <getchar+0x4>
        /* do nothing */;
    return c;
}
ffffffffc020015e:	60a2                	ld	ra,8(sp)
ffffffffc0200160:	0141                	addi	sp,sp,16
ffffffffc0200162:	8082                	ret

ffffffffc0200164 <print_kerninfo>:
/* *
 * print_kerninfo - print the information about kernel, including the location
 * of kernel entry, the start addresses of data and text segements, the start
 * address of free memory and how many memory that kernel has used.
 * */
void print_kerninfo(void) {
ffffffffc0200164:	1141                	addi	sp,sp,-16
    extern char etext[], edata[], end[], kern_init[];
    cprintf("Special kernel symbols:\n");
ffffffffc0200166:	00002517          	auipc	a0,0x2
ffffffffc020016a:	e9250513          	addi	a0,a0,-366 # ffffffffc0201ff8 <etext+0x22>
void print_kerninfo(void) {
ffffffffc020016e:	e406                	sd	ra,8(sp)
    cprintf("Special kernel symbols:\n");
ffffffffc0200170:	f6dff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  entry  0x%016lx (virtual)\n", kern_init);
ffffffffc0200174:	00000597          	auipc	a1,0x0
ffffffffc0200178:	ee058593          	addi	a1,a1,-288 # ffffffffc0200054 <kern_init>
ffffffffc020017c:	00002517          	auipc	a0,0x2
ffffffffc0200180:	e9c50513          	addi	a0,a0,-356 # ffffffffc0202018 <etext+0x42>
ffffffffc0200184:	f59ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  etext  0x%016lx (virtual)\n", etext);
ffffffffc0200188:	00002597          	auipc	a1,0x2
ffffffffc020018c:	e4e58593          	addi	a1,a1,-434 # ffffffffc0201fd6 <etext>
ffffffffc0200190:	00002517          	auipc	a0,0x2
ffffffffc0200194:	ea850513          	addi	a0,a0,-344 # ffffffffc0202038 <etext+0x62>
ffffffffc0200198:	f45ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  edata  0x%016lx (virtual)\n", edata);
ffffffffc020019c:	00007597          	auipc	a1,0x7
ffffffffc02001a0:	e8c58593          	addi	a1,a1,-372 # ffffffffc0207028 <free_area>
ffffffffc02001a4:	00002517          	auipc	a0,0x2
ffffffffc02001a8:	eb450513          	addi	a0,a0,-332 # ffffffffc0202058 <etext+0x82>
ffffffffc02001ac:	f31ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  end    0x%016lx (virtual)\n", end);
ffffffffc02001b0:	00007597          	auipc	a1,0x7
ffffffffc02001b4:	2f058593          	addi	a1,a1,752 # ffffffffc02074a0 <end>
ffffffffc02001b8:	00002517          	auipc	a0,0x2
ffffffffc02001bc:	ec050513          	addi	a0,a0,-320 # ffffffffc0202078 <etext+0xa2>
ffffffffc02001c0:	f1dff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("Kernel executable memory footprint: %dKB\n",
            (end - kern_init + 1023) / 1024);
ffffffffc02001c4:	00007597          	auipc	a1,0x7
ffffffffc02001c8:	6db58593          	addi	a1,a1,1755 # ffffffffc020789f <end+0x3ff>
ffffffffc02001cc:	00000797          	auipc	a5,0x0
ffffffffc02001d0:	e8878793          	addi	a5,a5,-376 # ffffffffc0200054 <kern_init>
ffffffffc02001d4:	40f587b3          	sub	a5,a1,a5
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc02001d8:	43f7d593          	srai	a1,a5,0x3f
}
ffffffffc02001dc:	60a2                	ld	ra,8(sp)
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc02001de:	3ff5f593          	andi	a1,a1,1023
ffffffffc02001e2:	95be                	add	a1,a1,a5
ffffffffc02001e4:	85a9                	srai	a1,a1,0xa
ffffffffc02001e6:	00002517          	auipc	a0,0x2
ffffffffc02001ea:	eb250513          	addi	a0,a0,-334 # ffffffffc0202098 <etext+0xc2>
}
ffffffffc02001ee:	0141                	addi	sp,sp,16
    cprintf("Kernel executable memory footprint: %dKB\n",
ffffffffc02001f0:	b5f5                	j	ffffffffc02000dc <cprintf>

ffffffffc02001f2 <print_stackframe>:
 * Note that, the length of ebp-chain is limited. In boot/bootasm.S, before
 * jumping
 * to the kernel entry, the value of ebp has been set to zero, that's the
 * boundary.
 * */
void print_stackframe(void) {
ffffffffc02001f2:	1141                	addi	sp,sp,-16
    panic("Not Implemented!");
ffffffffc02001f4:	00002617          	auipc	a2,0x2
ffffffffc02001f8:	ed460613          	addi	a2,a2,-300 # ffffffffc02020c8 <etext+0xf2>
ffffffffc02001fc:	04d00593          	li	a1,77
ffffffffc0200200:	00002517          	auipc	a0,0x2
ffffffffc0200204:	ee050513          	addi	a0,a0,-288 # ffffffffc02020e0 <etext+0x10a>
void print_stackframe(void) {
ffffffffc0200208:	e406                	sd	ra,8(sp)
    panic("Not Implemented!");
ffffffffc020020a:	1cc000ef          	jal	ra,ffffffffc02003d6 <__panic>

ffffffffc020020e <mon_help>:
    }
}

/* mon_help - print the information about mon_* functions */
int
mon_help(int argc, char **argv, struct trapframe *tf) {
ffffffffc020020e:	1141                	addi	sp,sp,-16
    int i;
    for (i = 0; i < NCOMMANDS; i ++) {
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc0200210:	00002617          	auipc	a2,0x2
ffffffffc0200214:	ee860613          	addi	a2,a2,-280 # ffffffffc02020f8 <etext+0x122>
ffffffffc0200218:	00002597          	auipc	a1,0x2
ffffffffc020021c:	f0058593          	addi	a1,a1,-256 # ffffffffc0202118 <etext+0x142>
ffffffffc0200220:	00002517          	auipc	a0,0x2
ffffffffc0200224:	f0050513          	addi	a0,a0,-256 # ffffffffc0202120 <etext+0x14a>
mon_help(int argc, char **argv, struct trapframe *tf) {
ffffffffc0200228:	e406                	sd	ra,8(sp)
        cprintf("%s - %s\n", commands[i].name, commands[i].desc);
ffffffffc020022a:	eb3ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
ffffffffc020022e:	00002617          	auipc	a2,0x2
ffffffffc0200232:	f0260613          	addi	a2,a2,-254 # ffffffffc0202130 <etext+0x15a>
ffffffffc0200236:	00002597          	auipc	a1,0x2
ffffffffc020023a:	f2258593          	addi	a1,a1,-222 # ffffffffc0202158 <etext+0x182>
ffffffffc020023e:	00002517          	auipc	a0,0x2
ffffffffc0200242:	ee250513          	addi	a0,a0,-286 # ffffffffc0202120 <etext+0x14a>
ffffffffc0200246:	e97ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
ffffffffc020024a:	00002617          	auipc	a2,0x2
ffffffffc020024e:	f1e60613          	addi	a2,a2,-226 # ffffffffc0202168 <etext+0x192>
ffffffffc0200252:	00002597          	auipc	a1,0x2
ffffffffc0200256:	f3658593          	addi	a1,a1,-202 # ffffffffc0202188 <etext+0x1b2>
ffffffffc020025a:	00002517          	auipc	a0,0x2
ffffffffc020025e:	ec650513          	addi	a0,a0,-314 # ffffffffc0202120 <etext+0x14a>
ffffffffc0200262:	e7bff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    }
    return 0;
}
ffffffffc0200266:	60a2                	ld	ra,8(sp)
ffffffffc0200268:	4501                	li	a0,0
ffffffffc020026a:	0141                	addi	sp,sp,16
ffffffffc020026c:	8082                	ret

ffffffffc020026e <mon_kerninfo>:
/* *
 * mon_kerninfo - call print_kerninfo in kern/debug/kdebug.c to
 * print the memory occupancy in kernel.
 * */
int
mon_kerninfo(int argc, char **argv, struct trapframe *tf) {
ffffffffc020026e:	1141                	addi	sp,sp,-16
ffffffffc0200270:	e406                	sd	ra,8(sp)
    print_kerninfo();
ffffffffc0200272:	ef3ff0ef          	jal	ra,ffffffffc0200164 <print_kerninfo>
    return 0;
}
ffffffffc0200276:	60a2                	ld	ra,8(sp)
ffffffffc0200278:	4501                	li	a0,0
ffffffffc020027a:	0141                	addi	sp,sp,16
ffffffffc020027c:	8082                	ret

ffffffffc020027e <mon_backtrace>:
/* *
 * mon_backtrace - call print_stackframe in kern/debug/kdebug.c to
 * print a backtrace of the stack.
 * */
int
mon_backtrace(int argc, char **argv, struct trapframe *tf) {
ffffffffc020027e:	1141                	addi	sp,sp,-16
ffffffffc0200280:	e406                	sd	ra,8(sp)
    print_stackframe();
ffffffffc0200282:	f71ff0ef          	jal	ra,ffffffffc02001f2 <print_stackframe>
    return 0;
}
ffffffffc0200286:	60a2                	ld	ra,8(sp)
ffffffffc0200288:	4501                	li	a0,0
ffffffffc020028a:	0141                	addi	sp,sp,16
ffffffffc020028c:	8082                	ret

ffffffffc020028e <kmonitor>:
kmonitor(struct trapframe *tf) {
ffffffffc020028e:	7115                	addi	sp,sp,-224
ffffffffc0200290:	ed5e                	sd	s7,152(sp)
ffffffffc0200292:	8baa                	mv	s7,a0
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc0200294:	00002517          	auipc	a0,0x2
ffffffffc0200298:	f0450513          	addi	a0,a0,-252 # ffffffffc0202198 <etext+0x1c2>
kmonitor(struct trapframe *tf) {
ffffffffc020029c:	ed86                	sd	ra,216(sp)
ffffffffc020029e:	e9a2                	sd	s0,208(sp)
ffffffffc02002a0:	e5a6                	sd	s1,200(sp)
ffffffffc02002a2:	e1ca                	sd	s2,192(sp)
ffffffffc02002a4:	fd4e                	sd	s3,184(sp)
ffffffffc02002a6:	f952                	sd	s4,176(sp)
ffffffffc02002a8:	f556                	sd	s5,168(sp)
ffffffffc02002aa:	f15a                	sd	s6,160(sp)
ffffffffc02002ac:	e962                	sd	s8,144(sp)
ffffffffc02002ae:	e566                	sd	s9,136(sp)
ffffffffc02002b0:	e16a                	sd	s10,128(sp)
    cprintf("Welcome to the kernel debug monitor!!\n");
ffffffffc02002b2:	e2bff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("Type 'help' for a list of commands.\n");
ffffffffc02002b6:	00002517          	auipc	a0,0x2
ffffffffc02002ba:	f0a50513          	addi	a0,a0,-246 # ffffffffc02021c0 <etext+0x1ea>
ffffffffc02002be:	e1fff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    if (tf != NULL) {
ffffffffc02002c2:	000b8563          	beqz	s7,ffffffffc02002cc <kmonitor+0x3e>
        print_trapframe(tf);
ffffffffc02002c6:	855e                	mv	a0,s7
ffffffffc02002c8:	756000ef          	jal	ra,ffffffffc0200a1e <print_trapframe>
ffffffffc02002cc:	00002c17          	auipc	s8,0x2
ffffffffc02002d0:	f64c0c13          	addi	s8,s8,-156 # ffffffffc0202230 <commands>
        if ((buf = readline("K> ")) != NULL) {
ffffffffc02002d4:	00002917          	auipc	s2,0x2
ffffffffc02002d8:	f1490913          	addi	s2,s2,-236 # ffffffffc02021e8 <etext+0x212>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc02002dc:	00002497          	auipc	s1,0x2
ffffffffc02002e0:	f1448493          	addi	s1,s1,-236 # ffffffffc02021f0 <etext+0x21a>
        if (argc == MAXARGS - 1) {
ffffffffc02002e4:	49bd                	li	s3,15
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc02002e6:	00002b17          	auipc	s6,0x2
ffffffffc02002ea:	f12b0b13          	addi	s6,s6,-238 # ffffffffc02021f8 <etext+0x222>
        argv[argc ++] = buf;
ffffffffc02002ee:	00002a17          	auipc	s4,0x2
ffffffffc02002f2:	e2aa0a13          	addi	s4,s4,-470 # ffffffffc0202118 <etext+0x142>
    for (i = 0; i < NCOMMANDS; i ++) {
ffffffffc02002f6:	4a8d                	li	s5,3
        if ((buf = readline("K> ")) != NULL) {
ffffffffc02002f8:	854a                	mv	a0,s2
ffffffffc02002fa:	31d010ef          	jal	ra,ffffffffc0201e16 <readline>
ffffffffc02002fe:	842a                	mv	s0,a0
ffffffffc0200300:	dd65                	beqz	a0,ffffffffc02002f8 <kmonitor+0x6a>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc0200302:	00054583          	lbu	a1,0(a0)
    int argc = 0;
ffffffffc0200306:	4c81                	li	s9,0
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc0200308:	e1bd                	bnez	a1,ffffffffc020036e <kmonitor+0xe0>
    if (argc == 0) {
ffffffffc020030a:	fe0c87e3          	beqz	s9,ffffffffc02002f8 <kmonitor+0x6a>
        if (strcmp(commands[i].name, argv[0]) == 0) {
ffffffffc020030e:	6582                	ld	a1,0(sp)
ffffffffc0200310:	00002d17          	auipc	s10,0x2
ffffffffc0200314:	f20d0d13          	addi	s10,s10,-224 # ffffffffc0202230 <commands>
        argv[argc ++] = buf;
ffffffffc0200318:	8552                	mv	a0,s4
    for (i = 0; i < NCOMMANDS; i ++) {
ffffffffc020031a:	4401                	li	s0,0
ffffffffc020031c:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0) {
ffffffffc020031e:	44d010ef          	jal	ra,ffffffffc0201f6a <strcmp>
ffffffffc0200322:	c919                	beqz	a0,ffffffffc0200338 <kmonitor+0xaa>
    for (i = 0; i < NCOMMANDS; i ++) {
ffffffffc0200324:	2405                	addiw	s0,s0,1
ffffffffc0200326:	0b540063          	beq	s0,s5,ffffffffc02003c6 <kmonitor+0x138>
        if (strcmp(commands[i].name, argv[0]) == 0) {
ffffffffc020032a:	000d3503          	ld	a0,0(s10)
ffffffffc020032e:	6582                	ld	a1,0(sp)
    for (i = 0; i < NCOMMANDS; i ++) {
ffffffffc0200330:	0d61                	addi	s10,s10,24
        if (strcmp(commands[i].name, argv[0]) == 0) {
ffffffffc0200332:	439010ef          	jal	ra,ffffffffc0201f6a <strcmp>
ffffffffc0200336:	f57d                	bnez	a0,ffffffffc0200324 <kmonitor+0x96>
            return commands[i].func(argc - 1, argv + 1, tf);
ffffffffc0200338:	00141793          	slli	a5,s0,0x1
ffffffffc020033c:	97a2                	add	a5,a5,s0
ffffffffc020033e:	078e                	slli	a5,a5,0x3
ffffffffc0200340:	97e2                	add	a5,a5,s8
ffffffffc0200342:	6b9c                	ld	a5,16(a5)
ffffffffc0200344:	865e                	mv	a2,s7
ffffffffc0200346:	002c                	addi	a1,sp,8
ffffffffc0200348:	fffc851b          	addiw	a0,s9,-1
ffffffffc020034c:	9782                	jalr	a5
            if (runcmd(buf, tf) < 0) {
ffffffffc020034e:	fa0555e3          	bgez	a0,ffffffffc02002f8 <kmonitor+0x6a>
}
ffffffffc0200352:	60ee                	ld	ra,216(sp)
ffffffffc0200354:	644e                	ld	s0,208(sp)
ffffffffc0200356:	64ae                	ld	s1,200(sp)
ffffffffc0200358:	690e                	ld	s2,192(sp)
ffffffffc020035a:	79ea                	ld	s3,184(sp)
ffffffffc020035c:	7a4a                	ld	s4,176(sp)
ffffffffc020035e:	7aaa                	ld	s5,168(sp)
ffffffffc0200360:	7b0a                	ld	s6,160(sp)
ffffffffc0200362:	6bea                	ld	s7,152(sp)
ffffffffc0200364:	6c4a                	ld	s8,144(sp)
ffffffffc0200366:	6caa                	ld	s9,136(sp)
ffffffffc0200368:	6d0a                	ld	s10,128(sp)
ffffffffc020036a:	612d                	addi	sp,sp,224
ffffffffc020036c:	8082                	ret
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc020036e:	8526                	mv	a0,s1
ffffffffc0200370:	43f010ef          	jal	ra,ffffffffc0201fae <strchr>
ffffffffc0200374:	c901                	beqz	a0,ffffffffc0200384 <kmonitor+0xf6>
ffffffffc0200376:	00144583          	lbu	a1,1(s0)
            *buf ++ = '\0';
ffffffffc020037a:	00040023          	sb	zero,0(s0)
ffffffffc020037e:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc0200380:	d5c9                	beqz	a1,ffffffffc020030a <kmonitor+0x7c>
ffffffffc0200382:	b7f5                	j	ffffffffc020036e <kmonitor+0xe0>
        if (*buf == '\0') {
ffffffffc0200384:	00044783          	lbu	a5,0(s0)
ffffffffc0200388:	d3c9                	beqz	a5,ffffffffc020030a <kmonitor+0x7c>
        if (argc == MAXARGS - 1) {
ffffffffc020038a:	033c8963          	beq	s9,s3,ffffffffc02003bc <kmonitor+0x12e>
        argv[argc ++] = buf;
ffffffffc020038e:	003c9793          	slli	a5,s9,0x3
ffffffffc0200392:	0118                	addi	a4,sp,128
ffffffffc0200394:	97ba                	add	a5,a5,a4
ffffffffc0200396:	f887b023          	sd	s0,-128(a5)
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL) {
ffffffffc020039a:	00044583          	lbu	a1,0(s0)
        argv[argc ++] = buf;
ffffffffc020039e:	2c85                	addiw	s9,s9,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL) {
ffffffffc02003a0:	e591                	bnez	a1,ffffffffc02003ac <kmonitor+0x11e>
ffffffffc02003a2:	b7b5                	j	ffffffffc020030e <kmonitor+0x80>
ffffffffc02003a4:	00144583          	lbu	a1,1(s0)
            buf ++;
ffffffffc02003a8:	0405                	addi	s0,s0,1
        while (*buf != '\0' && strchr(WHITESPACE, *buf) == NULL) {
ffffffffc02003aa:	d1a5                	beqz	a1,ffffffffc020030a <kmonitor+0x7c>
ffffffffc02003ac:	8526                	mv	a0,s1
ffffffffc02003ae:	401010ef          	jal	ra,ffffffffc0201fae <strchr>
ffffffffc02003b2:	d96d                	beqz	a0,ffffffffc02003a4 <kmonitor+0x116>
        while (*buf != '\0' && strchr(WHITESPACE, *buf) != NULL) {
ffffffffc02003b4:	00044583          	lbu	a1,0(s0)
ffffffffc02003b8:	d9a9                	beqz	a1,ffffffffc020030a <kmonitor+0x7c>
ffffffffc02003ba:	bf55                	j	ffffffffc020036e <kmonitor+0xe0>
            cprintf("Too many arguments (max %d).\n", MAXARGS);
ffffffffc02003bc:	45c1                	li	a1,16
ffffffffc02003be:	855a                	mv	a0,s6
ffffffffc02003c0:	d1dff0ef          	jal	ra,ffffffffc02000dc <cprintf>
ffffffffc02003c4:	b7e9                	j	ffffffffc020038e <kmonitor+0x100>
    cprintf("Unknown command '%s'\n", argv[0]);
ffffffffc02003c6:	6582                	ld	a1,0(sp)
ffffffffc02003c8:	00002517          	auipc	a0,0x2
ffffffffc02003cc:	e5050513          	addi	a0,a0,-432 # ffffffffc0202218 <etext+0x242>
ffffffffc02003d0:	d0dff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    return 0;
ffffffffc02003d4:	b715                	j	ffffffffc02002f8 <kmonitor+0x6a>

ffffffffc02003d6 <__panic>:
 * __panic - __panic is called on unresolvable fatal errors. it prints
 * "panic: 'message'", and then enters the kernel monitor.
 * */
void
__panic(const char *file, int line, const char *fmt, ...) {
    if (is_panic) {
ffffffffc02003d6:	00007317          	auipc	t1,0x7
ffffffffc02003da:	06a30313          	addi	t1,t1,106 # ffffffffc0207440 <is_panic>
ffffffffc02003de:	00032e03          	lw	t3,0(t1)
__panic(const char *file, int line, const char *fmt, ...) {
ffffffffc02003e2:	715d                	addi	sp,sp,-80
ffffffffc02003e4:	ec06                	sd	ra,24(sp)
ffffffffc02003e6:	e822                	sd	s0,16(sp)
ffffffffc02003e8:	f436                	sd	a3,40(sp)
ffffffffc02003ea:	f83a                	sd	a4,48(sp)
ffffffffc02003ec:	fc3e                	sd	a5,56(sp)
ffffffffc02003ee:	e0c2                	sd	a6,64(sp)
ffffffffc02003f0:	e4c6                	sd	a7,72(sp)
    if (is_panic) {
ffffffffc02003f2:	020e1a63          	bnez	t3,ffffffffc0200426 <__panic+0x50>
        goto panic_dead;
    }
    is_panic = 1;
ffffffffc02003f6:	4785                	li	a5,1
ffffffffc02003f8:	00f32023          	sw	a5,0(t1)

    // print the 'message'
    va_list ap;
    va_start(ap, fmt);
ffffffffc02003fc:	8432                	mv	s0,a2
ffffffffc02003fe:	103c                	addi	a5,sp,40
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc0200400:	862e                	mv	a2,a1
ffffffffc0200402:	85aa                	mv	a1,a0
ffffffffc0200404:	00002517          	auipc	a0,0x2
ffffffffc0200408:	e7450513          	addi	a0,a0,-396 # ffffffffc0202278 <commands+0x48>
    va_start(ap, fmt);
ffffffffc020040c:	e43e                	sd	a5,8(sp)
    cprintf("kernel panic at %s:%d:\n    ", file, line);
ffffffffc020040e:	ccfff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    vcprintf(fmt, ap);
ffffffffc0200412:	65a2                	ld	a1,8(sp)
ffffffffc0200414:	8522                	mv	a0,s0
ffffffffc0200416:	ca7ff0ef          	jal	ra,ffffffffc02000bc <vcprintf>
    cprintf("\n");
ffffffffc020041a:	00003517          	auipc	a0,0x3
ffffffffc020041e:	a7650513          	addi	a0,a0,-1418 # ffffffffc0202e90 <default_pmm_manager+0x1a8>
ffffffffc0200422:	cbbff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    va_end(ap);

panic_dead:
    intr_disable();
ffffffffc0200426:	412000ef          	jal	ra,ffffffffc0200838 <intr_disable>
    while (1) {
        kmonitor(NULL);
ffffffffc020042a:	4501                	li	a0,0
ffffffffc020042c:	e63ff0ef          	jal	ra,ffffffffc020028e <kmonitor>
    while (1) {
ffffffffc0200430:	bfed                	j	ffffffffc020042a <__panic+0x54>

ffffffffc0200432 <clock_init>:

/* *
 * clock_init - initialize 8253 clock to interrupt 100 times per second,
 * and then enable IRQ_TIMER.
 * */
void clock_init(void) {
ffffffffc0200432:	1141                	addi	sp,sp,-16
ffffffffc0200434:	e406                	sd	ra,8(sp)
    // enable timer interrupt in sie
    set_csr(sie, MIP_STIP);
ffffffffc0200436:	02000793          	li	a5,32
ffffffffc020043a:	1047a7f3          	csrrs	a5,sie,a5
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc020043e:	c0102573          	rdtime	a0
    ticks = 0;

    cprintf("++ setup timer interrupts\n");
}

void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc0200442:	67e1                	lui	a5,0x18
ffffffffc0200444:	6a078793          	addi	a5,a5,1696 # 186a0 <kern_entry-0xffffffffc01e7960>
ffffffffc0200448:	953e                	add	a0,a0,a5
ffffffffc020044a:	29b010ef          	jal	ra,ffffffffc0201ee4 <sbi_set_timer>
}
ffffffffc020044e:	60a2                	ld	ra,8(sp)
    ticks = 0;
ffffffffc0200450:	00007797          	auipc	a5,0x7
ffffffffc0200454:	fe07bc23          	sd	zero,-8(a5) # ffffffffc0207448 <ticks>
    cprintf("++ setup timer interrupts\n");
ffffffffc0200458:	00002517          	auipc	a0,0x2
ffffffffc020045c:	e4050513          	addi	a0,a0,-448 # ffffffffc0202298 <commands+0x68>
}
ffffffffc0200460:	0141                	addi	sp,sp,16
    cprintf("++ setup timer interrupts\n");
ffffffffc0200462:	b9ad                	j	ffffffffc02000dc <cprintf>

ffffffffc0200464 <clock_set_next_event>:
    __asm__ __volatile__("rdtime %0" : "=r"(n));
ffffffffc0200464:	c0102573          	rdtime	a0
void clock_set_next_event(void) { sbi_set_timer(get_cycles() + timebase); }
ffffffffc0200468:	67e1                	lui	a5,0x18
ffffffffc020046a:	6a078793          	addi	a5,a5,1696 # 186a0 <kern_entry-0xffffffffc01e7960>
ffffffffc020046e:	953e                	add	a0,a0,a5
ffffffffc0200470:	2750106f          	j	ffffffffc0201ee4 <sbi_set_timer>

ffffffffc0200474 <cons_init>:

/* serial_intr - try to feed input characters from serial port */
void serial_intr(void) {}

/* cons_init - initializes the console devices */
void cons_init(void) {}
ffffffffc0200474:	8082                	ret

ffffffffc0200476 <cons_putc>:

/* cons_putc - print a single character @c to console devices */
void cons_putc(int c) { sbi_console_putchar((unsigned char)c); }
ffffffffc0200476:	0ff57513          	zext.b	a0,a0
ffffffffc020047a:	2510106f          	j	ffffffffc0201eca <sbi_console_putchar>

ffffffffc020047e <cons_getc>:
 * cons_getc - return the next input character from console,
 * or 0 if none waiting.
 * */
int cons_getc(void) {
    int c = 0;
    c = sbi_console_getchar();
ffffffffc020047e:	2810106f          	j	ffffffffc0201efe <sbi_console_getchar>

ffffffffc0200482 <dtb_init>:

// 保存解析出的系统物理内存信息
static uint64_t memory_base = 0;
static uint64_t memory_size = 0;

void dtb_init(void) {
ffffffffc0200482:	7119                	addi	sp,sp,-128
    cprintf("DTB Init\n");
ffffffffc0200484:	00002517          	auipc	a0,0x2
ffffffffc0200488:	e3450513          	addi	a0,a0,-460 # ffffffffc02022b8 <commands+0x88>
void dtb_init(void) {
ffffffffc020048c:	fc86                	sd	ra,120(sp)
ffffffffc020048e:	f8a2                	sd	s0,112(sp)
ffffffffc0200490:	e8d2                	sd	s4,80(sp)
ffffffffc0200492:	f4a6                	sd	s1,104(sp)
ffffffffc0200494:	f0ca                	sd	s2,96(sp)
ffffffffc0200496:	ecce                	sd	s3,88(sp)
ffffffffc0200498:	e4d6                	sd	s5,72(sp)
ffffffffc020049a:	e0da                	sd	s6,64(sp)
ffffffffc020049c:	fc5e                	sd	s7,56(sp)
ffffffffc020049e:	f862                	sd	s8,48(sp)
ffffffffc02004a0:	f466                	sd	s9,40(sp)
ffffffffc02004a2:	f06a                	sd	s10,32(sp)
ffffffffc02004a4:	ec6e                	sd	s11,24(sp)
    cprintf("DTB Init\n");
ffffffffc02004a6:	c37ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("HartID: %ld\n", boot_hartid);
ffffffffc02004aa:	00007597          	auipc	a1,0x7
ffffffffc02004ae:	b565b583          	ld	a1,-1194(a1) # ffffffffc0207000 <boot_hartid>
ffffffffc02004b2:	00002517          	auipc	a0,0x2
ffffffffc02004b6:	e1650513          	addi	a0,a0,-490 # ffffffffc02022c8 <commands+0x98>
ffffffffc02004ba:	c23ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("DTB Address: 0x%lx\n", boot_dtb);
ffffffffc02004be:	00007417          	auipc	s0,0x7
ffffffffc02004c2:	b4a40413          	addi	s0,s0,-1206 # ffffffffc0207008 <boot_dtb>
ffffffffc02004c6:	600c                	ld	a1,0(s0)
ffffffffc02004c8:	00002517          	auipc	a0,0x2
ffffffffc02004cc:	e1050513          	addi	a0,a0,-496 # ffffffffc02022d8 <commands+0xa8>
ffffffffc02004d0:	c0dff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    
    if (boot_dtb == 0) {
ffffffffc02004d4:	00043a03          	ld	s4,0(s0)
        cprintf("Error: DTB address is null\n");
ffffffffc02004d8:	00002517          	auipc	a0,0x2
ffffffffc02004dc:	e1850513          	addi	a0,a0,-488 # ffffffffc02022f0 <commands+0xc0>
    if (boot_dtb == 0) {
ffffffffc02004e0:	120a0463          	beqz	s4,ffffffffc0200608 <dtb_init+0x186>
        return;
    }
    
    // 转换为虚拟地址
    uintptr_t dtb_vaddr = boot_dtb + PHYSICAL_MEMORY_OFFSET;
ffffffffc02004e4:	57f5                	li	a5,-3
ffffffffc02004e6:	07fa                	slli	a5,a5,0x1e
ffffffffc02004e8:	00fa0733          	add	a4,s4,a5
    const struct fdt_header *header = (const struct fdt_header *)dtb_vaddr;
    
    // 验证DTB
    uint32_t magic = fdt32_to_cpu(header->magic);
ffffffffc02004ec:	431c                	lw	a5,0(a4)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02004ee:	00ff0637          	lui	a2,0xff0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02004f2:	6b41                	lui	s6,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02004f4:	0087d59b          	srliw	a1,a5,0x8
ffffffffc02004f8:	0187969b          	slliw	a3,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02004fc:	0187d51b          	srliw	a0,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200500:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200504:	0107d79b          	srliw	a5,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200508:	8df1                	and	a1,a1,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020050a:	8ec9                	or	a3,a3,a0
ffffffffc020050c:	0087979b          	slliw	a5,a5,0x8
ffffffffc0200510:	1b7d                	addi	s6,s6,-1
ffffffffc0200512:	0167f7b3          	and	a5,a5,s6
ffffffffc0200516:	8dd5                	or	a1,a1,a3
ffffffffc0200518:	8ddd                	or	a1,a1,a5
    if (magic != 0xd00dfeed) {
ffffffffc020051a:	d00e07b7          	lui	a5,0xd00e0
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020051e:	2581                	sext.w	a1,a1
    if (magic != 0xd00dfeed) {
ffffffffc0200520:	eed78793          	addi	a5,a5,-275 # ffffffffd00dfeed <end+0xfed8a4d>
ffffffffc0200524:	10f59163          	bne	a1,a5,ffffffffc0200626 <dtb_init+0x1a4>
        return;
    }
    
    // 提取内存信息
    uint64_t mem_base, mem_size;
    if (extract_memory_info(dtb_vaddr, header, &mem_base, &mem_size) == 0) {
ffffffffc0200528:	471c                	lw	a5,8(a4)
ffffffffc020052a:	4754                	lw	a3,12(a4)
    int in_memory_node = 0;
ffffffffc020052c:	4c81                	li	s9,0
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020052e:	0087d59b          	srliw	a1,a5,0x8
ffffffffc0200532:	0086d51b          	srliw	a0,a3,0x8
ffffffffc0200536:	0186941b          	slliw	s0,a3,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020053a:	0186d89b          	srliw	a7,a3,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020053e:	01879a1b          	slliw	s4,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200542:	0187d81b          	srliw	a6,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200546:	0105151b          	slliw	a0,a0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020054a:	0106d69b          	srliw	a3,a3,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020054e:	0105959b          	slliw	a1,a1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200552:	0107d79b          	srliw	a5,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200556:	8d71                	and	a0,a0,a2
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200558:	01146433          	or	s0,s0,a7
ffffffffc020055c:	0086969b          	slliw	a3,a3,0x8
ffffffffc0200560:	010a6a33          	or	s4,s4,a6
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200564:	8e6d                	and	a2,a2,a1
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200566:	0087979b          	slliw	a5,a5,0x8
ffffffffc020056a:	8c49                	or	s0,s0,a0
ffffffffc020056c:	0166f6b3          	and	a3,a3,s6
ffffffffc0200570:	00ca6a33          	or	s4,s4,a2
ffffffffc0200574:	0167f7b3          	and	a5,a5,s6
ffffffffc0200578:	8c55                	or	s0,s0,a3
ffffffffc020057a:	00fa6a33          	or	s4,s4,a5
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc020057e:	1402                	slli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc0200580:	1a02                	slli	s4,s4,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc0200582:	9001                	srli	s0,s0,0x20
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc0200584:	020a5a13          	srli	s4,s4,0x20
    const char *strings_base = (const char *)(dtb_vaddr + strings_offset);
ffffffffc0200588:	943a                	add	s0,s0,a4
    const uint32_t *struct_ptr = (const uint32_t *)(dtb_vaddr + struct_offset);
ffffffffc020058a:	9a3a                	add	s4,s4,a4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020058c:	00ff0c37          	lui	s8,0xff0
        switch (token) {
ffffffffc0200590:	4b8d                	li	s7,3
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc0200592:	00002917          	auipc	s2,0x2
ffffffffc0200596:	dae90913          	addi	s2,s2,-594 # ffffffffc0202340 <commands+0x110>
ffffffffc020059a:	49bd                	li	s3,15
        switch (token) {
ffffffffc020059c:	4d91                	li	s11,4
ffffffffc020059e:	4d05                	li	s10,1
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc02005a0:	00002497          	auipc	s1,0x2
ffffffffc02005a4:	d9848493          	addi	s1,s1,-616 # ffffffffc0202338 <commands+0x108>
        uint32_t token = fdt32_to_cpu(*struct_ptr++);
ffffffffc02005a8:	000a2703          	lw	a4,0(s4)
ffffffffc02005ac:	004a0a93          	addi	s5,s4,4
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02005b0:	0087569b          	srliw	a3,a4,0x8
ffffffffc02005b4:	0187179b          	slliw	a5,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02005b8:	0187561b          	srliw	a2,a4,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02005bc:	0106969b          	slliw	a3,a3,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02005c0:	0107571b          	srliw	a4,a4,0x10
ffffffffc02005c4:	8fd1                	or	a5,a5,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02005c6:	0186f6b3          	and	a3,a3,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02005ca:	0087171b          	slliw	a4,a4,0x8
ffffffffc02005ce:	8fd5                	or	a5,a5,a3
ffffffffc02005d0:	00eb7733          	and	a4,s6,a4
ffffffffc02005d4:	8fd9                	or	a5,a5,a4
ffffffffc02005d6:	2781                	sext.w	a5,a5
        switch (token) {
ffffffffc02005d8:	09778c63          	beq	a5,s7,ffffffffc0200670 <dtb_init+0x1ee>
ffffffffc02005dc:	00fbea63          	bltu	s7,a5,ffffffffc02005f0 <dtb_init+0x16e>
ffffffffc02005e0:	07a78663          	beq	a5,s10,ffffffffc020064c <dtb_init+0x1ca>
ffffffffc02005e4:	4709                	li	a4,2
ffffffffc02005e6:	00e79763          	bne	a5,a4,ffffffffc02005f4 <dtb_init+0x172>
ffffffffc02005ea:	4c81                	li	s9,0
ffffffffc02005ec:	8a56                	mv	s4,s5
ffffffffc02005ee:	bf6d                	j	ffffffffc02005a8 <dtb_init+0x126>
ffffffffc02005f0:	ffb78ee3          	beq	a5,s11,ffffffffc02005ec <dtb_init+0x16a>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
        // 保存到全局变量，供 PMM 查询
        memory_base = mem_base;
        memory_size = mem_size;
    } else {
        cprintf("Warning: Could not extract memory info from DTB\n");
ffffffffc02005f4:	00002517          	auipc	a0,0x2
ffffffffc02005f8:	dc450513          	addi	a0,a0,-572 # ffffffffc02023b8 <commands+0x188>
ffffffffc02005fc:	ae1ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    }
    cprintf("DTB init completed\n");
ffffffffc0200600:	00002517          	auipc	a0,0x2
ffffffffc0200604:	df050513          	addi	a0,a0,-528 # ffffffffc02023f0 <commands+0x1c0>
}
ffffffffc0200608:	7446                	ld	s0,112(sp)
ffffffffc020060a:	70e6                	ld	ra,120(sp)
ffffffffc020060c:	74a6                	ld	s1,104(sp)
ffffffffc020060e:	7906                	ld	s2,96(sp)
ffffffffc0200610:	69e6                	ld	s3,88(sp)
ffffffffc0200612:	6a46                	ld	s4,80(sp)
ffffffffc0200614:	6aa6                	ld	s5,72(sp)
ffffffffc0200616:	6b06                	ld	s6,64(sp)
ffffffffc0200618:	7be2                	ld	s7,56(sp)
ffffffffc020061a:	7c42                	ld	s8,48(sp)
ffffffffc020061c:	7ca2                	ld	s9,40(sp)
ffffffffc020061e:	7d02                	ld	s10,32(sp)
ffffffffc0200620:	6de2                	ld	s11,24(sp)
ffffffffc0200622:	6109                	addi	sp,sp,128
    cprintf("DTB init completed\n");
ffffffffc0200624:	bc65                	j	ffffffffc02000dc <cprintf>
}
ffffffffc0200626:	7446                	ld	s0,112(sp)
ffffffffc0200628:	70e6                	ld	ra,120(sp)
ffffffffc020062a:	74a6                	ld	s1,104(sp)
ffffffffc020062c:	7906                	ld	s2,96(sp)
ffffffffc020062e:	69e6                	ld	s3,88(sp)
ffffffffc0200630:	6a46                	ld	s4,80(sp)
ffffffffc0200632:	6aa6                	ld	s5,72(sp)
ffffffffc0200634:	6b06                	ld	s6,64(sp)
ffffffffc0200636:	7be2                	ld	s7,56(sp)
ffffffffc0200638:	7c42                	ld	s8,48(sp)
ffffffffc020063a:	7ca2                	ld	s9,40(sp)
ffffffffc020063c:	7d02                	ld	s10,32(sp)
ffffffffc020063e:	6de2                	ld	s11,24(sp)
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc0200640:	00002517          	auipc	a0,0x2
ffffffffc0200644:	cd050513          	addi	a0,a0,-816 # ffffffffc0202310 <commands+0xe0>
}
ffffffffc0200648:	6109                	addi	sp,sp,128
        cprintf("Error: Invalid DTB magic number: 0x%x\n", magic);
ffffffffc020064a:	bc49                	j	ffffffffc02000dc <cprintf>
                int name_len = strlen(name);
ffffffffc020064c:	8556                	mv	a0,s5
ffffffffc020064e:	0e7010ef          	jal	ra,ffffffffc0201f34 <strlen>
ffffffffc0200652:	8a2a                	mv	s4,a0
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc0200654:	4619                	li	a2,6
ffffffffc0200656:	85a6                	mv	a1,s1
ffffffffc0200658:	8556                	mv	a0,s5
                int name_len = strlen(name);
ffffffffc020065a:	2a01                	sext.w	s4,s4
                if (strncmp(name, "memory", 6) == 0) {
ffffffffc020065c:	12d010ef          	jal	ra,ffffffffc0201f88 <strncmp>
ffffffffc0200660:	e111                	bnez	a0,ffffffffc0200664 <dtb_init+0x1e2>
                    in_memory_node = 1;
ffffffffc0200662:	4c85                	li	s9,1
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + name_len + 4) & ~3);
ffffffffc0200664:	0a91                	addi	s5,s5,4
ffffffffc0200666:	9ad2                	add	s5,s5,s4
ffffffffc0200668:	ffcafa93          	andi	s5,s5,-4
        switch (token) {
ffffffffc020066c:	8a56                	mv	s4,s5
ffffffffc020066e:	bf2d                	j	ffffffffc02005a8 <dtb_init+0x126>
                uint32_t prop_len = fdt32_to_cpu(*struct_ptr++);
ffffffffc0200670:	004a2783          	lw	a5,4(s4)
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc0200674:	00ca0693          	addi	a3,s4,12
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200678:	0087d71b          	srliw	a4,a5,0x8
ffffffffc020067c:	01879a9b          	slliw	s5,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200680:	0187d61b          	srliw	a2,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200684:	0107171b          	slliw	a4,a4,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200688:	0107d79b          	srliw	a5,a5,0x10
ffffffffc020068c:	00caeab3          	or	s5,s5,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200690:	01877733          	and	a4,a4,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200694:	0087979b          	slliw	a5,a5,0x8
ffffffffc0200698:	00eaeab3          	or	s5,s5,a4
ffffffffc020069c:	00fb77b3          	and	a5,s6,a5
ffffffffc02006a0:	00faeab3          	or	s5,s5,a5
ffffffffc02006a4:	2a81                	sext.w	s5,s5
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02006a6:	000c9c63          	bnez	s9,ffffffffc02006be <dtb_init+0x23c>
                struct_ptr = (const uint32_t *)(((uintptr_t)struct_ptr + prop_len + 3) & ~3);
ffffffffc02006aa:	1a82                	slli	s5,s5,0x20
ffffffffc02006ac:	00368793          	addi	a5,a3,3
ffffffffc02006b0:	020ada93          	srli	s5,s5,0x20
ffffffffc02006b4:	9abe                	add	s5,s5,a5
ffffffffc02006b6:	ffcafa93          	andi	s5,s5,-4
        switch (token) {
ffffffffc02006ba:	8a56                	mv	s4,s5
ffffffffc02006bc:	b5f5                	j	ffffffffc02005a8 <dtb_init+0x126>
                uint32_t prop_nameoff = fdt32_to_cpu(*struct_ptr++);
ffffffffc02006be:	008a2783          	lw	a5,8(s4)
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02006c2:	85ca                	mv	a1,s2
ffffffffc02006c4:	e436                	sd	a3,8(sp)
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006c6:	0087d51b          	srliw	a0,a5,0x8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006ca:	0187d61b          	srliw	a2,a5,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006ce:	0187971b          	slliw	a4,a5,0x18
ffffffffc02006d2:	0105151b          	slliw	a0,a0,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006d6:	0107d79b          	srliw	a5,a5,0x10
ffffffffc02006da:	8f51                	or	a4,a4,a2
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc02006dc:	01857533          	and	a0,a0,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc02006e0:	0087979b          	slliw	a5,a5,0x8
ffffffffc02006e4:	8d59                	or	a0,a0,a4
ffffffffc02006e6:	00fb77b3          	and	a5,s6,a5
ffffffffc02006ea:	8d5d                	or	a0,a0,a5
                const char *prop_name = strings_base + prop_nameoff;
ffffffffc02006ec:	1502                	slli	a0,a0,0x20
ffffffffc02006ee:	9101                	srli	a0,a0,0x20
                if (in_memory_node && strcmp(prop_name, "reg") == 0 && prop_len >= 16) {
ffffffffc02006f0:	9522                	add	a0,a0,s0
ffffffffc02006f2:	079010ef          	jal	ra,ffffffffc0201f6a <strcmp>
ffffffffc02006f6:	66a2                	ld	a3,8(sp)
ffffffffc02006f8:	f94d                	bnez	a0,ffffffffc02006aa <dtb_init+0x228>
ffffffffc02006fa:	fb59f8e3          	bgeu	s3,s5,ffffffffc02006aa <dtb_init+0x228>
                    *mem_base = fdt64_to_cpu(reg_data[0]);
ffffffffc02006fe:	00ca3783          	ld	a5,12(s4)
                    *mem_size = fdt64_to_cpu(reg_data[1]);
ffffffffc0200702:	014a3703          	ld	a4,20(s4)
        cprintf("Physical Memory from DTB:\n");
ffffffffc0200706:	00002517          	auipc	a0,0x2
ffffffffc020070a:	c4250513          	addi	a0,a0,-958 # ffffffffc0202348 <commands+0x118>
           fdt32_to_cpu(x >> 32);
ffffffffc020070e:	4207d613          	srai	a2,a5,0x20
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200712:	0087d31b          	srliw	t1,a5,0x8
           fdt32_to_cpu(x >> 32);
ffffffffc0200716:	42075593          	srai	a1,a4,0x20
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020071a:	0187de1b          	srliw	t3,a5,0x18
ffffffffc020071e:	0186581b          	srliw	a6,a2,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200722:	0187941b          	slliw	s0,a5,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200726:	0107d89b          	srliw	a7,a5,0x10
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020072a:	0187d693          	srli	a3,a5,0x18
ffffffffc020072e:	01861f1b          	slliw	t5,a2,0x18
ffffffffc0200732:	0087579b          	srliw	a5,a4,0x8
ffffffffc0200736:	0103131b          	slliw	t1,t1,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020073a:	0106561b          	srliw	a2,a2,0x10
ffffffffc020073e:	010f6f33          	or	t5,t5,a6
ffffffffc0200742:	0187529b          	srliw	t0,a4,0x18
ffffffffc0200746:	0185df9b          	srliw	t6,a1,0x18
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020074a:	01837333          	and	t1,t1,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020074e:	01c46433          	or	s0,s0,t3
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200752:	0186f6b3          	and	a3,a3,s8
ffffffffc0200756:	01859e1b          	slliw	t3,a1,0x18
ffffffffc020075a:	01871e9b          	slliw	t4,a4,0x18
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020075e:	0107581b          	srliw	a6,a4,0x10
ffffffffc0200762:	0086161b          	slliw	a2,a2,0x8
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200766:	8361                	srli	a4,a4,0x18
ffffffffc0200768:	0107979b          	slliw	a5,a5,0x10
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc020076c:	0105d59b          	srliw	a1,a1,0x10
ffffffffc0200770:	01e6e6b3          	or	a3,a3,t5
ffffffffc0200774:	00cb7633          	and	a2,s6,a2
ffffffffc0200778:	0088181b          	slliw	a6,a6,0x8
ffffffffc020077c:	0085959b          	slliw	a1,a1,0x8
ffffffffc0200780:	00646433          	or	s0,s0,t1
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc0200784:	0187f7b3          	and	a5,a5,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200788:	01fe6333          	or	t1,t3,t6
    return ((x & 0xff) << 24) | (((x >> 8) & 0xff) << 16) | 
ffffffffc020078c:	01877c33          	and	s8,a4,s8
           (((x >> 16) & 0xff) << 8) | ((x >> 24) & 0xff);
ffffffffc0200790:	0088989b          	slliw	a7,a7,0x8
ffffffffc0200794:	011b78b3          	and	a7,s6,a7
ffffffffc0200798:	005eeeb3          	or	t4,t4,t0
ffffffffc020079c:	00c6e733          	or	a4,a3,a2
ffffffffc02007a0:	006c6c33          	or	s8,s8,t1
ffffffffc02007a4:	010b76b3          	and	a3,s6,a6
ffffffffc02007a8:	00bb7b33          	and	s6,s6,a1
ffffffffc02007ac:	01d7e7b3          	or	a5,a5,t4
ffffffffc02007b0:	016c6b33          	or	s6,s8,s6
ffffffffc02007b4:	01146433          	or	s0,s0,a7
ffffffffc02007b8:	8fd5                	or	a5,a5,a3
           fdt32_to_cpu(x >> 32);
ffffffffc02007ba:	1702                	slli	a4,a4,0x20
ffffffffc02007bc:	1b02                	slli	s6,s6,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02007be:	1782                	slli	a5,a5,0x20
           fdt32_to_cpu(x >> 32);
ffffffffc02007c0:	9301                	srli	a4,a4,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02007c2:	1402                	slli	s0,s0,0x20
           fdt32_to_cpu(x >> 32);
ffffffffc02007c4:	020b5b13          	srli	s6,s6,0x20
    return ((uint64_t)fdt32_to_cpu(x & 0xffffffff) << 32) | 
ffffffffc02007c8:	0167eb33          	or	s6,a5,s6
ffffffffc02007cc:	8c59                	or	s0,s0,a4
        cprintf("Physical Memory from DTB:\n");
ffffffffc02007ce:	90fff0ef          	jal	ra,ffffffffc02000dc <cprintf>
        cprintf("  Base: 0x%016lx\n", mem_base);
ffffffffc02007d2:	85a2                	mv	a1,s0
ffffffffc02007d4:	00002517          	auipc	a0,0x2
ffffffffc02007d8:	b9450513          	addi	a0,a0,-1132 # ffffffffc0202368 <commands+0x138>
ffffffffc02007dc:	901ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
        cprintf("  Size: 0x%016lx (%ld MB)\n", mem_size, mem_size / (1024 * 1024));
ffffffffc02007e0:	014b5613          	srli	a2,s6,0x14
ffffffffc02007e4:	85da                	mv	a1,s6
ffffffffc02007e6:	00002517          	auipc	a0,0x2
ffffffffc02007ea:	b9a50513          	addi	a0,a0,-1126 # ffffffffc0202380 <commands+0x150>
ffffffffc02007ee:	8efff0ef          	jal	ra,ffffffffc02000dc <cprintf>
        cprintf("  End:  0x%016lx\n", mem_base + mem_size - 1);
ffffffffc02007f2:	008b05b3          	add	a1,s6,s0
ffffffffc02007f6:	15fd                	addi	a1,a1,-1
ffffffffc02007f8:	00002517          	auipc	a0,0x2
ffffffffc02007fc:	ba850513          	addi	a0,a0,-1112 # ffffffffc02023a0 <commands+0x170>
ffffffffc0200800:	8ddff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("DTB init completed\n");
ffffffffc0200804:	00002517          	auipc	a0,0x2
ffffffffc0200808:	bec50513          	addi	a0,a0,-1044 # ffffffffc02023f0 <commands+0x1c0>
        memory_base = mem_base;
ffffffffc020080c:	00007797          	auipc	a5,0x7
ffffffffc0200810:	c487b223          	sd	s0,-956(a5) # ffffffffc0207450 <memory_base>
        memory_size = mem_size;
ffffffffc0200814:	00007797          	auipc	a5,0x7
ffffffffc0200818:	c567b223          	sd	s6,-956(a5) # ffffffffc0207458 <memory_size>
    cprintf("DTB init completed\n");
ffffffffc020081c:	b3f5                	j	ffffffffc0200608 <dtb_init+0x186>

ffffffffc020081e <get_memory_base>:

uint64_t get_memory_base(void) {
    return memory_base;
}
ffffffffc020081e:	00007517          	auipc	a0,0x7
ffffffffc0200822:	c3253503          	ld	a0,-974(a0) # ffffffffc0207450 <memory_base>
ffffffffc0200826:	8082                	ret

ffffffffc0200828 <get_memory_size>:

uint64_t get_memory_size(void) {
    return memory_size;
}
ffffffffc0200828:	00007517          	auipc	a0,0x7
ffffffffc020082c:	c3053503          	ld	a0,-976(a0) # ffffffffc0207458 <memory_size>
ffffffffc0200830:	8082                	ret

ffffffffc0200832 <intr_enable>:
#include <intr.h>
#include <riscv.h>

/* intr_enable - enable irq interrupt */
void intr_enable(void) { set_csr(sstatus, SSTATUS_SIE); }
ffffffffc0200832:	100167f3          	csrrsi	a5,sstatus,2
ffffffffc0200836:	8082                	ret

ffffffffc0200838 <intr_disable>:

/* intr_disable - disable irq interrupt */
void intr_disable(void) { clear_csr(sstatus, SSTATUS_SIE); }
ffffffffc0200838:	100177f3          	csrrci	a5,sstatus,2
ffffffffc020083c:	8082                	ret

ffffffffc020083e <idt_init>:
     */

    extern void __alltraps(void);
    /* Set sup0 scratch register to 0, indicating to exception vector
       that we are presently executing in the kernel */
    write_csr(sscratch, 0);
ffffffffc020083e:	14005073          	csrwi	sscratch,0
    /* Set the exception vector address */
    write_csr(stvec, &__alltraps);
ffffffffc0200842:	00000797          	auipc	a5,0x0
ffffffffc0200846:	38e78793          	addi	a5,a5,910 # ffffffffc0200bd0 <__alltraps>
ffffffffc020084a:	10579073          	csrw	stvec,a5
}
ffffffffc020084e:	8082                	ret

ffffffffc0200850 <print_regs>:
    cprintf("  badvaddr 0x%08x\n", tf->badvaddr);
    cprintf("  cause    0x%08x\n", tf->cause);
}

void print_regs(struct pushregs *gpr) {
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc0200850:	610c                	ld	a1,0(a0)
void print_regs(struct pushregs *gpr) {
ffffffffc0200852:	1141                	addi	sp,sp,-16
ffffffffc0200854:	e022                	sd	s0,0(sp)
ffffffffc0200856:	842a                	mv	s0,a0
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc0200858:	00002517          	auipc	a0,0x2
ffffffffc020085c:	bb050513          	addi	a0,a0,-1104 # ffffffffc0202408 <commands+0x1d8>
void print_regs(struct pushregs *gpr) {
ffffffffc0200860:	e406                	sd	ra,8(sp)
    cprintf("  zero     0x%08x\n", gpr->zero);
ffffffffc0200862:	87bff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  ra       0x%08x\n", gpr->ra);
ffffffffc0200866:	640c                	ld	a1,8(s0)
ffffffffc0200868:	00002517          	auipc	a0,0x2
ffffffffc020086c:	bb850513          	addi	a0,a0,-1096 # ffffffffc0202420 <commands+0x1f0>
ffffffffc0200870:	86dff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  sp       0x%08x\n", gpr->sp);
ffffffffc0200874:	680c                	ld	a1,16(s0)
ffffffffc0200876:	00002517          	auipc	a0,0x2
ffffffffc020087a:	bc250513          	addi	a0,a0,-1086 # ffffffffc0202438 <commands+0x208>
ffffffffc020087e:	85fff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  gp       0x%08x\n", gpr->gp);
ffffffffc0200882:	6c0c                	ld	a1,24(s0)
ffffffffc0200884:	00002517          	auipc	a0,0x2
ffffffffc0200888:	bcc50513          	addi	a0,a0,-1076 # ffffffffc0202450 <commands+0x220>
ffffffffc020088c:	851ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  tp       0x%08x\n", gpr->tp);
ffffffffc0200890:	700c                	ld	a1,32(s0)
ffffffffc0200892:	00002517          	auipc	a0,0x2
ffffffffc0200896:	bd650513          	addi	a0,a0,-1066 # ffffffffc0202468 <commands+0x238>
ffffffffc020089a:	843ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  t0       0x%08x\n", gpr->t0);
ffffffffc020089e:	740c                	ld	a1,40(s0)
ffffffffc02008a0:	00002517          	auipc	a0,0x2
ffffffffc02008a4:	be050513          	addi	a0,a0,-1056 # ffffffffc0202480 <commands+0x250>
ffffffffc02008a8:	835ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  t1       0x%08x\n", gpr->t1);
ffffffffc02008ac:	780c                	ld	a1,48(s0)
ffffffffc02008ae:	00002517          	auipc	a0,0x2
ffffffffc02008b2:	bea50513          	addi	a0,a0,-1046 # ffffffffc0202498 <commands+0x268>
ffffffffc02008b6:	827ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  t2       0x%08x\n", gpr->t2);
ffffffffc02008ba:	7c0c                	ld	a1,56(s0)
ffffffffc02008bc:	00002517          	auipc	a0,0x2
ffffffffc02008c0:	bf450513          	addi	a0,a0,-1036 # ffffffffc02024b0 <commands+0x280>
ffffffffc02008c4:	819ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  s0       0x%08x\n", gpr->s0);
ffffffffc02008c8:	602c                	ld	a1,64(s0)
ffffffffc02008ca:	00002517          	auipc	a0,0x2
ffffffffc02008ce:	bfe50513          	addi	a0,a0,-1026 # ffffffffc02024c8 <commands+0x298>
ffffffffc02008d2:	80bff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  s1       0x%08x\n", gpr->s1);
ffffffffc02008d6:	642c                	ld	a1,72(s0)
ffffffffc02008d8:	00002517          	auipc	a0,0x2
ffffffffc02008dc:	c0850513          	addi	a0,a0,-1016 # ffffffffc02024e0 <commands+0x2b0>
ffffffffc02008e0:	ffcff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  a0       0x%08x\n", gpr->a0);
ffffffffc02008e4:	682c                	ld	a1,80(s0)
ffffffffc02008e6:	00002517          	auipc	a0,0x2
ffffffffc02008ea:	c1250513          	addi	a0,a0,-1006 # ffffffffc02024f8 <commands+0x2c8>
ffffffffc02008ee:	feeff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  a1       0x%08x\n", gpr->a1);
ffffffffc02008f2:	6c2c                	ld	a1,88(s0)
ffffffffc02008f4:	00002517          	auipc	a0,0x2
ffffffffc02008f8:	c1c50513          	addi	a0,a0,-996 # ffffffffc0202510 <commands+0x2e0>
ffffffffc02008fc:	fe0ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  a2       0x%08x\n", gpr->a2);
ffffffffc0200900:	702c                	ld	a1,96(s0)
ffffffffc0200902:	00002517          	auipc	a0,0x2
ffffffffc0200906:	c2650513          	addi	a0,a0,-986 # ffffffffc0202528 <commands+0x2f8>
ffffffffc020090a:	fd2ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  a3       0x%08x\n", gpr->a3);
ffffffffc020090e:	742c                	ld	a1,104(s0)
ffffffffc0200910:	00002517          	auipc	a0,0x2
ffffffffc0200914:	c3050513          	addi	a0,a0,-976 # ffffffffc0202540 <commands+0x310>
ffffffffc0200918:	fc4ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  a4       0x%08x\n", gpr->a4);
ffffffffc020091c:	782c                	ld	a1,112(s0)
ffffffffc020091e:	00002517          	auipc	a0,0x2
ffffffffc0200922:	c3a50513          	addi	a0,a0,-966 # ffffffffc0202558 <commands+0x328>
ffffffffc0200926:	fb6ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  a5       0x%08x\n", gpr->a5);
ffffffffc020092a:	7c2c                	ld	a1,120(s0)
ffffffffc020092c:	00002517          	auipc	a0,0x2
ffffffffc0200930:	c4450513          	addi	a0,a0,-956 # ffffffffc0202570 <commands+0x340>
ffffffffc0200934:	fa8ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  a6       0x%08x\n", gpr->a6);
ffffffffc0200938:	604c                	ld	a1,128(s0)
ffffffffc020093a:	00002517          	auipc	a0,0x2
ffffffffc020093e:	c4e50513          	addi	a0,a0,-946 # ffffffffc0202588 <commands+0x358>
ffffffffc0200942:	f9aff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  a7       0x%08x\n", gpr->a7);
ffffffffc0200946:	644c                	ld	a1,136(s0)
ffffffffc0200948:	00002517          	auipc	a0,0x2
ffffffffc020094c:	c5850513          	addi	a0,a0,-936 # ffffffffc02025a0 <commands+0x370>
ffffffffc0200950:	f8cff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  s2       0x%08x\n", gpr->s2);
ffffffffc0200954:	684c                	ld	a1,144(s0)
ffffffffc0200956:	00002517          	auipc	a0,0x2
ffffffffc020095a:	c6250513          	addi	a0,a0,-926 # ffffffffc02025b8 <commands+0x388>
ffffffffc020095e:	f7eff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  s3       0x%08x\n", gpr->s3);
ffffffffc0200962:	6c4c                	ld	a1,152(s0)
ffffffffc0200964:	00002517          	auipc	a0,0x2
ffffffffc0200968:	c6c50513          	addi	a0,a0,-916 # ffffffffc02025d0 <commands+0x3a0>
ffffffffc020096c:	f70ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  s4       0x%08x\n", gpr->s4);
ffffffffc0200970:	704c                	ld	a1,160(s0)
ffffffffc0200972:	00002517          	auipc	a0,0x2
ffffffffc0200976:	c7650513          	addi	a0,a0,-906 # ffffffffc02025e8 <commands+0x3b8>
ffffffffc020097a:	f62ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  s5       0x%08x\n", gpr->s5);
ffffffffc020097e:	744c                	ld	a1,168(s0)
ffffffffc0200980:	00002517          	auipc	a0,0x2
ffffffffc0200984:	c8050513          	addi	a0,a0,-896 # ffffffffc0202600 <commands+0x3d0>
ffffffffc0200988:	f54ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  s6       0x%08x\n", gpr->s6);
ffffffffc020098c:	784c                	ld	a1,176(s0)
ffffffffc020098e:	00002517          	auipc	a0,0x2
ffffffffc0200992:	c8a50513          	addi	a0,a0,-886 # ffffffffc0202618 <commands+0x3e8>
ffffffffc0200996:	f46ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  s7       0x%08x\n", gpr->s7);
ffffffffc020099a:	7c4c                	ld	a1,184(s0)
ffffffffc020099c:	00002517          	auipc	a0,0x2
ffffffffc02009a0:	c9450513          	addi	a0,a0,-876 # ffffffffc0202630 <commands+0x400>
ffffffffc02009a4:	f38ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  s8       0x%08x\n", gpr->s8);
ffffffffc02009a8:	606c                	ld	a1,192(s0)
ffffffffc02009aa:	00002517          	auipc	a0,0x2
ffffffffc02009ae:	c9e50513          	addi	a0,a0,-866 # ffffffffc0202648 <commands+0x418>
ffffffffc02009b2:	f2aff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  s9       0x%08x\n", gpr->s9);
ffffffffc02009b6:	646c                	ld	a1,200(s0)
ffffffffc02009b8:	00002517          	auipc	a0,0x2
ffffffffc02009bc:	ca850513          	addi	a0,a0,-856 # ffffffffc0202660 <commands+0x430>
ffffffffc02009c0:	f1cff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  s10      0x%08x\n", gpr->s10);
ffffffffc02009c4:	686c                	ld	a1,208(s0)
ffffffffc02009c6:	00002517          	auipc	a0,0x2
ffffffffc02009ca:	cb250513          	addi	a0,a0,-846 # ffffffffc0202678 <commands+0x448>
ffffffffc02009ce:	f0eff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  s11      0x%08x\n", gpr->s11);
ffffffffc02009d2:	6c6c                	ld	a1,216(s0)
ffffffffc02009d4:	00002517          	auipc	a0,0x2
ffffffffc02009d8:	cbc50513          	addi	a0,a0,-836 # ffffffffc0202690 <commands+0x460>
ffffffffc02009dc:	f00ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  t3       0x%08x\n", gpr->t3);
ffffffffc02009e0:	706c                	ld	a1,224(s0)
ffffffffc02009e2:	00002517          	auipc	a0,0x2
ffffffffc02009e6:	cc650513          	addi	a0,a0,-826 # ffffffffc02026a8 <commands+0x478>
ffffffffc02009ea:	ef2ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  t4       0x%08x\n", gpr->t4);
ffffffffc02009ee:	746c                	ld	a1,232(s0)
ffffffffc02009f0:	00002517          	auipc	a0,0x2
ffffffffc02009f4:	cd050513          	addi	a0,a0,-816 # ffffffffc02026c0 <commands+0x490>
ffffffffc02009f8:	ee4ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  t5       0x%08x\n", gpr->t5);
ffffffffc02009fc:	786c                	ld	a1,240(s0)
ffffffffc02009fe:	00002517          	auipc	a0,0x2
ffffffffc0200a02:	cda50513          	addi	a0,a0,-806 # ffffffffc02026d8 <commands+0x4a8>
ffffffffc0200a06:	ed6ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200a0a:	7c6c                	ld	a1,248(s0)
}
ffffffffc0200a0c:	6402                	ld	s0,0(sp)
ffffffffc0200a0e:	60a2                	ld	ra,8(sp)
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200a10:	00002517          	auipc	a0,0x2
ffffffffc0200a14:	ce050513          	addi	a0,a0,-800 # ffffffffc02026f0 <commands+0x4c0>
}
ffffffffc0200a18:	0141                	addi	sp,sp,16
    cprintf("  t6       0x%08x\n", gpr->t6);
ffffffffc0200a1a:	ec2ff06f          	j	ffffffffc02000dc <cprintf>

ffffffffc0200a1e <print_trapframe>:
void print_trapframe(struct trapframe *tf) {
ffffffffc0200a1e:	1141                	addi	sp,sp,-16
ffffffffc0200a20:	e022                	sd	s0,0(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200a22:	85aa                	mv	a1,a0
void print_trapframe(struct trapframe *tf) {
ffffffffc0200a24:	842a                	mv	s0,a0
    cprintf("trapframe at %p\n", tf);
ffffffffc0200a26:	00002517          	auipc	a0,0x2
ffffffffc0200a2a:	ce250513          	addi	a0,a0,-798 # ffffffffc0202708 <commands+0x4d8>
void print_trapframe(struct trapframe *tf) {
ffffffffc0200a2e:	e406                	sd	ra,8(sp)
    cprintf("trapframe at %p\n", tf);
ffffffffc0200a30:	eacff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    print_regs(&tf->gpr);
ffffffffc0200a34:	8522                	mv	a0,s0
ffffffffc0200a36:	e1bff0ef          	jal	ra,ffffffffc0200850 <print_regs>
    cprintf("  status   0x%08x\n", tf->status);
ffffffffc0200a3a:	10043583          	ld	a1,256(s0)
ffffffffc0200a3e:	00002517          	auipc	a0,0x2
ffffffffc0200a42:	ce250513          	addi	a0,a0,-798 # ffffffffc0202720 <commands+0x4f0>
ffffffffc0200a46:	e96ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  epc      0x%08x\n", tf->epc);
ffffffffc0200a4a:	10843583          	ld	a1,264(s0)
ffffffffc0200a4e:	00002517          	auipc	a0,0x2
ffffffffc0200a52:	cea50513          	addi	a0,a0,-790 # ffffffffc0202738 <commands+0x508>
ffffffffc0200a56:	e86ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  badvaddr 0x%08x\n", tf->badvaddr);
ffffffffc0200a5a:	11043583          	ld	a1,272(s0)
ffffffffc0200a5e:	00002517          	auipc	a0,0x2
ffffffffc0200a62:	cf250513          	addi	a0,a0,-782 # ffffffffc0202750 <commands+0x520>
ffffffffc0200a66:	e76ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200a6a:	11843583          	ld	a1,280(s0)
}
ffffffffc0200a6e:	6402                	ld	s0,0(sp)
ffffffffc0200a70:	60a2                	ld	ra,8(sp)
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200a72:	00002517          	auipc	a0,0x2
ffffffffc0200a76:	cf650513          	addi	a0,a0,-778 # ffffffffc0202768 <commands+0x538>
}
ffffffffc0200a7a:	0141                	addi	sp,sp,16
    cprintf("  cause    0x%08x\n", tf->cause);
ffffffffc0200a7c:	e60ff06f          	j	ffffffffc02000dc <cprintf>

ffffffffc0200a80 <interrupt_handler>:

void interrupt_handler(struct trapframe *tf) {
    intptr_t cause = (tf->cause << 1) >> 1;
ffffffffc0200a80:	11853783          	ld	a5,280(a0)
ffffffffc0200a84:	472d                	li	a4,11
ffffffffc0200a86:	0786                	slli	a5,a5,0x1
ffffffffc0200a88:	8385                	srli	a5,a5,0x1
ffffffffc0200a8a:	08f76363          	bltu	a4,a5,ffffffffc0200b10 <interrupt_handler+0x90>
ffffffffc0200a8e:	00002717          	auipc	a4,0x2
ffffffffc0200a92:	dba70713          	addi	a4,a4,-582 # ffffffffc0202848 <commands+0x618>
ffffffffc0200a96:	078a                	slli	a5,a5,0x2
ffffffffc0200a98:	97ba                	add	a5,a5,a4
ffffffffc0200a9a:	439c                	lw	a5,0(a5)
ffffffffc0200a9c:	97ba                	add	a5,a5,a4
ffffffffc0200a9e:	8782                	jr	a5
            break;
        case IRQ_H_SOFT:
            cprintf("Hypervisor software interrupt\n");
            break;
        case IRQ_M_SOFT:
            cprintf("Machine software interrupt\n");
ffffffffc0200aa0:	00002517          	auipc	a0,0x2
ffffffffc0200aa4:	d4050513          	addi	a0,a0,-704 # ffffffffc02027e0 <commands+0x5b0>
ffffffffc0200aa8:	e34ff06f          	j	ffffffffc02000dc <cprintf>
            cprintf("Hypervisor software interrupt\n");
ffffffffc0200aac:	00002517          	auipc	a0,0x2
ffffffffc0200ab0:	d1450513          	addi	a0,a0,-748 # ffffffffc02027c0 <commands+0x590>
ffffffffc0200ab4:	e28ff06f          	j	ffffffffc02000dc <cprintf>
            cprintf("User software interrupt\n");
ffffffffc0200ab8:	00002517          	auipc	a0,0x2
ffffffffc0200abc:	cc850513          	addi	a0,a0,-824 # ffffffffc0202780 <commands+0x550>
ffffffffc0200ac0:	e1cff06f          	j	ffffffffc02000dc <cprintf>
            break;
        case IRQ_U_TIMER:
            cprintf("User Timer interrupt\n");
ffffffffc0200ac4:	00002517          	auipc	a0,0x2
ffffffffc0200ac8:	d3c50513          	addi	a0,a0,-708 # ffffffffc0202800 <commands+0x5d0>
ffffffffc0200acc:	e10ff06f          	j	ffffffffc02000dc <cprintf>
void interrupt_handler(struct trapframe *tf) {
ffffffffc0200ad0:	1141                	addi	sp,sp,-16
ffffffffc0200ad2:	e406                	sd	ra,8(sp)
            /*(1)设置下次时钟中断- clock_set_next_event()
             *(2)计数器（ticks）加一
             *(3)当计数器加到100的时候，我们会输出一个`100ticks`表示我们触发了100次时钟中断，同时打印次数（num）加一
            * (4)判断打印次数，当打印次数为10时，调用<sbi.h>中的关机函数关机
            */
            clock_set_next_event();
ffffffffc0200ad4:	991ff0ef          	jal	ra,ffffffffc0200464 <clock_set_next_event>
            ticks++;
ffffffffc0200ad8:	00007797          	auipc	a5,0x7
ffffffffc0200adc:	97078793          	addi	a5,a5,-1680 # ffffffffc0207448 <ticks>
ffffffffc0200ae0:	6398                	ld	a4,0(a5)
ffffffffc0200ae2:	0705                	addi	a4,a4,1
ffffffffc0200ae4:	e398                	sd	a4,0(a5)
            static int num = 0;
            if (ticks % 100 == 0) {
ffffffffc0200ae6:	639c                	ld	a5,0(a5)
ffffffffc0200ae8:	06400713          	li	a4,100
ffffffffc0200aec:	02e7f7b3          	remu	a5,a5,a4
ffffffffc0200af0:	c38d                	beqz	a5,ffffffffc0200b12 <interrupt_handler+0x92>
            break;
        default:
            print_trapframe(tf);
            break;
    }
}
ffffffffc0200af2:	60a2                	ld	ra,8(sp)
ffffffffc0200af4:	0141                	addi	sp,sp,16
ffffffffc0200af6:	8082                	ret
            cprintf("Supervisor external interrupt\n");
ffffffffc0200af8:	00002517          	auipc	a0,0x2
ffffffffc0200afc:	d3050513          	addi	a0,a0,-720 # ffffffffc0202828 <commands+0x5f8>
ffffffffc0200b00:	ddcff06f          	j	ffffffffc02000dc <cprintf>
            cprintf("Supervisor software interrupt\n");
ffffffffc0200b04:	00002517          	auipc	a0,0x2
ffffffffc0200b08:	c9c50513          	addi	a0,a0,-868 # ffffffffc02027a0 <commands+0x570>
ffffffffc0200b0c:	dd0ff06f          	j	ffffffffc02000dc <cprintf>
            print_trapframe(tf);
ffffffffc0200b10:	b739                	j	ffffffffc0200a1e <print_trapframe>
                cprintf("100 ticks\n");
ffffffffc0200b12:	00002517          	auipc	a0,0x2
ffffffffc0200b16:	d0650513          	addi	a0,a0,-762 # ffffffffc0202818 <commands+0x5e8>
ffffffffc0200b1a:	dc2ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
                num++;
ffffffffc0200b1e:	00007717          	auipc	a4,0x7
ffffffffc0200b22:	94270713          	addi	a4,a4,-1726 # ffffffffc0207460 <num.0>
ffffffffc0200b26:	431c                	lw	a5,0(a4)
                if (num == 10) {
ffffffffc0200b28:	46a9                	li	a3,10
                num++;
ffffffffc0200b2a:	0017861b          	addiw	a2,a5,1
ffffffffc0200b2e:	c310                	sw	a2,0(a4)
                if (num == 10) {
ffffffffc0200b30:	fcd611e3          	bne	a2,a3,ffffffffc0200af2 <interrupt_handler+0x72>
}
ffffffffc0200b34:	60a2                	ld	ra,8(sp)
ffffffffc0200b36:	0141                	addi	sp,sp,16
                    sbi_shutdown();
ffffffffc0200b38:	3e20106f          	j	ffffffffc0201f1a <sbi_shutdown>

ffffffffc0200b3c <exception_handler>:

void exception_handler(struct trapframe *tf) {
    switch (tf->cause) {
ffffffffc0200b3c:	11853783          	ld	a5,280(a0)
void exception_handler(struct trapframe *tf) {
ffffffffc0200b40:	1141                	addi	sp,sp,-16
ffffffffc0200b42:	e022                	sd	s0,0(sp)
ffffffffc0200b44:	e406                	sd	ra,8(sp)
    switch (tf->cause) {
ffffffffc0200b46:	470d                	li	a4,3
void exception_handler(struct trapframe *tf) {
ffffffffc0200b48:	842a                	mv	s0,a0
    switch (tf->cause) {
ffffffffc0200b4a:	04e78b63          	beq	a5,a4,ffffffffc0200ba0 <exception_handler+0x64>
ffffffffc0200b4e:	04f76163          	bltu	a4,a5,ffffffffc0200b90 <exception_handler+0x54>
ffffffffc0200b52:	4709                	li	a4,2
ffffffffc0200b54:	04e79263          	bne	a5,a4,ffffffffc0200b98 <exception_handler+0x5c>
             /* LAB3 CHALLENGE3   YOUR CODE :  */
            /*(1)输出指令异常类型（ Illegal instruction）
             *(2)输出异常指令地址
             *(3)更新 tf->epc寄存器
            */
            cprintf("Exception type: Illegal instruction\n");
ffffffffc0200b58:	00002517          	auipc	a0,0x2
ffffffffc0200b5c:	d2050513          	addi	a0,a0,-736 # ffffffffc0202878 <commands+0x648>
ffffffffc0200b60:	d7cff0ef          	jal	ra,ffffffffc02000dc <cprintf>
            cprintf("Illegal instruction caught at 0x%08x\n", tf->epc);
ffffffffc0200b64:	10843583          	ld	a1,264(s0)
ffffffffc0200b68:	00002517          	auipc	a0,0x2
ffffffffc0200b6c:	d3850513          	addi	a0,a0,-712 # ffffffffc02028a0 <commands+0x670>
            /*(1)输出指令异常类型（ breakpoint）
             *(2)输出异常指令地址
             *(3)更新 tf->epc寄存器
            */
            cprintf("Exception type: breakpoint\n");
            cprintf("ebreak caught at 0x%08x\n", tf->epc);
ffffffffc0200b70:	d6cff0ef          	jal	ra,ffffffffc02000dc <cprintf>
            tf->epc += 4;  // 跳过当前指令继续执行
ffffffffc0200b74:	10843783          	ld	a5,264(s0)
            break;
        default:
            print_trapframe(tf);
            break;
    }
}
ffffffffc0200b78:	60a2                	ld	ra,8(sp)
            cprintf("Exception tests completed.\n");
ffffffffc0200b7a:	00002517          	auipc	a0,0x2
ffffffffc0200b7e:	d4e50513          	addi	a0,a0,-690 # ffffffffc02028c8 <commands+0x698>
            tf->epc += 4;  // 跳过当前指令继续执行
ffffffffc0200b82:	0791                	addi	a5,a5,4
ffffffffc0200b84:	10f43423          	sd	a5,264(s0)
}
ffffffffc0200b88:	6402                	ld	s0,0(sp)
ffffffffc0200b8a:	0141                	addi	sp,sp,16
            cprintf("Exception tests completed.\n");
ffffffffc0200b8c:	d50ff06f          	j	ffffffffc02000dc <cprintf>
    switch (tf->cause) {
ffffffffc0200b90:	17f1                	addi	a5,a5,-4
ffffffffc0200b92:	471d                	li	a4,7
ffffffffc0200b94:	02f76363          	bltu	a4,a5,ffffffffc0200bba <exception_handler+0x7e>
}
ffffffffc0200b98:	60a2                	ld	ra,8(sp)
ffffffffc0200b9a:	6402                	ld	s0,0(sp)
ffffffffc0200b9c:	0141                	addi	sp,sp,16
ffffffffc0200b9e:	8082                	ret
            cprintf("Exception type: breakpoint\n");
ffffffffc0200ba0:	00002517          	auipc	a0,0x2
ffffffffc0200ba4:	d4850513          	addi	a0,a0,-696 # ffffffffc02028e8 <commands+0x6b8>
ffffffffc0200ba8:	d34ff0ef          	jal	ra,ffffffffc02000dc <cprintf>
            cprintf("ebreak caught at 0x%08x\n", tf->epc);
ffffffffc0200bac:	10843583          	ld	a1,264(s0)
ffffffffc0200bb0:	00002517          	auipc	a0,0x2
ffffffffc0200bb4:	d5850513          	addi	a0,a0,-680 # ffffffffc0202908 <commands+0x6d8>
ffffffffc0200bb8:	bf65                	j	ffffffffc0200b70 <exception_handler+0x34>
}
ffffffffc0200bba:	6402                	ld	s0,0(sp)
ffffffffc0200bbc:	60a2                	ld	ra,8(sp)
ffffffffc0200bbe:	0141                	addi	sp,sp,16
            print_trapframe(tf);
ffffffffc0200bc0:	bdb9                	j	ffffffffc0200a1e <print_trapframe>

ffffffffc0200bc2 <trap>:

static inline void trap_dispatch(struct trapframe *tf) {
    if ((intptr_t)tf->cause < 0) {
ffffffffc0200bc2:	11853783          	ld	a5,280(a0)
ffffffffc0200bc6:	0007c363          	bltz	a5,ffffffffc0200bcc <trap+0xa>
        // interrupts
        interrupt_handler(tf);
    } else {
        // exceptions
        exception_handler(tf);
ffffffffc0200bca:	bf8d                	j	ffffffffc0200b3c <exception_handler>
        interrupt_handler(tf);
ffffffffc0200bcc:	bd55                	j	ffffffffc0200a80 <interrupt_handler>
	...

ffffffffc0200bd0 <__alltraps>:
    .endm

    .globl __alltraps
    .align(2)
__alltraps:
    SAVE_ALL   //保存当前执行流的上下文
ffffffffc0200bd0:	14011073          	csrw	sscratch,sp
ffffffffc0200bd4:	712d                	addi	sp,sp,-288
ffffffffc0200bd6:	e002                	sd	zero,0(sp)
ffffffffc0200bd8:	e406                	sd	ra,8(sp)
ffffffffc0200bda:	ec0e                	sd	gp,24(sp)
ffffffffc0200bdc:	f012                	sd	tp,32(sp)
ffffffffc0200bde:	f416                	sd	t0,40(sp)
ffffffffc0200be0:	f81a                	sd	t1,48(sp)
ffffffffc0200be2:	fc1e                	sd	t2,56(sp)
ffffffffc0200be4:	e0a2                	sd	s0,64(sp)
ffffffffc0200be6:	e4a6                	sd	s1,72(sp)
ffffffffc0200be8:	e8aa                	sd	a0,80(sp)
ffffffffc0200bea:	ecae                	sd	a1,88(sp)
ffffffffc0200bec:	f0b2                	sd	a2,96(sp)
ffffffffc0200bee:	f4b6                	sd	a3,104(sp)
ffffffffc0200bf0:	f8ba                	sd	a4,112(sp)
ffffffffc0200bf2:	fcbe                	sd	a5,120(sp)
ffffffffc0200bf4:	e142                	sd	a6,128(sp)
ffffffffc0200bf6:	e546                	sd	a7,136(sp)
ffffffffc0200bf8:	e94a                	sd	s2,144(sp)
ffffffffc0200bfa:	ed4e                	sd	s3,152(sp)
ffffffffc0200bfc:	f152                	sd	s4,160(sp)
ffffffffc0200bfe:	f556                	sd	s5,168(sp)
ffffffffc0200c00:	f95a                	sd	s6,176(sp)
ffffffffc0200c02:	fd5e                	sd	s7,184(sp)
ffffffffc0200c04:	e1e2                	sd	s8,192(sp)
ffffffffc0200c06:	e5e6                	sd	s9,200(sp)
ffffffffc0200c08:	e9ea                	sd	s10,208(sp)
ffffffffc0200c0a:	edee                	sd	s11,216(sp)
ffffffffc0200c0c:	f1f2                	sd	t3,224(sp)
ffffffffc0200c0e:	f5f6                	sd	t4,232(sp)
ffffffffc0200c10:	f9fa                	sd	t5,240(sp)
ffffffffc0200c12:	fdfe                	sd	t6,248(sp)
ffffffffc0200c14:	14001473          	csrrw	s0,sscratch,zero
ffffffffc0200c18:	100024f3          	csrr	s1,sstatus
ffffffffc0200c1c:	14102973          	csrr	s2,sepc
ffffffffc0200c20:	143029f3          	csrr	s3,stval
ffffffffc0200c24:	14202a73          	csrr	s4,scause
ffffffffc0200c28:	e822                	sd	s0,16(sp)
ffffffffc0200c2a:	e226                	sd	s1,256(sp)
ffffffffc0200c2c:	e64a                	sd	s2,264(sp)
ffffffffc0200c2e:	ea4e                	sd	s3,272(sp)
ffffffffc0200c30:	ee52                	sd	s4,280(sp)

    move  a0, sp
ffffffffc0200c32:	850a                	mv	a0,sp
    jal trap
ffffffffc0200c34:	f8fff0ef          	jal	ra,ffffffffc0200bc2 <trap>

ffffffffc0200c38 <__trapret>:
    # sp should be the same as before "jal trap"//切换到trap

    .globl __trapret
__trapret:
    RESTORE_ALL
ffffffffc0200c38:	6492                	ld	s1,256(sp)
ffffffffc0200c3a:	6932                	ld	s2,264(sp)
ffffffffc0200c3c:	10049073          	csrw	sstatus,s1
ffffffffc0200c40:	14191073          	csrw	sepc,s2
ffffffffc0200c44:	60a2                	ld	ra,8(sp)
ffffffffc0200c46:	61e2                	ld	gp,24(sp)
ffffffffc0200c48:	7202                	ld	tp,32(sp)
ffffffffc0200c4a:	72a2                	ld	t0,40(sp)
ffffffffc0200c4c:	7342                	ld	t1,48(sp)
ffffffffc0200c4e:	73e2                	ld	t2,56(sp)
ffffffffc0200c50:	6406                	ld	s0,64(sp)
ffffffffc0200c52:	64a6                	ld	s1,72(sp)
ffffffffc0200c54:	6546                	ld	a0,80(sp)
ffffffffc0200c56:	65e6                	ld	a1,88(sp)
ffffffffc0200c58:	7606                	ld	a2,96(sp)
ffffffffc0200c5a:	76a6                	ld	a3,104(sp)
ffffffffc0200c5c:	7746                	ld	a4,112(sp)
ffffffffc0200c5e:	77e6                	ld	a5,120(sp)
ffffffffc0200c60:	680a                	ld	a6,128(sp)
ffffffffc0200c62:	68aa                	ld	a7,136(sp)
ffffffffc0200c64:	694a                	ld	s2,144(sp)
ffffffffc0200c66:	69ea                	ld	s3,152(sp)
ffffffffc0200c68:	7a0a                	ld	s4,160(sp)
ffffffffc0200c6a:	7aaa                	ld	s5,168(sp)
ffffffffc0200c6c:	7b4a                	ld	s6,176(sp)
ffffffffc0200c6e:	7bea                	ld	s7,184(sp)
ffffffffc0200c70:	6c0e                	ld	s8,192(sp)
ffffffffc0200c72:	6cae                	ld	s9,200(sp)
ffffffffc0200c74:	6d4e                	ld	s10,208(sp)
ffffffffc0200c76:	6dee                	ld	s11,216(sp)
ffffffffc0200c78:	7e0e                	ld	t3,224(sp)
ffffffffc0200c7a:	7eae                	ld	t4,232(sp)
ffffffffc0200c7c:	7f4e                	ld	t5,240(sp)
ffffffffc0200c7e:	7fee                	ld	t6,248(sp)
ffffffffc0200c80:	6142                	ld	sp,16(sp)
    # return from supervisor call
    sret
ffffffffc0200c82:	10200073          	sret

ffffffffc0200c86 <default_init>:
 * list_init - initialize a new entry
 * @elm:        new entry to be initialized
 * */
static inline void
list_init(list_entry_t *elm) {
    elm->prev = elm->next = elm;
ffffffffc0200c86:	00006797          	auipc	a5,0x6
ffffffffc0200c8a:	3a278793          	addi	a5,a5,930 # ffffffffc0207028 <free_area>
ffffffffc0200c8e:	e79c                	sd	a5,8(a5)
ffffffffc0200c90:	e39c                	sd	a5,0(a5)
#define nr_free (free_area.nr_free)

static void
default_init(void) {
    list_init(&free_list);
    nr_free = 0;
ffffffffc0200c92:	0007a823          	sw	zero,16(a5)
}
ffffffffc0200c96:	8082                	ret

ffffffffc0200c98 <default_nr_free_pages>:
}

static size_t
default_nr_free_pages(void) {
    return nr_free;
}
ffffffffc0200c98:	00006517          	auipc	a0,0x6
ffffffffc0200c9c:	3a056503          	lwu	a0,928(a0) # ffffffffc0207038 <free_area+0x10>
ffffffffc0200ca0:	8082                	ret

ffffffffc0200ca2 <default_check>:
}

// LAB2: below code is used to check the first fit allocation algorithm (your EXERCISE 1) 
// NOTICE: You SHOULD NOT CHANGE basic_check, default_check functions!
static void
default_check(void) {
ffffffffc0200ca2:	715d                	addi	sp,sp,-80
ffffffffc0200ca4:	e0a2                	sd	s0,64(sp)
 * list_next - get the next entry
 * @listelm:    the list head
 **/
static inline list_entry_t *
list_next(list_entry_t *listelm) {
    return listelm->next;
ffffffffc0200ca6:	00006417          	auipc	s0,0x6
ffffffffc0200caa:	38240413          	addi	s0,s0,898 # ffffffffc0207028 <free_area>
ffffffffc0200cae:	641c                	ld	a5,8(s0)
ffffffffc0200cb0:	e486                	sd	ra,72(sp)
ffffffffc0200cb2:	fc26                	sd	s1,56(sp)
ffffffffc0200cb4:	f84a                	sd	s2,48(sp)
ffffffffc0200cb6:	f44e                	sd	s3,40(sp)
ffffffffc0200cb8:	f052                	sd	s4,32(sp)
ffffffffc0200cba:	ec56                	sd	s5,24(sp)
ffffffffc0200cbc:	e85a                	sd	s6,16(sp)
ffffffffc0200cbe:	e45e                	sd	s7,8(sp)
ffffffffc0200cc0:	e062                	sd	s8,0(sp)
    int count = 0, total = 0;
    list_entry_t *le = &free_list;
    while ((le = list_next(le)) != &free_list) {
ffffffffc0200cc2:	2c878763          	beq	a5,s0,ffffffffc0200f90 <default_check+0x2ee>
    int count = 0, total = 0;
ffffffffc0200cc6:	4481                	li	s1,0
ffffffffc0200cc8:	4901                	li	s2,0
 * test_bit - Determine whether a bit is set
 * @nr:     the bit to test
 * @addr:   the address to count from
 * */
static inline bool test_bit(int nr, volatile void *addr) {
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0200cca:	ff07b703          	ld	a4,-16(a5)
        struct Page *p = le2page(le, page_link);
        assert(PageProperty(p));
ffffffffc0200cce:	8b09                	andi	a4,a4,2
ffffffffc0200cd0:	2c070463          	beqz	a4,ffffffffc0200f98 <default_check+0x2f6>
        count ++, total += p->property;
ffffffffc0200cd4:	ff87a703          	lw	a4,-8(a5)
ffffffffc0200cd8:	679c                	ld	a5,8(a5)
ffffffffc0200cda:	2905                	addiw	s2,s2,1
ffffffffc0200cdc:	9cb9                	addw	s1,s1,a4
    while ((le = list_next(le)) != &free_list) {
ffffffffc0200cde:	fe8796e3          	bne	a5,s0,ffffffffc0200cca <default_check+0x28>
    }
    assert(total == nr_free_pages());
ffffffffc0200ce2:	89a6                	mv	s3,s1
ffffffffc0200ce4:	2f9000ef          	jal	ra,ffffffffc02017dc <nr_free_pages>
ffffffffc0200ce8:	71351863          	bne	a0,s3,ffffffffc02013f8 <default_check+0x756>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0200cec:	4505                	li	a0,1
ffffffffc0200cee:	271000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200cf2:	8a2a                	mv	s4,a0
ffffffffc0200cf4:	44050263          	beqz	a0,ffffffffc0201138 <default_check+0x496>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0200cf8:	4505                	li	a0,1
ffffffffc0200cfa:	265000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200cfe:	89aa                	mv	s3,a0
ffffffffc0200d00:	70050c63          	beqz	a0,ffffffffc0201418 <default_check+0x776>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0200d04:	4505                	li	a0,1
ffffffffc0200d06:	259000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200d0a:	8aaa                	mv	s5,a0
ffffffffc0200d0c:	4a050663          	beqz	a0,ffffffffc02011b8 <default_check+0x516>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc0200d10:	2b3a0463          	beq	s4,s3,ffffffffc0200fb8 <default_check+0x316>
ffffffffc0200d14:	2aaa0263          	beq	s4,a0,ffffffffc0200fb8 <default_check+0x316>
ffffffffc0200d18:	2aa98063          	beq	s3,a0,ffffffffc0200fb8 <default_check+0x316>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc0200d1c:	000a2783          	lw	a5,0(s4)
ffffffffc0200d20:	2a079c63          	bnez	a5,ffffffffc0200fd8 <default_check+0x336>
ffffffffc0200d24:	0009a783          	lw	a5,0(s3)
ffffffffc0200d28:	2a079863          	bnez	a5,ffffffffc0200fd8 <default_check+0x336>
ffffffffc0200d2c:	411c                	lw	a5,0(a0)
ffffffffc0200d2e:	2a079563          	bnez	a5,ffffffffc0200fd8 <default_check+0x336>
extern struct Page *pages;
extern size_t npage;
extern const size_t nbase;
extern uint64_t va_pa_offset;

static inline ppn_t page2ppn(struct Page *page) { return page - pages + nbase; }
ffffffffc0200d32:	00006797          	auipc	a5,0x6
ffffffffc0200d36:	73e7b783          	ld	a5,1854(a5) # ffffffffc0207470 <pages>
ffffffffc0200d3a:	40fa0733          	sub	a4,s4,a5
ffffffffc0200d3e:	870d                	srai	a4,a4,0x3
ffffffffc0200d40:	00002597          	auipc	a1,0x2
ffffffffc0200d44:	3c85b583          	ld	a1,968(a1) # ffffffffc0203108 <error_string+0x38>
ffffffffc0200d48:	02b70733          	mul	a4,a4,a1
ffffffffc0200d4c:	00002617          	auipc	a2,0x2
ffffffffc0200d50:	3c463603          	ld	a2,964(a2) # ffffffffc0203110 <nbase>
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc0200d54:	00006697          	auipc	a3,0x6
ffffffffc0200d58:	7146b683          	ld	a3,1812(a3) # ffffffffc0207468 <npage>
ffffffffc0200d5c:	06b2                	slli	a3,a3,0xc
ffffffffc0200d5e:	9732                	add	a4,a4,a2

static inline uintptr_t page2pa(struct Page *page) {
    return page2ppn(page) << PGSHIFT;
ffffffffc0200d60:	0732                	slli	a4,a4,0xc
ffffffffc0200d62:	28d77b63          	bgeu	a4,a3,ffffffffc0200ff8 <default_check+0x356>
static inline ppn_t page2ppn(struct Page *page) { return page - pages + nbase; }
ffffffffc0200d66:	40f98733          	sub	a4,s3,a5
ffffffffc0200d6a:	870d                	srai	a4,a4,0x3
ffffffffc0200d6c:	02b70733          	mul	a4,a4,a1
ffffffffc0200d70:	9732                	add	a4,a4,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0200d72:	0732                	slli	a4,a4,0xc
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc0200d74:	4cd77263          	bgeu	a4,a3,ffffffffc0201238 <default_check+0x596>
static inline ppn_t page2ppn(struct Page *page) { return page - pages + nbase; }
ffffffffc0200d78:	40f507b3          	sub	a5,a0,a5
ffffffffc0200d7c:	878d                	srai	a5,a5,0x3
ffffffffc0200d7e:	02b787b3          	mul	a5,a5,a1
ffffffffc0200d82:	97b2                	add	a5,a5,a2
    return page2ppn(page) << PGSHIFT;
ffffffffc0200d84:	07b2                	slli	a5,a5,0xc
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc0200d86:	30d7f963          	bgeu	a5,a3,ffffffffc0201098 <default_check+0x3f6>
    assert(alloc_page() == NULL);
ffffffffc0200d8a:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc0200d8c:	00043c03          	ld	s8,0(s0)
ffffffffc0200d90:	00843b83          	ld	s7,8(s0)
    unsigned int nr_free_store = nr_free;
ffffffffc0200d94:	01042b03          	lw	s6,16(s0)
    elm->prev = elm->next = elm;
ffffffffc0200d98:	e400                	sd	s0,8(s0)
ffffffffc0200d9a:	e000                	sd	s0,0(s0)
    nr_free = 0;
ffffffffc0200d9c:	00006797          	auipc	a5,0x6
ffffffffc0200da0:	2807ae23          	sw	zero,668(a5) # ffffffffc0207038 <free_area+0x10>
    assert(alloc_page() == NULL);
ffffffffc0200da4:	1bb000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200da8:	2c051863          	bnez	a0,ffffffffc0201078 <default_check+0x3d6>
    free_page(p0);
ffffffffc0200dac:	4585                	li	a1,1
ffffffffc0200dae:	8552                	mv	a0,s4
ffffffffc0200db0:	1ed000ef          	jal	ra,ffffffffc020179c <free_pages>
    free_page(p1);
ffffffffc0200db4:	4585                	li	a1,1
ffffffffc0200db6:	854e                	mv	a0,s3
ffffffffc0200db8:	1e5000ef          	jal	ra,ffffffffc020179c <free_pages>
    free_page(p2);
ffffffffc0200dbc:	4585                	li	a1,1
ffffffffc0200dbe:	8556                	mv	a0,s5
ffffffffc0200dc0:	1dd000ef          	jal	ra,ffffffffc020179c <free_pages>
    assert(nr_free == 3);
ffffffffc0200dc4:	4818                	lw	a4,16(s0)
ffffffffc0200dc6:	478d                	li	a5,3
ffffffffc0200dc8:	28f71863          	bne	a4,a5,ffffffffc0201058 <default_check+0x3b6>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0200dcc:	4505                	li	a0,1
ffffffffc0200dce:	191000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200dd2:	89aa                	mv	s3,a0
ffffffffc0200dd4:	26050263          	beqz	a0,ffffffffc0201038 <default_check+0x396>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0200dd8:	4505                	li	a0,1
ffffffffc0200dda:	185000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200dde:	8aaa                	mv	s5,a0
ffffffffc0200de0:	3a050c63          	beqz	a0,ffffffffc0201198 <default_check+0x4f6>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0200de4:	4505                	li	a0,1
ffffffffc0200de6:	179000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200dea:	8a2a                	mv	s4,a0
ffffffffc0200dec:	38050663          	beqz	a0,ffffffffc0201178 <default_check+0x4d6>
    assert(alloc_page() == NULL);
ffffffffc0200df0:	4505                	li	a0,1
ffffffffc0200df2:	16d000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200df6:	36051163          	bnez	a0,ffffffffc0201158 <default_check+0x4b6>
    free_page(p0);
ffffffffc0200dfa:	4585                	li	a1,1
ffffffffc0200dfc:	854e                	mv	a0,s3
ffffffffc0200dfe:	19f000ef          	jal	ra,ffffffffc020179c <free_pages>
    assert(!list_empty(&free_list));
ffffffffc0200e02:	641c                	ld	a5,8(s0)
ffffffffc0200e04:	20878a63          	beq	a5,s0,ffffffffc0201018 <default_check+0x376>
    assert((p = alloc_page()) == p0);
ffffffffc0200e08:	4505                	li	a0,1
ffffffffc0200e0a:	155000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200e0e:	30a99563          	bne	s3,a0,ffffffffc0201118 <default_check+0x476>
    assert(alloc_page() == NULL);
ffffffffc0200e12:	4505                	li	a0,1
ffffffffc0200e14:	14b000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200e18:	2e051063          	bnez	a0,ffffffffc02010f8 <default_check+0x456>
    assert(nr_free == 0);
ffffffffc0200e1c:	481c                	lw	a5,16(s0)
ffffffffc0200e1e:	2a079d63          	bnez	a5,ffffffffc02010d8 <default_check+0x436>
    free_page(p);
ffffffffc0200e22:	854e                	mv	a0,s3
ffffffffc0200e24:	4585                	li	a1,1
    free_list = free_list_store;
ffffffffc0200e26:	01843023          	sd	s8,0(s0)
ffffffffc0200e2a:	01743423          	sd	s7,8(s0)
    nr_free = nr_free_store;
ffffffffc0200e2e:	01642823          	sw	s6,16(s0)
    free_page(p);
ffffffffc0200e32:	16b000ef          	jal	ra,ffffffffc020179c <free_pages>
    free_page(p1);
ffffffffc0200e36:	4585                	li	a1,1
ffffffffc0200e38:	8556                	mv	a0,s5
ffffffffc0200e3a:	163000ef          	jal	ra,ffffffffc020179c <free_pages>
    free_page(p2);
ffffffffc0200e3e:	4585                	li	a1,1
ffffffffc0200e40:	8552                	mv	a0,s4
ffffffffc0200e42:	15b000ef          	jal	ra,ffffffffc020179c <free_pages>

    basic_check();

    struct Page *p0 = alloc_pages(5), *p1, *p2;
ffffffffc0200e46:	4515                	li	a0,5
ffffffffc0200e48:	117000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200e4c:	89aa                	mv	s3,a0
    assert(p0 != NULL);
ffffffffc0200e4e:	26050563          	beqz	a0,ffffffffc02010b8 <default_check+0x416>
ffffffffc0200e52:	651c                	ld	a5,8(a0)
ffffffffc0200e54:	8385                	srli	a5,a5,0x1
    assert(!PageProperty(p0));
ffffffffc0200e56:	8b85                	andi	a5,a5,1
ffffffffc0200e58:	54079063          	bnez	a5,ffffffffc0201398 <default_check+0x6f6>

    list_entry_t free_list_store = free_list;
    list_init(&free_list);
    assert(list_empty(&free_list));
    assert(alloc_page() == NULL);
ffffffffc0200e5c:	4505                	li	a0,1
    list_entry_t free_list_store = free_list;
ffffffffc0200e5e:	00043b03          	ld	s6,0(s0)
ffffffffc0200e62:	00843a83          	ld	s5,8(s0)
ffffffffc0200e66:	e000                	sd	s0,0(s0)
ffffffffc0200e68:	e400                	sd	s0,8(s0)
    assert(alloc_page() == NULL);
ffffffffc0200e6a:	0f5000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200e6e:	50051563          	bnez	a0,ffffffffc0201378 <default_check+0x6d6>

    unsigned int nr_free_store = nr_free;
    nr_free = 0;

    free_pages(p0 + 2, 3);
ffffffffc0200e72:	05098a13          	addi	s4,s3,80
ffffffffc0200e76:	8552                	mv	a0,s4
ffffffffc0200e78:	458d                	li	a1,3
    unsigned int nr_free_store = nr_free;
ffffffffc0200e7a:	01042b83          	lw	s7,16(s0)
    nr_free = 0;
ffffffffc0200e7e:	00006797          	auipc	a5,0x6
ffffffffc0200e82:	1a07ad23          	sw	zero,442(a5) # ffffffffc0207038 <free_area+0x10>
    free_pages(p0 + 2, 3);
ffffffffc0200e86:	117000ef          	jal	ra,ffffffffc020179c <free_pages>
    assert(alloc_pages(4) == NULL);
ffffffffc0200e8a:	4511                	li	a0,4
ffffffffc0200e8c:	0d3000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200e90:	4c051463          	bnez	a0,ffffffffc0201358 <default_check+0x6b6>
ffffffffc0200e94:	0589b783          	ld	a5,88(s3)
ffffffffc0200e98:	8385                	srli	a5,a5,0x1
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc0200e9a:	8b85                	andi	a5,a5,1
ffffffffc0200e9c:	48078e63          	beqz	a5,ffffffffc0201338 <default_check+0x696>
ffffffffc0200ea0:	0609a703          	lw	a4,96(s3)
ffffffffc0200ea4:	478d                	li	a5,3
ffffffffc0200ea6:	48f71963          	bne	a4,a5,ffffffffc0201338 <default_check+0x696>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc0200eaa:	450d                	li	a0,3
ffffffffc0200eac:	0b3000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200eb0:	8c2a                	mv	s8,a0
ffffffffc0200eb2:	46050363          	beqz	a0,ffffffffc0201318 <default_check+0x676>
    assert(alloc_page() == NULL);
ffffffffc0200eb6:	4505                	li	a0,1
ffffffffc0200eb8:	0a7000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200ebc:	42051e63          	bnez	a0,ffffffffc02012f8 <default_check+0x656>
    assert(p0 + 2 == p1);
ffffffffc0200ec0:	418a1c63          	bne	s4,s8,ffffffffc02012d8 <default_check+0x636>

    p2 = p0 + 1;
    free_page(p0);
ffffffffc0200ec4:	4585                	li	a1,1
ffffffffc0200ec6:	854e                	mv	a0,s3
ffffffffc0200ec8:	0d5000ef          	jal	ra,ffffffffc020179c <free_pages>
    free_pages(p1, 3);
ffffffffc0200ecc:	458d                	li	a1,3
ffffffffc0200ece:	8552                	mv	a0,s4
ffffffffc0200ed0:	0cd000ef          	jal	ra,ffffffffc020179c <free_pages>
ffffffffc0200ed4:	0089b783          	ld	a5,8(s3)
    p2 = p0 + 1;
ffffffffc0200ed8:	02898c13          	addi	s8,s3,40
ffffffffc0200edc:	8385                	srli	a5,a5,0x1
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc0200ede:	8b85                	andi	a5,a5,1
ffffffffc0200ee0:	3c078c63          	beqz	a5,ffffffffc02012b8 <default_check+0x616>
ffffffffc0200ee4:	0109a703          	lw	a4,16(s3)
ffffffffc0200ee8:	4785                	li	a5,1
ffffffffc0200eea:	3cf71763          	bne	a4,a5,ffffffffc02012b8 <default_check+0x616>
ffffffffc0200eee:	008a3783          	ld	a5,8(s4)
ffffffffc0200ef2:	8385                	srli	a5,a5,0x1
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc0200ef4:	8b85                	andi	a5,a5,1
ffffffffc0200ef6:	3a078163          	beqz	a5,ffffffffc0201298 <default_check+0x5f6>
ffffffffc0200efa:	010a2703          	lw	a4,16(s4)
ffffffffc0200efe:	478d                	li	a5,3
ffffffffc0200f00:	38f71c63          	bne	a4,a5,ffffffffc0201298 <default_check+0x5f6>

    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc0200f04:	4505                	li	a0,1
ffffffffc0200f06:	059000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200f0a:	36a99763          	bne	s3,a0,ffffffffc0201278 <default_check+0x5d6>
    free_page(p0);
ffffffffc0200f0e:	4585                	li	a1,1
ffffffffc0200f10:	08d000ef          	jal	ra,ffffffffc020179c <free_pages>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc0200f14:	4509                	li	a0,2
ffffffffc0200f16:	049000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200f1a:	32aa1f63          	bne	s4,a0,ffffffffc0201258 <default_check+0x5b6>

    free_pages(p0, 2);
ffffffffc0200f1e:	4589                	li	a1,2
ffffffffc0200f20:	07d000ef          	jal	ra,ffffffffc020179c <free_pages>
    free_page(p2);
ffffffffc0200f24:	4585                	li	a1,1
ffffffffc0200f26:	8562                	mv	a0,s8
ffffffffc0200f28:	075000ef          	jal	ra,ffffffffc020179c <free_pages>

    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc0200f2c:	4515                	li	a0,5
ffffffffc0200f2e:	031000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200f32:	89aa                	mv	s3,a0
ffffffffc0200f34:	48050263          	beqz	a0,ffffffffc02013b8 <default_check+0x716>
    assert(alloc_page() == NULL);
ffffffffc0200f38:	4505                	li	a0,1
ffffffffc0200f3a:	025000ef          	jal	ra,ffffffffc020175e <alloc_pages>
ffffffffc0200f3e:	2c051d63          	bnez	a0,ffffffffc0201218 <default_check+0x576>

    assert(nr_free == 0);
ffffffffc0200f42:	481c                	lw	a5,16(s0)
ffffffffc0200f44:	2a079a63          	bnez	a5,ffffffffc02011f8 <default_check+0x556>
    nr_free = nr_free_store;

    free_list = free_list_store;
    free_pages(p0, 5);
ffffffffc0200f48:	4595                	li	a1,5
ffffffffc0200f4a:	854e                	mv	a0,s3
    nr_free = nr_free_store;
ffffffffc0200f4c:	01742823          	sw	s7,16(s0)
    free_list = free_list_store;
ffffffffc0200f50:	01643023          	sd	s6,0(s0)
ffffffffc0200f54:	01543423          	sd	s5,8(s0)
    free_pages(p0, 5);
ffffffffc0200f58:	045000ef          	jal	ra,ffffffffc020179c <free_pages>
    return listelm->next;
ffffffffc0200f5c:	641c                	ld	a5,8(s0)

    le = &free_list;
    while ((le = list_next(le)) != &free_list) {
ffffffffc0200f5e:	00878963          	beq	a5,s0,ffffffffc0200f70 <default_check+0x2ce>
        struct Page *p = le2page(le, page_link);
        count --, total -= p->property;
ffffffffc0200f62:	ff87a703          	lw	a4,-8(a5)
ffffffffc0200f66:	679c                	ld	a5,8(a5)
ffffffffc0200f68:	397d                	addiw	s2,s2,-1
ffffffffc0200f6a:	9c99                	subw	s1,s1,a4
    while ((le = list_next(le)) != &free_list) {
ffffffffc0200f6c:	fe879be3          	bne	a5,s0,ffffffffc0200f62 <default_check+0x2c0>
    }
    assert(count == 0);
ffffffffc0200f70:	26091463          	bnez	s2,ffffffffc02011d8 <default_check+0x536>
    assert(total == 0);
ffffffffc0200f74:	46049263          	bnez	s1,ffffffffc02013d8 <default_check+0x736>
}
ffffffffc0200f78:	60a6                	ld	ra,72(sp)
ffffffffc0200f7a:	6406                	ld	s0,64(sp)
ffffffffc0200f7c:	74e2                	ld	s1,56(sp)
ffffffffc0200f7e:	7942                	ld	s2,48(sp)
ffffffffc0200f80:	79a2                	ld	s3,40(sp)
ffffffffc0200f82:	7a02                	ld	s4,32(sp)
ffffffffc0200f84:	6ae2                	ld	s5,24(sp)
ffffffffc0200f86:	6b42                	ld	s6,16(sp)
ffffffffc0200f88:	6ba2                	ld	s7,8(sp)
ffffffffc0200f8a:	6c02                	ld	s8,0(sp)
ffffffffc0200f8c:	6161                	addi	sp,sp,80
ffffffffc0200f8e:	8082                	ret
    while ((le = list_next(le)) != &free_list) {
ffffffffc0200f90:	4981                	li	s3,0
    int count = 0, total = 0;
ffffffffc0200f92:	4481                	li	s1,0
ffffffffc0200f94:	4901                	li	s2,0
ffffffffc0200f96:	b3b9                	j	ffffffffc0200ce4 <default_check+0x42>
        assert(PageProperty(p));
ffffffffc0200f98:	00002697          	auipc	a3,0x2
ffffffffc0200f9c:	99068693          	addi	a3,a3,-1648 # ffffffffc0202928 <commands+0x6f8>
ffffffffc0200fa0:	00002617          	auipc	a2,0x2
ffffffffc0200fa4:	99860613          	addi	a2,a2,-1640 # ffffffffc0202938 <commands+0x708>
ffffffffc0200fa8:	0f000593          	li	a1,240
ffffffffc0200fac:	00002517          	auipc	a0,0x2
ffffffffc0200fb0:	9a450513          	addi	a0,a0,-1628 # ffffffffc0202950 <commands+0x720>
ffffffffc0200fb4:	c22ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(p0 != p1 && p0 != p2 && p1 != p2);
ffffffffc0200fb8:	00002697          	auipc	a3,0x2
ffffffffc0200fbc:	a3068693          	addi	a3,a3,-1488 # ffffffffc02029e8 <commands+0x7b8>
ffffffffc0200fc0:	00002617          	auipc	a2,0x2
ffffffffc0200fc4:	97860613          	addi	a2,a2,-1672 # ffffffffc0202938 <commands+0x708>
ffffffffc0200fc8:	0bd00593          	li	a1,189
ffffffffc0200fcc:	00002517          	auipc	a0,0x2
ffffffffc0200fd0:	98450513          	addi	a0,a0,-1660 # ffffffffc0202950 <commands+0x720>
ffffffffc0200fd4:	c02ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(page_ref(p0) == 0 && page_ref(p1) == 0 && page_ref(p2) == 0);
ffffffffc0200fd8:	00002697          	auipc	a3,0x2
ffffffffc0200fdc:	a3868693          	addi	a3,a3,-1480 # ffffffffc0202a10 <commands+0x7e0>
ffffffffc0200fe0:	00002617          	auipc	a2,0x2
ffffffffc0200fe4:	95860613          	addi	a2,a2,-1704 # ffffffffc0202938 <commands+0x708>
ffffffffc0200fe8:	0be00593          	li	a1,190
ffffffffc0200fec:	00002517          	auipc	a0,0x2
ffffffffc0200ff0:	96450513          	addi	a0,a0,-1692 # ffffffffc0202950 <commands+0x720>
ffffffffc0200ff4:	be2ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(page2pa(p0) < npage * PGSIZE);
ffffffffc0200ff8:	00002697          	auipc	a3,0x2
ffffffffc0200ffc:	a5868693          	addi	a3,a3,-1448 # ffffffffc0202a50 <commands+0x820>
ffffffffc0201000:	00002617          	auipc	a2,0x2
ffffffffc0201004:	93860613          	addi	a2,a2,-1736 # ffffffffc0202938 <commands+0x708>
ffffffffc0201008:	0c000593          	li	a1,192
ffffffffc020100c:	00002517          	auipc	a0,0x2
ffffffffc0201010:	94450513          	addi	a0,a0,-1724 # ffffffffc0202950 <commands+0x720>
ffffffffc0201014:	bc2ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(!list_empty(&free_list));
ffffffffc0201018:	00002697          	auipc	a3,0x2
ffffffffc020101c:	ac068693          	addi	a3,a3,-1344 # ffffffffc0202ad8 <commands+0x8a8>
ffffffffc0201020:	00002617          	auipc	a2,0x2
ffffffffc0201024:	91860613          	addi	a2,a2,-1768 # ffffffffc0202938 <commands+0x708>
ffffffffc0201028:	0d900593          	li	a1,217
ffffffffc020102c:	00002517          	auipc	a0,0x2
ffffffffc0201030:	92450513          	addi	a0,a0,-1756 # ffffffffc0202950 <commands+0x720>
ffffffffc0201034:	ba2ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0201038:	00002697          	auipc	a3,0x2
ffffffffc020103c:	95068693          	addi	a3,a3,-1712 # ffffffffc0202988 <commands+0x758>
ffffffffc0201040:	00002617          	auipc	a2,0x2
ffffffffc0201044:	8f860613          	addi	a2,a2,-1800 # ffffffffc0202938 <commands+0x708>
ffffffffc0201048:	0d200593          	li	a1,210
ffffffffc020104c:	00002517          	auipc	a0,0x2
ffffffffc0201050:	90450513          	addi	a0,a0,-1788 # ffffffffc0202950 <commands+0x720>
ffffffffc0201054:	b82ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(nr_free == 3);
ffffffffc0201058:	00002697          	auipc	a3,0x2
ffffffffc020105c:	a7068693          	addi	a3,a3,-1424 # ffffffffc0202ac8 <commands+0x898>
ffffffffc0201060:	00002617          	auipc	a2,0x2
ffffffffc0201064:	8d860613          	addi	a2,a2,-1832 # ffffffffc0202938 <commands+0x708>
ffffffffc0201068:	0d000593          	li	a1,208
ffffffffc020106c:	00002517          	auipc	a0,0x2
ffffffffc0201070:	8e450513          	addi	a0,a0,-1820 # ffffffffc0202950 <commands+0x720>
ffffffffc0201074:	b62ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201078:	00002697          	auipc	a3,0x2
ffffffffc020107c:	a3868693          	addi	a3,a3,-1480 # ffffffffc0202ab0 <commands+0x880>
ffffffffc0201080:	00002617          	auipc	a2,0x2
ffffffffc0201084:	8b860613          	addi	a2,a2,-1864 # ffffffffc0202938 <commands+0x708>
ffffffffc0201088:	0cb00593          	li	a1,203
ffffffffc020108c:	00002517          	auipc	a0,0x2
ffffffffc0201090:	8c450513          	addi	a0,a0,-1852 # ffffffffc0202950 <commands+0x720>
ffffffffc0201094:	b42ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(page2pa(p2) < npage * PGSIZE);
ffffffffc0201098:	00002697          	auipc	a3,0x2
ffffffffc020109c:	9f868693          	addi	a3,a3,-1544 # ffffffffc0202a90 <commands+0x860>
ffffffffc02010a0:	00002617          	auipc	a2,0x2
ffffffffc02010a4:	89860613          	addi	a2,a2,-1896 # ffffffffc0202938 <commands+0x708>
ffffffffc02010a8:	0c200593          	li	a1,194
ffffffffc02010ac:	00002517          	auipc	a0,0x2
ffffffffc02010b0:	8a450513          	addi	a0,a0,-1884 # ffffffffc0202950 <commands+0x720>
ffffffffc02010b4:	b22ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(p0 != NULL);
ffffffffc02010b8:	00002697          	auipc	a3,0x2
ffffffffc02010bc:	a6868693          	addi	a3,a3,-1432 # ffffffffc0202b20 <commands+0x8f0>
ffffffffc02010c0:	00002617          	auipc	a2,0x2
ffffffffc02010c4:	87860613          	addi	a2,a2,-1928 # ffffffffc0202938 <commands+0x708>
ffffffffc02010c8:	0f800593          	li	a1,248
ffffffffc02010cc:	00002517          	auipc	a0,0x2
ffffffffc02010d0:	88450513          	addi	a0,a0,-1916 # ffffffffc0202950 <commands+0x720>
ffffffffc02010d4:	b02ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(nr_free == 0);
ffffffffc02010d8:	00002697          	auipc	a3,0x2
ffffffffc02010dc:	a3868693          	addi	a3,a3,-1480 # ffffffffc0202b10 <commands+0x8e0>
ffffffffc02010e0:	00002617          	auipc	a2,0x2
ffffffffc02010e4:	85860613          	addi	a2,a2,-1960 # ffffffffc0202938 <commands+0x708>
ffffffffc02010e8:	0df00593          	li	a1,223
ffffffffc02010ec:	00002517          	auipc	a0,0x2
ffffffffc02010f0:	86450513          	addi	a0,a0,-1948 # ffffffffc0202950 <commands+0x720>
ffffffffc02010f4:	ae2ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(alloc_page() == NULL);
ffffffffc02010f8:	00002697          	auipc	a3,0x2
ffffffffc02010fc:	9b868693          	addi	a3,a3,-1608 # ffffffffc0202ab0 <commands+0x880>
ffffffffc0201100:	00002617          	auipc	a2,0x2
ffffffffc0201104:	83860613          	addi	a2,a2,-1992 # ffffffffc0202938 <commands+0x708>
ffffffffc0201108:	0dd00593          	li	a1,221
ffffffffc020110c:	00002517          	auipc	a0,0x2
ffffffffc0201110:	84450513          	addi	a0,a0,-1980 # ffffffffc0202950 <commands+0x720>
ffffffffc0201114:	ac2ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert((p = alloc_page()) == p0);
ffffffffc0201118:	00002697          	auipc	a3,0x2
ffffffffc020111c:	9d868693          	addi	a3,a3,-1576 # ffffffffc0202af0 <commands+0x8c0>
ffffffffc0201120:	00002617          	auipc	a2,0x2
ffffffffc0201124:	81860613          	addi	a2,a2,-2024 # ffffffffc0202938 <commands+0x708>
ffffffffc0201128:	0dc00593          	li	a1,220
ffffffffc020112c:	00002517          	auipc	a0,0x2
ffffffffc0201130:	82450513          	addi	a0,a0,-2012 # ffffffffc0202950 <commands+0x720>
ffffffffc0201134:	aa2ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert((p0 = alloc_page()) != NULL);
ffffffffc0201138:	00002697          	auipc	a3,0x2
ffffffffc020113c:	85068693          	addi	a3,a3,-1968 # ffffffffc0202988 <commands+0x758>
ffffffffc0201140:	00001617          	auipc	a2,0x1
ffffffffc0201144:	7f860613          	addi	a2,a2,2040 # ffffffffc0202938 <commands+0x708>
ffffffffc0201148:	0b900593          	li	a1,185
ffffffffc020114c:	00002517          	auipc	a0,0x2
ffffffffc0201150:	80450513          	addi	a0,a0,-2044 # ffffffffc0202950 <commands+0x720>
ffffffffc0201154:	a82ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201158:	00002697          	auipc	a3,0x2
ffffffffc020115c:	95868693          	addi	a3,a3,-1704 # ffffffffc0202ab0 <commands+0x880>
ffffffffc0201160:	00001617          	auipc	a2,0x1
ffffffffc0201164:	7d860613          	addi	a2,a2,2008 # ffffffffc0202938 <commands+0x708>
ffffffffc0201168:	0d600593          	li	a1,214
ffffffffc020116c:	00001517          	auipc	a0,0x1
ffffffffc0201170:	7e450513          	addi	a0,a0,2020 # ffffffffc0202950 <commands+0x720>
ffffffffc0201174:	a62ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc0201178:	00002697          	auipc	a3,0x2
ffffffffc020117c:	85068693          	addi	a3,a3,-1968 # ffffffffc02029c8 <commands+0x798>
ffffffffc0201180:	00001617          	auipc	a2,0x1
ffffffffc0201184:	7b860613          	addi	a2,a2,1976 # ffffffffc0202938 <commands+0x708>
ffffffffc0201188:	0d400593          	li	a1,212
ffffffffc020118c:	00001517          	auipc	a0,0x1
ffffffffc0201190:	7c450513          	addi	a0,a0,1988 # ffffffffc0202950 <commands+0x720>
ffffffffc0201194:	a42ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201198:	00002697          	auipc	a3,0x2
ffffffffc020119c:	81068693          	addi	a3,a3,-2032 # ffffffffc02029a8 <commands+0x778>
ffffffffc02011a0:	00001617          	auipc	a2,0x1
ffffffffc02011a4:	79860613          	addi	a2,a2,1944 # ffffffffc0202938 <commands+0x708>
ffffffffc02011a8:	0d300593          	li	a1,211
ffffffffc02011ac:	00001517          	auipc	a0,0x1
ffffffffc02011b0:	7a450513          	addi	a0,a0,1956 # ffffffffc0202950 <commands+0x720>
ffffffffc02011b4:	a22ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert((p2 = alloc_page()) != NULL);
ffffffffc02011b8:	00002697          	auipc	a3,0x2
ffffffffc02011bc:	81068693          	addi	a3,a3,-2032 # ffffffffc02029c8 <commands+0x798>
ffffffffc02011c0:	00001617          	auipc	a2,0x1
ffffffffc02011c4:	77860613          	addi	a2,a2,1912 # ffffffffc0202938 <commands+0x708>
ffffffffc02011c8:	0bb00593          	li	a1,187
ffffffffc02011cc:	00001517          	auipc	a0,0x1
ffffffffc02011d0:	78450513          	addi	a0,a0,1924 # ffffffffc0202950 <commands+0x720>
ffffffffc02011d4:	a02ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(count == 0);
ffffffffc02011d8:	00002697          	auipc	a3,0x2
ffffffffc02011dc:	a9868693          	addi	a3,a3,-1384 # ffffffffc0202c70 <commands+0xa40>
ffffffffc02011e0:	00001617          	auipc	a2,0x1
ffffffffc02011e4:	75860613          	addi	a2,a2,1880 # ffffffffc0202938 <commands+0x708>
ffffffffc02011e8:	12500593          	li	a1,293
ffffffffc02011ec:	00001517          	auipc	a0,0x1
ffffffffc02011f0:	76450513          	addi	a0,a0,1892 # ffffffffc0202950 <commands+0x720>
ffffffffc02011f4:	9e2ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(nr_free == 0);
ffffffffc02011f8:	00002697          	auipc	a3,0x2
ffffffffc02011fc:	91868693          	addi	a3,a3,-1768 # ffffffffc0202b10 <commands+0x8e0>
ffffffffc0201200:	00001617          	auipc	a2,0x1
ffffffffc0201204:	73860613          	addi	a2,a2,1848 # ffffffffc0202938 <commands+0x708>
ffffffffc0201208:	11a00593          	li	a1,282
ffffffffc020120c:	00001517          	auipc	a0,0x1
ffffffffc0201210:	74450513          	addi	a0,a0,1860 # ffffffffc0202950 <commands+0x720>
ffffffffc0201214:	9c2ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201218:	00002697          	auipc	a3,0x2
ffffffffc020121c:	89868693          	addi	a3,a3,-1896 # ffffffffc0202ab0 <commands+0x880>
ffffffffc0201220:	00001617          	auipc	a2,0x1
ffffffffc0201224:	71860613          	addi	a2,a2,1816 # ffffffffc0202938 <commands+0x708>
ffffffffc0201228:	11800593          	li	a1,280
ffffffffc020122c:	00001517          	auipc	a0,0x1
ffffffffc0201230:	72450513          	addi	a0,a0,1828 # ffffffffc0202950 <commands+0x720>
ffffffffc0201234:	9a2ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(page2pa(p1) < npage * PGSIZE);
ffffffffc0201238:	00002697          	auipc	a3,0x2
ffffffffc020123c:	83868693          	addi	a3,a3,-1992 # ffffffffc0202a70 <commands+0x840>
ffffffffc0201240:	00001617          	auipc	a2,0x1
ffffffffc0201244:	6f860613          	addi	a2,a2,1784 # ffffffffc0202938 <commands+0x708>
ffffffffc0201248:	0c100593          	li	a1,193
ffffffffc020124c:	00001517          	auipc	a0,0x1
ffffffffc0201250:	70450513          	addi	a0,a0,1796 # ffffffffc0202950 <commands+0x720>
ffffffffc0201254:	982ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert((p0 = alloc_pages(2)) == p2 + 1);
ffffffffc0201258:	00002697          	auipc	a3,0x2
ffffffffc020125c:	9d868693          	addi	a3,a3,-1576 # ffffffffc0202c30 <commands+0xa00>
ffffffffc0201260:	00001617          	auipc	a2,0x1
ffffffffc0201264:	6d860613          	addi	a2,a2,1752 # ffffffffc0202938 <commands+0x708>
ffffffffc0201268:	11200593          	li	a1,274
ffffffffc020126c:	00001517          	auipc	a0,0x1
ffffffffc0201270:	6e450513          	addi	a0,a0,1764 # ffffffffc0202950 <commands+0x720>
ffffffffc0201274:	962ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert((p0 = alloc_page()) == p2 - 1);
ffffffffc0201278:	00002697          	auipc	a3,0x2
ffffffffc020127c:	99868693          	addi	a3,a3,-1640 # ffffffffc0202c10 <commands+0x9e0>
ffffffffc0201280:	00001617          	auipc	a2,0x1
ffffffffc0201284:	6b860613          	addi	a2,a2,1720 # ffffffffc0202938 <commands+0x708>
ffffffffc0201288:	11000593          	li	a1,272
ffffffffc020128c:	00001517          	auipc	a0,0x1
ffffffffc0201290:	6c450513          	addi	a0,a0,1732 # ffffffffc0202950 <commands+0x720>
ffffffffc0201294:	942ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(PageProperty(p1) && p1->property == 3);
ffffffffc0201298:	00002697          	auipc	a3,0x2
ffffffffc020129c:	95068693          	addi	a3,a3,-1712 # ffffffffc0202be8 <commands+0x9b8>
ffffffffc02012a0:	00001617          	auipc	a2,0x1
ffffffffc02012a4:	69860613          	addi	a2,a2,1688 # ffffffffc0202938 <commands+0x708>
ffffffffc02012a8:	10e00593          	li	a1,270
ffffffffc02012ac:	00001517          	auipc	a0,0x1
ffffffffc02012b0:	6a450513          	addi	a0,a0,1700 # ffffffffc0202950 <commands+0x720>
ffffffffc02012b4:	922ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(PageProperty(p0) && p0->property == 1);
ffffffffc02012b8:	00002697          	auipc	a3,0x2
ffffffffc02012bc:	90868693          	addi	a3,a3,-1784 # ffffffffc0202bc0 <commands+0x990>
ffffffffc02012c0:	00001617          	auipc	a2,0x1
ffffffffc02012c4:	67860613          	addi	a2,a2,1656 # ffffffffc0202938 <commands+0x708>
ffffffffc02012c8:	10d00593          	li	a1,269
ffffffffc02012cc:	00001517          	auipc	a0,0x1
ffffffffc02012d0:	68450513          	addi	a0,a0,1668 # ffffffffc0202950 <commands+0x720>
ffffffffc02012d4:	902ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(p0 + 2 == p1);
ffffffffc02012d8:	00002697          	auipc	a3,0x2
ffffffffc02012dc:	8d868693          	addi	a3,a3,-1832 # ffffffffc0202bb0 <commands+0x980>
ffffffffc02012e0:	00001617          	auipc	a2,0x1
ffffffffc02012e4:	65860613          	addi	a2,a2,1624 # ffffffffc0202938 <commands+0x708>
ffffffffc02012e8:	10800593          	li	a1,264
ffffffffc02012ec:	00001517          	auipc	a0,0x1
ffffffffc02012f0:	66450513          	addi	a0,a0,1636 # ffffffffc0202950 <commands+0x720>
ffffffffc02012f4:	8e2ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(alloc_page() == NULL);
ffffffffc02012f8:	00001697          	auipc	a3,0x1
ffffffffc02012fc:	7b868693          	addi	a3,a3,1976 # ffffffffc0202ab0 <commands+0x880>
ffffffffc0201300:	00001617          	auipc	a2,0x1
ffffffffc0201304:	63860613          	addi	a2,a2,1592 # ffffffffc0202938 <commands+0x708>
ffffffffc0201308:	10700593          	li	a1,263
ffffffffc020130c:	00001517          	auipc	a0,0x1
ffffffffc0201310:	64450513          	addi	a0,a0,1604 # ffffffffc0202950 <commands+0x720>
ffffffffc0201314:	8c2ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert((p1 = alloc_pages(3)) != NULL);
ffffffffc0201318:	00002697          	auipc	a3,0x2
ffffffffc020131c:	87868693          	addi	a3,a3,-1928 # ffffffffc0202b90 <commands+0x960>
ffffffffc0201320:	00001617          	auipc	a2,0x1
ffffffffc0201324:	61860613          	addi	a2,a2,1560 # ffffffffc0202938 <commands+0x708>
ffffffffc0201328:	10600593          	li	a1,262
ffffffffc020132c:	00001517          	auipc	a0,0x1
ffffffffc0201330:	62450513          	addi	a0,a0,1572 # ffffffffc0202950 <commands+0x720>
ffffffffc0201334:	8a2ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(PageProperty(p0 + 2) && p0[2].property == 3);
ffffffffc0201338:	00002697          	auipc	a3,0x2
ffffffffc020133c:	82868693          	addi	a3,a3,-2008 # ffffffffc0202b60 <commands+0x930>
ffffffffc0201340:	00001617          	auipc	a2,0x1
ffffffffc0201344:	5f860613          	addi	a2,a2,1528 # ffffffffc0202938 <commands+0x708>
ffffffffc0201348:	10500593          	li	a1,261
ffffffffc020134c:	00001517          	auipc	a0,0x1
ffffffffc0201350:	60450513          	addi	a0,a0,1540 # ffffffffc0202950 <commands+0x720>
ffffffffc0201354:	882ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(alloc_pages(4) == NULL);
ffffffffc0201358:	00001697          	auipc	a3,0x1
ffffffffc020135c:	7f068693          	addi	a3,a3,2032 # ffffffffc0202b48 <commands+0x918>
ffffffffc0201360:	00001617          	auipc	a2,0x1
ffffffffc0201364:	5d860613          	addi	a2,a2,1496 # ffffffffc0202938 <commands+0x708>
ffffffffc0201368:	10400593          	li	a1,260
ffffffffc020136c:	00001517          	auipc	a0,0x1
ffffffffc0201370:	5e450513          	addi	a0,a0,1508 # ffffffffc0202950 <commands+0x720>
ffffffffc0201374:	862ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(alloc_page() == NULL);
ffffffffc0201378:	00001697          	auipc	a3,0x1
ffffffffc020137c:	73868693          	addi	a3,a3,1848 # ffffffffc0202ab0 <commands+0x880>
ffffffffc0201380:	00001617          	auipc	a2,0x1
ffffffffc0201384:	5b860613          	addi	a2,a2,1464 # ffffffffc0202938 <commands+0x708>
ffffffffc0201388:	0fe00593          	li	a1,254
ffffffffc020138c:	00001517          	auipc	a0,0x1
ffffffffc0201390:	5c450513          	addi	a0,a0,1476 # ffffffffc0202950 <commands+0x720>
ffffffffc0201394:	842ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(!PageProperty(p0));
ffffffffc0201398:	00001697          	auipc	a3,0x1
ffffffffc020139c:	79868693          	addi	a3,a3,1944 # ffffffffc0202b30 <commands+0x900>
ffffffffc02013a0:	00001617          	auipc	a2,0x1
ffffffffc02013a4:	59860613          	addi	a2,a2,1432 # ffffffffc0202938 <commands+0x708>
ffffffffc02013a8:	0f900593          	li	a1,249
ffffffffc02013ac:	00001517          	auipc	a0,0x1
ffffffffc02013b0:	5a450513          	addi	a0,a0,1444 # ffffffffc0202950 <commands+0x720>
ffffffffc02013b4:	822ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert((p0 = alloc_pages(5)) != NULL);
ffffffffc02013b8:	00002697          	auipc	a3,0x2
ffffffffc02013bc:	89868693          	addi	a3,a3,-1896 # ffffffffc0202c50 <commands+0xa20>
ffffffffc02013c0:	00001617          	auipc	a2,0x1
ffffffffc02013c4:	57860613          	addi	a2,a2,1400 # ffffffffc0202938 <commands+0x708>
ffffffffc02013c8:	11700593          	li	a1,279
ffffffffc02013cc:	00001517          	auipc	a0,0x1
ffffffffc02013d0:	58450513          	addi	a0,a0,1412 # ffffffffc0202950 <commands+0x720>
ffffffffc02013d4:	802ff0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(total == 0);
ffffffffc02013d8:	00002697          	auipc	a3,0x2
ffffffffc02013dc:	8a868693          	addi	a3,a3,-1880 # ffffffffc0202c80 <commands+0xa50>
ffffffffc02013e0:	00001617          	auipc	a2,0x1
ffffffffc02013e4:	55860613          	addi	a2,a2,1368 # ffffffffc0202938 <commands+0x708>
ffffffffc02013e8:	12600593          	li	a1,294
ffffffffc02013ec:	00001517          	auipc	a0,0x1
ffffffffc02013f0:	56450513          	addi	a0,a0,1380 # ffffffffc0202950 <commands+0x720>
ffffffffc02013f4:	fe3fe0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(total == nr_free_pages());
ffffffffc02013f8:	00001697          	auipc	a3,0x1
ffffffffc02013fc:	57068693          	addi	a3,a3,1392 # ffffffffc0202968 <commands+0x738>
ffffffffc0201400:	00001617          	auipc	a2,0x1
ffffffffc0201404:	53860613          	addi	a2,a2,1336 # ffffffffc0202938 <commands+0x708>
ffffffffc0201408:	0f300593          	li	a1,243
ffffffffc020140c:	00001517          	auipc	a0,0x1
ffffffffc0201410:	54450513          	addi	a0,a0,1348 # ffffffffc0202950 <commands+0x720>
ffffffffc0201414:	fc3fe0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert((p1 = alloc_page()) != NULL);
ffffffffc0201418:	00001697          	auipc	a3,0x1
ffffffffc020141c:	59068693          	addi	a3,a3,1424 # ffffffffc02029a8 <commands+0x778>
ffffffffc0201420:	00001617          	auipc	a2,0x1
ffffffffc0201424:	51860613          	addi	a2,a2,1304 # ffffffffc0202938 <commands+0x708>
ffffffffc0201428:	0ba00593          	li	a1,186
ffffffffc020142c:	00001517          	auipc	a0,0x1
ffffffffc0201430:	52450513          	addi	a0,a0,1316 # ffffffffc0202950 <commands+0x720>
ffffffffc0201434:	fa3fe0ef          	jal	ra,ffffffffc02003d6 <__panic>

ffffffffc0201438 <default_free_pages>:
default_free_pages(struct Page *base, size_t n) {
ffffffffc0201438:	1141                	addi	sp,sp,-16
ffffffffc020143a:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc020143c:	14058a63          	beqz	a1,ffffffffc0201590 <default_free_pages+0x158>
    for (; p != base + n; p ++) {
ffffffffc0201440:	00259693          	slli	a3,a1,0x2
ffffffffc0201444:	96ae                	add	a3,a3,a1
ffffffffc0201446:	068e                	slli	a3,a3,0x3
ffffffffc0201448:	96aa                	add	a3,a3,a0
ffffffffc020144a:	87aa                	mv	a5,a0
ffffffffc020144c:	02d50263          	beq	a0,a3,ffffffffc0201470 <default_free_pages+0x38>
ffffffffc0201450:	6798                	ld	a4,8(a5)
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc0201452:	8b05                	andi	a4,a4,1
ffffffffc0201454:	10071e63          	bnez	a4,ffffffffc0201570 <default_free_pages+0x138>
ffffffffc0201458:	6798                	ld	a4,8(a5)
ffffffffc020145a:	8b09                	andi	a4,a4,2
ffffffffc020145c:	10071a63          	bnez	a4,ffffffffc0201570 <default_free_pages+0x138>
        p->flags = 0;
ffffffffc0201460:	0007b423          	sd	zero,8(a5)



static inline int page_ref(struct Page *page) { return page->ref; }

static inline void set_page_ref(struct Page *page, int val) { page->ref = val; }
ffffffffc0201464:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p ++) {
ffffffffc0201468:	02878793          	addi	a5,a5,40
ffffffffc020146c:	fed792e3          	bne	a5,a3,ffffffffc0201450 <default_free_pages+0x18>
    base->property = n;
ffffffffc0201470:	2581                	sext.w	a1,a1
ffffffffc0201472:	c90c                	sw	a1,16(a0)
    SetPageProperty(base);
ffffffffc0201474:	00850893          	addi	a7,a0,8
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201478:	4789                	li	a5,2
ffffffffc020147a:	40f8b02f          	amoor.d	zero,a5,(a7)
    nr_free += n;
ffffffffc020147e:	00006697          	auipc	a3,0x6
ffffffffc0201482:	baa68693          	addi	a3,a3,-1110 # ffffffffc0207028 <free_area>
ffffffffc0201486:	4a98                	lw	a4,16(a3)
    return list->next == list;
ffffffffc0201488:	669c                	ld	a5,8(a3)
        list_add(&free_list, &(base->page_link));
ffffffffc020148a:	01850613          	addi	a2,a0,24
    nr_free += n;
ffffffffc020148e:	9db9                	addw	a1,a1,a4
ffffffffc0201490:	ca8c                	sw	a1,16(a3)
    if (list_empty(&free_list)) {
ffffffffc0201492:	0ad78863          	beq	a5,a3,ffffffffc0201542 <default_free_pages+0x10a>
            struct Page* page = le2page(le, page_link);
ffffffffc0201496:	fe878713          	addi	a4,a5,-24
ffffffffc020149a:	0006b803          	ld	a6,0(a3)
    if (list_empty(&free_list)) {
ffffffffc020149e:	4581                	li	a1,0
            if (base < page) {
ffffffffc02014a0:	00e56a63          	bltu	a0,a4,ffffffffc02014b4 <default_free_pages+0x7c>
    return listelm->next;
ffffffffc02014a4:	6798                	ld	a4,8(a5)
            } else if (list_next(le) == &free_list) {
ffffffffc02014a6:	06d70263          	beq	a4,a3,ffffffffc020150a <default_free_pages+0xd2>
    for (; p != base + n; p ++) {
ffffffffc02014aa:	87ba                	mv	a5,a4
            struct Page* page = le2page(le, page_link);
ffffffffc02014ac:	fe878713          	addi	a4,a5,-24
            if (base < page) {
ffffffffc02014b0:	fee57ae3          	bgeu	a0,a4,ffffffffc02014a4 <default_free_pages+0x6c>
ffffffffc02014b4:	c199                	beqz	a1,ffffffffc02014ba <default_free_pages+0x82>
ffffffffc02014b6:	0106b023          	sd	a6,0(a3)
    __list_add(elm, listelm->prev, listelm);
ffffffffc02014ba:	6398                	ld	a4,0(a5)
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_add(list_entry_t *elm, list_entry_t *prev, list_entry_t *next) {
    prev->next = next->prev = elm;
ffffffffc02014bc:	e390                	sd	a2,0(a5)
ffffffffc02014be:	e710                	sd	a2,8(a4)
    elm->next = next;
ffffffffc02014c0:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc02014c2:	ed18                	sd	a4,24(a0)
    if (le != &free_list) {
ffffffffc02014c4:	02d70063          	beq	a4,a3,ffffffffc02014e4 <default_free_pages+0xac>
        if (p + p->property == base) {
ffffffffc02014c8:	ff872803          	lw	a6,-8(a4)
        p = le2page(le, page_link);
ffffffffc02014cc:	fe870593          	addi	a1,a4,-24
        if (p + p->property == base) {
ffffffffc02014d0:	02081613          	slli	a2,a6,0x20
ffffffffc02014d4:	9201                	srli	a2,a2,0x20
ffffffffc02014d6:	00261793          	slli	a5,a2,0x2
ffffffffc02014da:	97b2                	add	a5,a5,a2
ffffffffc02014dc:	078e                	slli	a5,a5,0x3
ffffffffc02014de:	97ae                	add	a5,a5,a1
ffffffffc02014e0:	02f50f63          	beq	a0,a5,ffffffffc020151e <default_free_pages+0xe6>
    return listelm->next;
ffffffffc02014e4:	7118                	ld	a4,32(a0)
    if (le != &free_list) {
ffffffffc02014e6:	00d70f63          	beq	a4,a3,ffffffffc0201504 <default_free_pages+0xcc>
        if (base + base->property == p) {
ffffffffc02014ea:	490c                	lw	a1,16(a0)
        p = le2page(le, page_link);
ffffffffc02014ec:	fe870693          	addi	a3,a4,-24
        if (base + base->property == p) {
ffffffffc02014f0:	02059613          	slli	a2,a1,0x20
ffffffffc02014f4:	9201                	srli	a2,a2,0x20
ffffffffc02014f6:	00261793          	slli	a5,a2,0x2
ffffffffc02014fa:	97b2                	add	a5,a5,a2
ffffffffc02014fc:	078e                	slli	a5,a5,0x3
ffffffffc02014fe:	97aa                	add	a5,a5,a0
ffffffffc0201500:	04f68863          	beq	a3,a5,ffffffffc0201550 <default_free_pages+0x118>
}
ffffffffc0201504:	60a2                	ld	ra,8(sp)
ffffffffc0201506:	0141                	addi	sp,sp,16
ffffffffc0201508:	8082                	ret
    prev->next = next->prev = elm;
ffffffffc020150a:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc020150c:	f114                	sd	a3,32(a0)
    return listelm->next;
ffffffffc020150e:	6798                	ld	a4,8(a5)
    elm->prev = prev;
ffffffffc0201510:	ed1c                	sd	a5,24(a0)
        while ((le = list_next(le)) != &free_list) {
ffffffffc0201512:	02d70563          	beq	a4,a3,ffffffffc020153c <default_free_pages+0x104>
    prev->next = next->prev = elm;
ffffffffc0201516:	8832                	mv	a6,a2
ffffffffc0201518:	4585                	li	a1,1
    for (; p != base + n; p ++) {
ffffffffc020151a:	87ba                	mv	a5,a4
ffffffffc020151c:	bf41                	j	ffffffffc02014ac <default_free_pages+0x74>
            p->property += base->property;
ffffffffc020151e:	491c                	lw	a5,16(a0)
ffffffffc0201520:	0107883b          	addw	a6,a5,a6
ffffffffc0201524:	ff072c23          	sw	a6,-8(a4)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc0201528:	57f5                	li	a5,-3
ffffffffc020152a:	60f8b02f          	amoand.d	zero,a5,(a7)
    __list_del(listelm->prev, listelm->next);
ffffffffc020152e:	6d10                	ld	a2,24(a0)
ffffffffc0201530:	711c                	ld	a5,32(a0)
            base = p;
ffffffffc0201532:	852e                	mv	a0,a1
 * This is only for internal list manipulation where we know
 * the prev/next entries already!
 * */
static inline void
__list_del(list_entry_t *prev, list_entry_t *next) {
    prev->next = next;
ffffffffc0201534:	e61c                	sd	a5,8(a2)
    return listelm->next;
ffffffffc0201536:	6718                	ld	a4,8(a4)
    next->prev = prev;
ffffffffc0201538:	e390                	sd	a2,0(a5)
ffffffffc020153a:	b775                	j	ffffffffc02014e6 <default_free_pages+0xae>
ffffffffc020153c:	e290                	sd	a2,0(a3)
        while ((le = list_next(le)) != &free_list) {
ffffffffc020153e:	873e                	mv	a4,a5
ffffffffc0201540:	b761                	j	ffffffffc02014c8 <default_free_pages+0x90>
}
ffffffffc0201542:	60a2                	ld	ra,8(sp)
    prev->next = next->prev = elm;
ffffffffc0201544:	e390                	sd	a2,0(a5)
ffffffffc0201546:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc0201548:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc020154a:	ed1c                	sd	a5,24(a0)
ffffffffc020154c:	0141                	addi	sp,sp,16
ffffffffc020154e:	8082                	ret
            base->property += p->property;
ffffffffc0201550:	ff872783          	lw	a5,-8(a4)
ffffffffc0201554:	ff070693          	addi	a3,a4,-16
ffffffffc0201558:	9dbd                	addw	a1,a1,a5
ffffffffc020155a:	c90c                	sw	a1,16(a0)
ffffffffc020155c:	57f5                	li	a5,-3
ffffffffc020155e:	60f6b02f          	amoand.d	zero,a5,(a3)
    __list_del(listelm->prev, listelm->next);
ffffffffc0201562:	6314                	ld	a3,0(a4)
ffffffffc0201564:	671c                	ld	a5,8(a4)
}
ffffffffc0201566:	60a2                	ld	ra,8(sp)
    prev->next = next;
ffffffffc0201568:	e69c                	sd	a5,8(a3)
    next->prev = prev;
ffffffffc020156a:	e394                	sd	a3,0(a5)
ffffffffc020156c:	0141                	addi	sp,sp,16
ffffffffc020156e:	8082                	ret
        assert(!PageReserved(p) && !PageProperty(p));
ffffffffc0201570:	00001697          	auipc	a3,0x1
ffffffffc0201574:	72868693          	addi	a3,a3,1832 # ffffffffc0202c98 <commands+0xa68>
ffffffffc0201578:	00001617          	auipc	a2,0x1
ffffffffc020157c:	3c060613          	addi	a2,a2,960 # ffffffffc0202938 <commands+0x708>
ffffffffc0201580:	08300593          	li	a1,131
ffffffffc0201584:	00001517          	auipc	a0,0x1
ffffffffc0201588:	3cc50513          	addi	a0,a0,972 # ffffffffc0202950 <commands+0x720>
ffffffffc020158c:	e4bfe0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(n > 0);
ffffffffc0201590:	00001697          	auipc	a3,0x1
ffffffffc0201594:	70068693          	addi	a3,a3,1792 # ffffffffc0202c90 <commands+0xa60>
ffffffffc0201598:	00001617          	auipc	a2,0x1
ffffffffc020159c:	3a060613          	addi	a2,a2,928 # ffffffffc0202938 <commands+0x708>
ffffffffc02015a0:	08000593          	li	a1,128
ffffffffc02015a4:	00001517          	auipc	a0,0x1
ffffffffc02015a8:	3ac50513          	addi	a0,a0,940 # ffffffffc0202950 <commands+0x720>
ffffffffc02015ac:	e2bfe0ef          	jal	ra,ffffffffc02003d6 <__panic>

ffffffffc02015b0 <default_alloc_pages>:
    assert(n > 0);
ffffffffc02015b0:	c959                	beqz	a0,ffffffffc0201646 <default_alloc_pages+0x96>
    if (n > nr_free) {
ffffffffc02015b2:	00006597          	auipc	a1,0x6
ffffffffc02015b6:	a7658593          	addi	a1,a1,-1418 # ffffffffc0207028 <free_area>
ffffffffc02015ba:	0105a803          	lw	a6,16(a1)
ffffffffc02015be:	862a                	mv	a2,a0
ffffffffc02015c0:	02081793          	slli	a5,a6,0x20
ffffffffc02015c4:	9381                	srli	a5,a5,0x20
ffffffffc02015c6:	00a7ee63          	bltu	a5,a0,ffffffffc02015e2 <default_alloc_pages+0x32>
    list_entry_t *le = &free_list;
ffffffffc02015ca:	87ae                	mv	a5,a1
ffffffffc02015cc:	a801                	j	ffffffffc02015dc <default_alloc_pages+0x2c>
        if (p->property >= n) {
ffffffffc02015ce:	ff87a703          	lw	a4,-8(a5)
ffffffffc02015d2:	02071693          	slli	a3,a4,0x20
ffffffffc02015d6:	9281                	srli	a3,a3,0x20
ffffffffc02015d8:	00c6f763          	bgeu	a3,a2,ffffffffc02015e6 <default_alloc_pages+0x36>
    return listelm->next;
ffffffffc02015dc:	679c                	ld	a5,8(a5)
    while ((le = list_next(le)) != &free_list) {
ffffffffc02015de:	feb798e3          	bne	a5,a1,ffffffffc02015ce <default_alloc_pages+0x1e>
        return NULL;
ffffffffc02015e2:	4501                	li	a0,0
}
ffffffffc02015e4:	8082                	ret
    return listelm->prev;
ffffffffc02015e6:	0007b883          	ld	a7,0(a5)
    __list_del(listelm->prev, listelm->next);
ffffffffc02015ea:	0087b303          	ld	t1,8(a5)
        struct Page *p = le2page(le, page_link);
ffffffffc02015ee:	fe878513          	addi	a0,a5,-24
            p->property = page->property - n;
ffffffffc02015f2:	00060e1b          	sext.w	t3,a2
    prev->next = next;
ffffffffc02015f6:	0068b423          	sd	t1,8(a7)
    next->prev = prev;
ffffffffc02015fa:	01133023          	sd	a7,0(t1)
        if (page->property > n) {
ffffffffc02015fe:	02d67b63          	bgeu	a2,a3,ffffffffc0201634 <default_alloc_pages+0x84>
            struct Page *p = page + n;
ffffffffc0201602:	00261693          	slli	a3,a2,0x2
ffffffffc0201606:	96b2                	add	a3,a3,a2
ffffffffc0201608:	068e                	slli	a3,a3,0x3
ffffffffc020160a:	96aa                	add	a3,a3,a0
            p->property = page->property - n;
ffffffffc020160c:	41c7073b          	subw	a4,a4,t3
ffffffffc0201610:	ca98                	sw	a4,16(a3)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc0201612:	00868613          	addi	a2,a3,8
ffffffffc0201616:	4709                	li	a4,2
ffffffffc0201618:	40e6302f          	amoor.d	zero,a4,(a2)
    __list_add(elm, listelm, listelm->next);
ffffffffc020161c:	0088b703          	ld	a4,8(a7)
            list_add(prev, &(p->page_link));
ffffffffc0201620:	01868613          	addi	a2,a3,24
        nr_free -= n;
ffffffffc0201624:	0105a803          	lw	a6,16(a1)
    prev->next = next->prev = elm;
ffffffffc0201628:	e310                	sd	a2,0(a4)
ffffffffc020162a:	00c8b423          	sd	a2,8(a7)
    elm->next = next;
ffffffffc020162e:	f298                	sd	a4,32(a3)
    elm->prev = prev;
ffffffffc0201630:	0116bc23          	sd	a7,24(a3)
ffffffffc0201634:	41c8083b          	subw	a6,a6,t3
ffffffffc0201638:	0105a823          	sw	a6,16(a1)
    __op_bit(and, __NOT, nr, ((volatile unsigned long *)addr));
ffffffffc020163c:	5775                	li	a4,-3
ffffffffc020163e:	17c1                	addi	a5,a5,-16
ffffffffc0201640:	60e7b02f          	amoand.d	zero,a4,(a5)
}
ffffffffc0201644:	8082                	ret
default_alloc_pages(size_t n) {
ffffffffc0201646:	1141                	addi	sp,sp,-16
    assert(n > 0);
ffffffffc0201648:	00001697          	auipc	a3,0x1
ffffffffc020164c:	64868693          	addi	a3,a3,1608 # ffffffffc0202c90 <commands+0xa60>
ffffffffc0201650:	00001617          	auipc	a2,0x1
ffffffffc0201654:	2e860613          	addi	a2,a2,744 # ffffffffc0202938 <commands+0x708>
ffffffffc0201658:	06200593          	li	a1,98
ffffffffc020165c:	00001517          	auipc	a0,0x1
ffffffffc0201660:	2f450513          	addi	a0,a0,756 # ffffffffc0202950 <commands+0x720>
default_alloc_pages(size_t n) {
ffffffffc0201664:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc0201666:	d71fe0ef          	jal	ra,ffffffffc02003d6 <__panic>

ffffffffc020166a <default_init_memmap>:
default_init_memmap(struct Page *base, size_t n) {
ffffffffc020166a:	1141                	addi	sp,sp,-16
ffffffffc020166c:	e406                	sd	ra,8(sp)
    assert(n > 0);
ffffffffc020166e:	c9e1                	beqz	a1,ffffffffc020173e <default_init_memmap+0xd4>
    for (; p != base + n; p ++) {
ffffffffc0201670:	00259693          	slli	a3,a1,0x2
ffffffffc0201674:	96ae                	add	a3,a3,a1
ffffffffc0201676:	068e                	slli	a3,a3,0x3
ffffffffc0201678:	96aa                	add	a3,a3,a0
ffffffffc020167a:	87aa                	mv	a5,a0
ffffffffc020167c:	00d50f63          	beq	a0,a3,ffffffffc020169a <default_init_memmap+0x30>
    return (((*(volatile unsigned long *)addr) >> nr) & 1);
ffffffffc0201680:	6798                	ld	a4,8(a5)
        assert(PageReserved(p));
ffffffffc0201682:	8b05                	andi	a4,a4,1
ffffffffc0201684:	cf49                	beqz	a4,ffffffffc020171e <default_init_memmap+0xb4>
        p->flags = p->property = 0;
ffffffffc0201686:	0007a823          	sw	zero,16(a5)
ffffffffc020168a:	0007b423          	sd	zero,8(a5)
ffffffffc020168e:	0007a023          	sw	zero,0(a5)
    for (; p != base + n; p ++) {
ffffffffc0201692:	02878793          	addi	a5,a5,40
ffffffffc0201696:	fed795e3          	bne	a5,a3,ffffffffc0201680 <default_init_memmap+0x16>
    base->property = n;
ffffffffc020169a:	2581                	sext.w	a1,a1
ffffffffc020169c:	c90c                	sw	a1,16(a0)
    __op_bit(or, __NOP, nr, ((volatile unsigned long *)addr));
ffffffffc020169e:	4789                	li	a5,2
ffffffffc02016a0:	00850713          	addi	a4,a0,8
ffffffffc02016a4:	40f7302f          	amoor.d	zero,a5,(a4)
    nr_free += n;
ffffffffc02016a8:	00006697          	auipc	a3,0x6
ffffffffc02016ac:	98068693          	addi	a3,a3,-1664 # ffffffffc0207028 <free_area>
ffffffffc02016b0:	4a98                	lw	a4,16(a3)
    return list->next == list;
ffffffffc02016b2:	669c                	ld	a5,8(a3)
        list_add(&free_list, &(base->page_link));
ffffffffc02016b4:	01850613          	addi	a2,a0,24
    nr_free += n;
ffffffffc02016b8:	9db9                	addw	a1,a1,a4
ffffffffc02016ba:	ca8c                	sw	a1,16(a3)
    if (list_empty(&free_list)) {
ffffffffc02016bc:	04d78a63          	beq	a5,a3,ffffffffc0201710 <default_init_memmap+0xa6>
            struct Page* page = le2page(le, page_link);
ffffffffc02016c0:	fe878713          	addi	a4,a5,-24
ffffffffc02016c4:	0006b803          	ld	a6,0(a3)
    if (list_empty(&free_list)) {
ffffffffc02016c8:	4581                	li	a1,0
            if (base < page) {
ffffffffc02016ca:	00e56a63          	bltu	a0,a4,ffffffffc02016de <default_init_memmap+0x74>
    return listelm->next;
ffffffffc02016ce:	6798                	ld	a4,8(a5)
            } else if (list_next(le) == &free_list) {
ffffffffc02016d0:	02d70263          	beq	a4,a3,ffffffffc02016f4 <default_init_memmap+0x8a>
    for (; p != base + n; p ++) {
ffffffffc02016d4:	87ba                	mv	a5,a4
            struct Page* page = le2page(le, page_link);
ffffffffc02016d6:	fe878713          	addi	a4,a5,-24
            if (base < page) {
ffffffffc02016da:	fee57ae3          	bgeu	a0,a4,ffffffffc02016ce <default_init_memmap+0x64>
ffffffffc02016de:	c199                	beqz	a1,ffffffffc02016e4 <default_init_memmap+0x7a>
ffffffffc02016e0:	0106b023          	sd	a6,0(a3)
    __list_add(elm, listelm->prev, listelm);
ffffffffc02016e4:	6398                	ld	a4,0(a5)
}
ffffffffc02016e6:	60a2                	ld	ra,8(sp)
    prev->next = next->prev = elm;
ffffffffc02016e8:	e390                	sd	a2,0(a5)
ffffffffc02016ea:	e710                	sd	a2,8(a4)
    elm->next = next;
ffffffffc02016ec:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc02016ee:	ed18                	sd	a4,24(a0)
ffffffffc02016f0:	0141                	addi	sp,sp,16
ffffffffc02016f2:	8082                	ret
    prev->next = next->prev = elm;
ffffffffc02016f4:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc02016f6:	f114                	sd	a3,32(a0)
    return listelm->next;
ffffffffc02016f8:	6798                	ld	a4,8(a5)
    elm->prev = prev;
ffffffffc02016fa:	ed1c                	sd	a5,24(a0)
        while ((le = list_next(le)) != &free_list) {
ffffffffc02016fc:	00d70663          	beq	a4,a3,ffffffffc0201708 <default_init_memmap+0x9e>
    prev->next = next->prev = elm;
ffffffffc0201700:	8832                	mv	a6,a2
ffffffffc0201702:	4585                	li	a1,1
    for (; p != base + n; p ++) {
ffffffffc0201704:	87ba                	mv	a5,a4
ffffffffc0201706:	bfc1                	j	ffffffffc02016d6 <default_init_memmap+0x6c>
}
ffffffffc0201708:	60a2                	ld	ra,8(sp)
ffffffffc020170a:	e290                	sd	a2,0(a3)
ffffffffc020170c:	0141                	addi	sp,sp,16
ffffffffc020170e:	8082                	ret
ffffffffc0201710:	60a2                	ld	ra,8(sp)
ffffffffc0201712:	e390                	sd	a2,0(a5)
ffffffffc0201714:	e790                	sd	a2,8(a5)
    elm->next = next;
ffffffffc0201716:	f11c                	sd	a5,32(a0)
    elm->prev = prev;
ffffffffc0201718:	ed1c                	sd	a5,24(a0)
ffffffffc020171a:	0141                	addi	sp,sp,16
ffffffffc020171c:	8082                	ret
        assert(PageReserved(p));
ffffffffc020171e:	00001697          	auipc	a3,0x1
ffffffffc0201722:	5a268693          	addi	a3,a3,1442 # ffffffffc0202cc0 <commands+0xa90>
ffffffffc0201726:	00001617          	auipc	a2,0x1
ffffffffc020172a:	21260613          	addi	a2,a2,530 # ffffffffc0202938 <commands+0x708>
ffffffffc020172e:	04900593          	li	a1,73
ffffffffc0201732:	00001517          	auipc	a0,0x1
ffffffffc0201736:	21e50513          	addi	a0,a0,542 # ffffffffc0202950 <commands+0x720>
ffffffffc020173a:	c9dfe0ef          	jal	ra,ffffffffc02003d6 <__panic>
    assert(n > 0);
ffffffffc020173e:	00001697          	auipc	a3,0x1
ffffffffc0201742:	55268693          	addi	a3,a3,1362 # ffffffffc0202c90 <commands+0xa60>
ffffffffc0201746:	00001617          	auipc	a2,0x1
ffffffffc020174a:	1f260613          	addi	a2,a2,498 # ffffffffc0202938 <commands+0x708>
ffffffffc020174e:	04600593          	li	a1,70
ffffffffc0201752:	00001517          	auipc	a0,0x1
ffffffffc0201756:	1fe50513          	addi	a0,a0,510 # ffffffffc0202950 <commands+0x720>
ffffffffc020175a:	c7dfe0ef          	jal	ra,ffffffffc02003d6 <__panic>

ffffffffc020175e <alloc_pages>:
#include <defs.h>
#include <intr.h>
#include <riscv.h>

static inline bool __intr_save(void) {
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc020175e:	100027f3          	csrr	a5,sstatus
ffffffffc0201762:	8b89                	andi	a5,a5,2
ffffffffc0201764:	e799                	bnez	a5,ffffffffc0201772 <alloc_pages+0x14>
struct Page *alloc_pages(size_t n) {
    struct Page *page = NULL;
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        page = pmm_manager->alloc_pages(n);
ffffffffc0201766:	00006797          	auipc	a5,0x6
ffffffffc020176a:	d127b783          	ld	a5,-750(a5) # ffffffffc0207478 <pmm_manager>
ffffffffc020176e:	6f9c                	ld	a5,24(a5)
ffffffffc0201770:	8782                	jr	a5
struct Page *alloc_pages(size_t n) {
ffffffffc0201772:	1141                	addi	sp,sp,-16
ffffffffc0201774:	e406                	sd	ra,8(sp)
ffffffffc0201776:	e022                	sd	s0,0(sp)
ffffffffc0201778:	842a                	mv	s0,a0
        intr_disable();
ffffffffc020177a:	8beff0ef          	jal	ra,ffffffffc0200838 <intr_disable>
        page = pmm_manager->alloc_pages(n);
ffffffffc020177e:	00006797          	auipc	a5,0x6
ffffffffc0201782:	cfa7b783          	ld	a5,-774(a5) # ffffffffc0207478 <pmm_manager>
ffffffffc0201786:	6f9c                	ld	a5,24(a5)
ffffffffc0201788:	8522                	mv	a0,s0
ffffffffc020178a:	9782                	jalr	a5
ffffffffc020178c:	842a                	mv	s0,a0
    return 0;
}

static inline void __intr_restore(bool flag) {
    if (flag) {
        intr_enable();
ffffffffc020178e:	8a4ff0ef          	jal	ra,ffffffffc0200832 <intr_enable>
    }
    local_intr_restore(intr_flag);
    return page;
}
ffffffffc0201792:	60a2                	ld	ra,8(sp)
ffffffffc0201794:	8522                	mv	a0,s0
ffffffffc0201796:	6402                	ld	s0,0(sp)
ffffffffc0201798:	0141                	addi	sp,sp,16
ffffffffc020179a:	8082                	ret

ffffffffc020179c <free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc020179c:	100027f3          	csrr	a5,sstatus
ffffffffc02017a0:	8b89                	andi	a5,a5,2
ffffffffc02017a2:	e799                	bnez	a5,ffffffffc02017b0 <free_pages+0x14>
// free_pages - call pmm->free_pages to free a continuous n*PAGESIZE memory
void free_pages(struct Page *base, size_t n) {
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        pmm_manager->free_pages(base, n);
ffffffffc02017a4:	00006797          	auipc	a5,0x6
ffffffffc02017a8:	cd47b783          	ld	a5,-812(a5) # ffffffffc0207478 <pmm_manager>
ffffffffc02017ac:	739c                	ld	a5,32(a5)
ffffffffc02017ae:	8782                	jr	a5
void free_pages(struct Page *base, size_t n) {
ffffffffc02017b0:	1101                	addi	sp,sp,-32
ffffffffc02017b2:	ec06                	sd	ra,24(sp)
ffffffffc02017b4:	e822                	sd	s0,16(sp)
ffffffffc02017b6:	e426                	sd	s1,8(sp)
ffffffffc02017b8:	842a                	mv	s0,a0
ffffffffc02017ba:	84ae                	mv	s1,a1
        intr_disable();
ffffffffc02017bc:	87cff0ef          	jal	ra,ffffffffc0200838 <intr_disable>
        pmm_manager->free_pages(base, n);
ffffffffc02017c0:	00006797          	auipc	a5,0x6
ffffffffc02017c4:	cb87b783          	ld	a5,-840(a5) # ffffffffc0207478 <pmm_manager>
ffffffffc02017c8:	739c                	ld	a5,32(a5)
ffffffffc02017ca:	85a6                	mv	a1,s1
ffffffffc02017cc:	8522                	mv	a0,s0
ffffffffc02017ce:	9782                	jalr	a5
    }
    local_intr_restore(intr_flag);
}
ffffffffc02017d0:	6442                	ld	s0,16(sp)
ffffffffc02017d2:	60e2                	ld	ra,24(sp)
ffffffffc02017d4:	64a2                	ld	s1,8(sp)
ffffffffc02017d6:	6105                	addi	sp,sp,32
        intr_enable();
ffffffffc02017d8:	85aff06f          	j	ffffffffc0200832 <intr_enable>

ffffffffc02017dc <nr_free_pages>:
    if (read_csr(sstatus) & SSTATUS_SIE) {
ffffffffc02017dc:	100027f3          	csrr	a5,sstatus
ffffffffc02017e0:	8b89                	andi	a5,a5,2
ffffffffc02017e2:	e799                	bnez	a5,ffffffffc02017f0 <nr_free_pages+0x14>
size_t nr_free_pages(void) {
    size_t ret;
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        ret = pmm_manager->nr_free_pages();
ffffffffc02017e4:	00006797          	auipc	a5,0x6
ffffffffc02017e8:	c947b783          	ld	a5,-876(a5) # ffffffffc0207478 <pmm_manager>
ffffffffc02017ec:	779c                	ld	a5,40(a5)
ffffffffc02017ee:	8782                	jr	a5
size_t nr_free_pages(void) {
ffffffffc02017f0:	1141                	addi	sp,sp,-16
ffffffffc02017f2:	e406                	sd	ra,8(sp)
ffffffffc02017f4:	e022                	sd	s0,0(sp)
        intr_disable();
ffffffffc02017f6:	842ff0ef          	jal	ra,ffffffffc0200838 <intr_disable>
        ret = pmm_manager->nr_free_pages();
ffffffffc02017fa:	00006797          	auipc	a5,0x6
ffffffffc02017fe:	c7e7b783          	ld	a5,-898(a5) # ffffffffc0207478 <pmm_manager>
ffffffffc0201802:	779c                	ld	a5,40(a5)
ffffffffc0201804:	9782                	jalr	a5
ffffffffc0201806:	842a                	mv	s0,a0
        intr_enable();
ffffffffc0201808:	82aff0ef          	jal	ra,ffffffffc0200832 <intr_enable>
    }
    local_intr_restore(intr_flag);
    return ret;
}
ffffffffc020180c:	60a2                	ld	ra,8(sp)
ffffffffc020180e:	8522                	mv	a0,s0
ffffffffc0201810:	6402                	ld	s0,0(sp)
ffffffffc0201812:	0141                	addi	sp,sp,16
ffffffffc0201814:	8082                	ret

ffffffffc0201816 <pmm_init>:
    pmm_manager = &default_pmm_manager;
ffffffffc0201816:	00001797          	auipc	a5,0x1
ffffffffc020181a:	4d278793          	addi	a5,a5,1234 # ffffffffc0202ce8 <default_pmm_manager>
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc020181e:	638c                	ld	a1,0(a5)
        init_memmap(pa2page(mem_begin), (mem_end - mem_begin) / PGSIZE);
    }
}

/* pmm_init - initialize the physical memory management */
void pmm_init(void) {
ffffffffc0201820:	7179                	addi	sp,sp,-48
ffffffffc0201822:	f022                	sd	s0,32(sp)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0201824:	00001517          	auipc	a0,0x1
ffffffffc0201828:	4fc50513          	addi	a0,a0,1276 # ffffffffc0202d20 <default_pmm_manager+0x38>
    pmm_manager = &default_pmm_manager;
ffffffffc020182c:	00006417          	auipc	s0,0x6
ffffffffc0201830:	c4c40413          	addi	s0,s0,-948 # ffffffffc0207478 <pmm_manager>
void pmm_init(void) {
ffffffffc0201834:	f406                	sd	ra,40(sp)
ffffffffc0201836:	ec26                	sd	s1,24(sp)
ffffffffc0201838:	e44e                	sd	s3,8(sp)
ffffffffc020183a:	e84a                	sd	s2,16(sp)
ffffffffc020183c:	e052                	sd	s4,0(sp)
    pmm_manager = &default_pmm_manager;
ffffffffc020183e:	e01c                	sd	a5,0(s0)
    cprintf("memory management: %s\n", pmm_manager->name);
ffffffffc0201840:	89dfe0ef          	jal	ra,ffffffffc02000dc <cprintf>
    pmm_manager->init();
ffffffffc0201844:	601c                	ld	a5,0(s0)
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc0201846:	00006497          	auipc	s1,0x6
ffffffffc020184a:	c4a48493          	addi	s1,s1,-950 # ffffffffc0207490 <va_pa_offset>
    pmm_manager->init();
ffffffffc020184e:	679c                	ld	a5,8(a5)
ffffffffc0201850:	9782                	jalr	a5
    va_pa_offset = PHYSICAL_MEMORY_OFFSET;
ffffffffc0201852:	57f5                	li	a5,-3
ffffffffc0201854:	07fa                	slli	a5,a5,0x1e
ffffffffc0201856:	e09c                	sd	a5,0(s1)
    uint64_t mem_begin = get_memory_base();
ffffffffc0201858:	fc7fe0ef          	jal	ra,ffffffffc020081e <get_memory_base>
ffffffffc020185c:	89aa                	mv	s3,a0
    uint64_t mem_size  = get_memory_size();
ffffffffc020185e:	fcbfe0ef          	jal	ra,ffffffffc0200828 <get_memory_size>
    if (mem_size == 0) {
ffffffffc0201862:	16050163          	beqz	a0,ffffffffc02019c4 <pmm_init+0x1ae>
    uint64_t mem_end   = mem_begin + mem_size;
ffffffffc0201866:	892a                	mv	s2,a0
    cprintf("physcial memory map:\n");
ffffffffc0201868:	00001517          	auipc	a0,0x1
ffffffffc020186c:	50050513          	addi	a0,a0,1280 # ffffffffc0202d68 <default_pmm_manager+0x80>
ffffffffc0201870:	86dfe0ef          	jal	ra,ffffffffc02000dc <cprintf>
    uint64_t mem_end   = mem_begin + mem_size;
ffffffffc0201874:	01298a33          	add	s4,s3,s2
    cprintf("  memory: 0x%016lx, [0x%016lx, 0x%016lx].\n", mem_size, mem_begin,
ffffffffc0201878:	864e                	mv	a2,s3
ffffffffc020187a:	fffa0693          	addi	a3,s4,-1
ffffffffc020187e:	85ca                	mv	a1,s2
ffffffffc0201880:	00001517          	auipc	a0,0x1
ffffffffc0201884:	50050513          	addi	a0,a0,1280 # ffffffffc0202d80 <default_pmm_manager+0x98>
ffffffffc0201888:	855fe0ef          	jal	ra,ffffffffc02000dc <cprintf>
    npage = maxpa / PGSIZE;
ffffffffc020188c:	c80007b7          	lui	a5,0xc8000
ffffffffc0201890:	8652                	mv	a2,s4
ffffffffc0201892:	0d47e863          	bltu	a5,s4,ffffffffc0201962 <pmm_init+0x14c>
ffffffffc0201896:	00007797          	auipc	a5,0x7
ffffffffc020189a:	c0978793          	addi	a5,a5,-1015 # ffffffffc020849f <end+0xfff>
ffffffffc020189e:	757d                	lui	a0,0xfffff
ffffffffc02018a0:	8d7d                	and	a0,a0,a5
ffffffffc02018a2:	8231                	srli	a2,a2,0xc
ffffffffc02018a4:	00006597          	auipc	a1,0x6
ffffffffc02018a8:	bc458593          	addi	a1,a1,-1084 # ffffffffc0207468 <npage>
    pages = (struct Page *)ROUNDUP((void *)end, PGSIZE);
ffffffffc02018ac:	00006817          	auipc	a6,0x6
ffffffffc02018b0:	bc480813          	addi	a6,a6,-1084 # ffffffffc0207470 <pages>
    npage = maxpa / PGSIZE;
ffffffffc02018b4:	e190                	sd	a2,0(a1)
    pages = (struct Page *)ROUNDUP((void *)end, PGSIZE);
ffffffffc02018b6:	00a83023          	sd	a0,0(a6)
    for (size_t i = 0; i < npage - nbase; i++) {
ffffffffc02018ba:	000807b7          	lui	a5,0x80
ffffffffc02018be:	02f60663          	beq	a2,a5,ffffffffc02018ea <pmm_init+0xd4>
ffffffffc02018c2:	4701                	li	a4,0
ffffffffc02018c4:	4781                	li	a5,0
ffffffffc02018c6:	4305                	li	t1,1
ffffffffc02018c8:	fff808b7          	lui	a7,0xfff80
        SetPageReserved(pages + i);
ffffffffc02018cc:	953a                	add	a0,a0,a4
ffffffffc02018ce:	00850693          	addi	a3,a0,8 # fffffffffffff008 <end+0x3fdf7b68>
ffffffffc02018d2:	4066b02f          	amoor.d	zero,t1,(a3)
    for (size_t i = 0; i < npage - nbase; i++) {
ffffffffc02018d6:	6190                	ld	a2,0(a1)
ffffffffc02018d8:	0785                	addi	a5,a5,1
        SetPageReserved(pages + i);
ffffffffc02018da:	00083503          	ld	a0,0(a6)
    for (size_t i = 0; i < npage - nbase; i++) {
ffffffffc02018de:	011606b3          	add	a3,a2,a7
ffffffffc02018e2:	02870713          	addi	a4,a4,40
ffffffffc02018e6:	fed7e3e3          	bltu	a5,a3,ffffffffc02018cc <pmm_init+0xb6>
    uintptr_t freemem = PADDR((uintptr_t)pages + sizeof(struct Page) * (npage - nbase));
ffffffffc02018ea:	00261693          	slli	a3,a2,0x2
ffffffffc02018ee:	96b2                	add	a3,a3,a2
ffffffffc02018f0:	fec007b7          	lui	a5,0xfec00
ffffffffc02018f4:	97aa                	add	a5,a5,a0
ffffffffc02018f6:	068e                	slli	a3,a3,0x3
ffffffffc02018f8:	96be                	add	a3,a3,a5
ffffffffc02018fa:	c02007b7          	lui	a5,0xc0200
ffffffffc02018fe:	0af6e763          	bltu	a3,a5,ffffffffc02019ac <pmm_init+0x196>
ffffffffc0201902:	6098                	ld	a4,0(s1)
    mem_end = ROUNDDOWN(mem_end, PGSIZE);
ffffffffc0201904:	77fd                	lui	a5,0xfffff
ffffffffc0201906:	00fa75b3          	and	a1,s4,a5
    uintptr_t freemem = PADDR((uintptr_t)pages + sizeof(struct Page) * (npage - nbase));
ffffffffc020190a:	8e99                	sub	a3,a3,a4
    if (freemem < mem_end) {
ffffffffc020190c:	04b6ee63          	bltu	a3,a1,ffffffffc0201968 <pmm_init+0x152>
    satp_physical = PADDR(satp_virtual);
    cprintf("satp virtual address: 0x%016lx\nsatp physical address: 0x%016lx\n", satp_virtual, satp_physical);
}

static void check_alloc_page(void) {
    pmm_manager->check();
ffffffffc0201910:	601c                	ld	a5,0(s0)
ffffffffc0201912:	7b9c                	ld	a5,48(a5)
ffffffffc0201914:	9782                	jalr	a5
    cprintf("check_alloc_page() succeeded!\n");
ffffffffc0201916:	00001517          	auipc	a0,0x1
ffffffffc020191a:	4f250513          	addi	a0,a0,1266 # ffffffffc0202e08 <default_pmm_manager+0x120>
ffffffffc020191e:	fbefe0ef          	jal	ra,ffffffffc02000dc <cprintf>
    satp_virtual = (pte_t*)boot_page_table_sv39;
ffffffffc0201922:	00004597          	auipc	a1,0x4
ffffffffc0201926:	6de58593          	addi	a1,a1,1758 # ffffffffc0206000 <boot_page_table_sv39>
ffffffffc020192a:	00006797          	auipc	a5,0x6
ffffffffc020192e:	b4b7bf23          	sd	a1,-1186(a5) # ffffffffc0207488 <satp_virtual>
    satp_physical = PADDR(satp_virtual);
ffffffffc0201932:	c02007b7          	lui	a5,0xc0200
ffffffffc0201936:	0af5e363          	bltu	a1,a5,ffffffffc02019dc <pmm_init+0x1c6>
ffffffffc020193a:	6090                	ld	a2,0(s1)
}
ffffffffc020193c:	7402                	ld	s0,32(sp)
ffffffffc020193e:	70a2                	ld	ra,40(sp)
ffffffffc0201940:	64e2                	ld	s1,24(sp)
ffffffffc0201942:	6942                	ld	s2,16(sp)
ffffffffc0201944:	69a2                	ld	s3,8(sp)
ffffffffc0201946:	6a02                	ld	s4,0(sp)
    satp_physical = PADDR(satp_virtual);
ffffffffc0201948:	40c58633          	sub	a2,a1,a2
ffffffffc020194c:	00006797          	auipc	a5,0x6
ffffffffc0201950:	b2c7ba23          	sd	a2,-1228(a5) # ffffffffc0207480 <satp_physical>
    cprintf("satp virtual address: 0x%016lx\nsatp physical address: 0x%016lx\n", satp_virtual, satp_physical);
ffffffffc0201954:	00001517          	auipc	a0,0x1
ffffffffc0201958:	4d450513          	addi	a0,a0,1236 # ffffffffc0202e28 <default_pmm_manager+0x140>
}
ffffffffc020195c:	6145                	addi	sp,sp,48
    cprintf("satp virtual address: 0x%016lx\nsatp physical address: 0x%016lx\n", satp_virtual, satp_physical);
ffffffffc020195e:	f7efe06f          	j	ffffffffc02000dc <cprintf>
    npage = maxpa / PGSIZE;
ffffffffc0201962:	c8000637          	lui	a2,0xc8000
ffffffffc0201966:	bf05                	j	ffffffffc0201896 <pmm_init+0x80>
    mem_begin = ROUNDUP(freemem, PGSIZE);
ffffffffc0201968:	6705                	lui	a4,0x1
ffffffffc020196a:	177d                	addi	a4,a4,-1
ffffffffc020196c:	96ba                	add	a3,a3,a4
ffffffffc020196e:	8efd                	and	a3,a3,a5
static inline int page_ref_dec(struct Page *page) {
    page->ref -= 1;
    return page->ref;
}
static inline struct Page *pa2page(uintptr_t pa) {
    if (PPN(pa) >= npage) {
ffffffffc0201970:	00c6d793          	srli	a5,a3,0xc
ffffffffc0201974:	02c7f063          	bgeu	a5,a2,ffffffffc0201994 <pmm_init+0x17e>
    pmm_manager->init_memmap(base, n);
ffffffffc0201978:	6010                	ld	a2,0(s0)
        panic("pa2page called with invalid pa");
    }
    return &pages[PPN(pa) - nbase];
ffffffffc020197a:	fff80737          	lui	a4,0xfff80
ffffffffc020197e:	973e                	add	a4,a4,a5
ffffffffc0201980:	00271793          	slli	a5,a4,0x2
ffffffffc0201984:	97ba                	add	a5,a5,a4
ffffffffc0201986:	6a18                	ld	a4,16(a2)
        init_memmap(pa2page(mem_begin), (mem_end - mem_begin) / PGSIZE);
ffffffffc0201988:	8d95                	sub	a1,a1,a3
ffffffffc020198a:	078e                	slli	a5,a5,0x3
    pmm_manager->init_memmap(base, n);
ffffffffc020198c:	81b1                	srli	a1,a1,0xc
ffffffffc020198e:	953e                	add	a0,a0,a5
ffffffffc0201990:	9702                	jalr	a4
}
ffffffffc0201992:	bfbd                	j	ffffffffc0201910 <pmm_init+0xfa>
        panic("pa2page called with invalid pa");
ffffffffc0201994:	00001617          	auipc	a2,0x1
ffffffffc0201998:	44460613          	addi	a2,a2,1092 # ffffffffc0202dd8 <default_pmm_manager+0xf0>
ffffffffc020199c:	06b00593          	li	a1,107
ffffffffc02019a0:	00001517          	auipc	a0,0x1
ffffffffc02019a4:	45850513          	addi	a0,a0,1112 # ffffffffc0202df8 <default_pmm_manager+0x110>
ffffffffc02019a8:	a2ffe0ef          	jal	ra,ffffffffc02003d6 <__panic>
    uintptr_t freemem = PADDR((uintptr_t)pages + sizeof(struct Page) * (npage - nbase));
ffffffffc02019ac:	00001617          	auipc	a2,0x1
ffffffffc02019b0:	40460613          	addi	a2,a2,1028 # ffffffffc0202db0 <default_pmm_manager+0xc8>
ffffffffc02019b4:	07100593          	li	a1,113
ffffffffc02019b8:	00001517          	auipc	a0,0x1
ffffffffc02019bc:	3a050513          	addi	a0,a0,928 # ffffffffc0202d58 <default_pmm_manager+0x70>
ffffffffc02019c0:	a17fe0ef          	jal	ra,ffffffffc02003d6 <__panic>
        panic("DTB memory info not available");
ffffffffc02019c4:	00001617          	auipc	a2,0x1
ffffffffc02019c8:	37460613          	addi	a2,a2,884 # ffffffffc0202d38 <default_pmm_manager+0x50>
ffffffffc02019cc:	05a00593          	li	a1,90
ffffffffc02019d0:	00001517          	auipc	a0,0x1
ffffffffc02019d4:	38850513          	addi	a0,a0,904 # ffffffffc0202d58 <default_pmm_manager+0x70>
ffffffffc02019d8:	9fffe0ef          	jal	ra,ffffffffc02003d6 <__panic>
    satp_physical = PADDR(satp_virtual);
ffffffffc02019dc:	86ae                	mv	a3,a1
ffffffffc02019de:	00001617          	auipc	a2,0x1
ffffffffc02019e2:	3d260613          	addi	a2,a2,978 # ffffffffc0202db0 <default_pmm_manager+0xc8>
ffffffffc02019e6:	08c00593          	li	a1,140
ffffffffc02019ea:	00001517          	auipc	a0,0x1
ffffffffc02019ee:	36e50513          	addi	a0,a0,878 # ffffffffc0202d58 <default_pmm_manager+0x70>
ffffffffc02019f2:	9e5fe0ef          	jal	ra,ffffffffc02003d6 <__panic>

ffffffffc02019f6 <test_exceptions>:
#include <trap.h>
#include <riscv.h>
#include <stdio.h>

// 测试异常处理的函数
void test_exceptions(void) {
ffffffffc02019f6:	1141                	addi	sp,sp,-16
    cprintf("Testing illegal instruction exception...\n");
ffffffffc02019f8:	00001517          	auipc	a0,0x1
ffffffffc02019fc:	47050513          	addi	a0,a0,1136 # ffffffffc0202e68 <default_pmm_manager+0x180>
void test_exceptions(void) {
ffffffffc0201a00:	e406                	sd	ra,8(sp)
    cprintf("Testing illegal instruction exception...\n");
ffffffffc0201a02:	edafe0ef          	jal	ra,ffffffffc02000dc <cprintf>
ffffffffc0201a06:	0000                	unimp
ffffffffc0201a08:	0000                	unimp
    // 触发非法指令异常
    asm volatile(".word 0x00000000");
    
    cprintf("Testing breakpoint exception...\n");
ffffffffc0201a0a:	00001517          	auipc	a0,0x1
ffffffffc0201a0e:	48e50513          	addi	a0,a0,1166 # ffffffffc0202e98 <default_pmm_manager+0x1b0>
ffffffffc0201a12:	ecafe0ef          	jal	ra,ffffffffc02000dc <cprintf>
    // 触发断点异常
    asm volatile("ebreak");
ffffffffc0201a16:	9002                	ebreak
    
    cprintf("Exception tests completed.\n");
ffffffffc0201a18:	60a2                	ld	ra,8(sp)
    cprintf("Exception tests completed.\n");
ffffffffc0201a1a:	00001517          	auipc	a0,0x1
ffffffffc0201a1e:	eae50513          	addi	a0,a0,-338 # ffffffffc02028c8 <commands+0x698>
ffffffffc0201a22:	0141                	addi	sp,sp,16
    cprintf("Exception tests completed.\n");
ffffffffc0201a24:	eb8fe06f          	j	ffffffffc02000dc <cprintf>

ffffffffc0201a28 <printnum>:
 * */
static void
printnum(void (*putch)(int, void*), void *putdat,
        unsigned long long num, unsigned base, int width, int padc) {
    unsigned long long result = num;
    unsigned mod = do_div(result, base);
ffffffffc0201a28:	02069813          	slli	a6,a3,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0201a2c:	7179                	addi	sp,sp,-48
    unsigned mod = do_div(result, base);
ffffffffc0201a2e:	02085813          	srli	a6,a6,0x20
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0201a32:	e052                	sd	s4,0(sp)
    unsigned mod = do_div(result, base);
ffffffffc0201a34:	03067a33          	remu	s4,a2,a6
        unsigned long long num, unsigned base, int width, int padc) {
ffffffffc0201a38:	f022                	sd	s0,32(sp)
ffffffffc0201a3a:	ec26                	sd	s1,24(sp)
ffffffffc0201a3c:	e84a                	sd	s2,16(sp)
ffffffffc0201a3e:	f406                	sd	ra,40(sp)
ffffffffc0201a40:	e44e                	sd	s3,8(sp)
ffffffffc0201a42:	84aa                	mv	s1,a0
ffffffffc0201a44:	892e                	mv	s2,a1
    // first recursively print all preceding (more significant) digits
    if (num >= base) {
        printnum(putch, putdat, result, base, width - 1, padc);
    } else {
        // print any needed pad characters before first digit
        while (-- width > 0)
ffffffffc0201a46:	fff7041b          	addiw	s0,a4,-1
    unsigned mod = do_div(result, base);
ffffffffc0201a4a:	2a01                	sext.w	s4,s4
    if (num >= base) {
ffffffffc0201a4c:	03067e63          	bgeu	a2,a6,ffffffffc0201a88 <printnum+0x60>
ffffffffc0201a50:	89be                	mv	s3,a5
        while (-- width > 0)
ffffffffc0201a52:	00805763          	blez	s0,ffffffffc0201a60 <printnum+0x38>
ffffffffc0201a56:	347d                	addiw	s0,s0,-1
            putch(padc, putdat);
ffffffffc0201a58:	85ca                	mv	a1,s2
ffffffffc0201a5a:	854e                	mv	a0,s3
ffffffffc0201a5c:	9482                	jalr	s1
        while (-- width > 0)
ffffffffc0201a5e:	fc65                	bnez	s0,ffffffffc0201a56 <printnum+0x2e>
    }
    // then print this (the least significant) digit
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0201a60:	1a02                	slli	s4,s4,0x20
ffffffffc0201a62:	00001797          	auipc	a5,0x1
ffffffffc0201a66:	45e78793          	addi	a5,a5,1118 # ffffffffc0202ec0 <default_pmm_manager+0x1d8>
ffffffffc0201a6a:	020a5a13          	srli	s4,s4,0x20
ffffffffc0201a6e:	9a3e                	add	s4,s4,a5
}
ffffffffc0201a70:	7402                	ld	s0,32(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0201a72:	000a4503          	lbu	a0,0(s4)
}
ffffffffc0201a76:	70a2                	ld	ra,40(sp)
ffffffffc0201a78:	69a2                	ld	s3,8(sp)
ffffffffc0201a7a:	6a02                	ld	s4,0(sp)
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0201a7c:	85ca                	mv	a1,s2
ffffffffc0201a7e:	87a6                	mv	a5,s1
}
ffffffffc0201a80:	6942                	ld	s2,16(sp)
ffffffffc0201a82:	64e2                	ld	s1,24(sp)
ffffffffc0201a84:	6145                	addi	sp,sp,48
    putch("0123456789abcdef"[mod], putdat);
ffffffffc0201a86:	8782                	jr	a5
        printnum(putch, putdat, result, base, width - 1, padc);
ffffffffc0201a88:	03065633          	divu	a2,a2,a6
ffffffffc0201a8c:	8722                	mv	a4,s0
ffffffffc0201a8e:	f9bff0ef          	jal	ra,ffffffffc0201a28 <printnum>
ffffffffc0201a92:	b7f9                	j	ffffffffc0201a60 <printnum+0x38>

ffffffffc0201a94 <vprintfmt>:
 *
 * Call this function if you are already dealing with a va_list.
 * Or you probably want printfmt() instead.
 * */
void
vprintfmt(void (*putch)(int, void*), void *putdat, const char *fmt, va_list ap) {
ffffffffc0201a94:	7119                	addi	sp,sp,-128
ffffffffc0201a96:	f4a6                	sd	s1,104(sp)
ffffffffc0201a98:	f0ca                	sd	s2,96(sp)
ffffffffc0201a9a:	ecce                	sd	s3,88(sp)
ffffffffc0201a9c:	e8d2                	sd	s4,80(sp)
ffffffffc0201a9e:	e4d6                	sd	s5,72(sp)
ffffffffc0201aa0:	e0da                	sd	s6,64(sp)
ffffffffc0201aa2:	fc5e                	sd	s7,56(sp)
ffffffffc0201aa4:	f06a                	sd	s10,32(sp)
ffffffffc0201aa6:	fc86                	sd	ra,120(sp)
ffffffffc0201aa8:	f8a2                	sd	s0,112(sp)
ffffffffc0201aaa:	f862                	sd	s8,48(sp)
ffffffffc0201aac:	f466                	sd	s9,40(sp)
ffffffffc0201aae:	ec6e                	sd	s11,24(sp)
ffffffffc0201ab0:	892a                	mv	s2,a0
ffffffffc0201ab2:	84ae                	mv	s1,a1
ffffffffc0201ab4:	8d32                	mv	s10,a2
ffffffffc0201ab6:	8a36                	mv	s4,a3
    register int ch, err;
    unsigned long long num;
    int base, width, precision, lflag, altflag;

    while (1) {
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0201ab8:	02500993          	li	s3,37
            putch(ch, putdat);
        }

        // Process a %-escape sequence
        char padc = ' ';
        width = precision = -1;
ffffffffc0201abc:	5b7d                	li	s6,-1
ffffffffc0201abe:	00001a97          	auipc	s5,0x1
ffffffffc0201ac2:	436a8a93          	addi	s5,s5,1078 # ffffffffc0202ef4 <default_pmm_manager+0x20c>
        case 'e':
            err = va_arg(ap, int);
            if (err < 0) {
                err = -err;
            }
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0201ac6:	00001b97          	auipc	s7,0x1
ffffffffc0201aca:	60ab8b93          	addi	s7,s7,1546 # ffffffffc02030d0 <error_string>
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0201ace:	000d4503          	lbu	a0,0(s10)
ffffffffc0201ad2:	001d0413          	addi	s0,s10,1
ffffffffc0201ad6:	01350a63          	beq	a0,s3,ffffffffc0201aea <vprintfmt+0x56>
            if (ch == '\0') {
ffffffffc0201ada:	c121                	beqz	a0,ffffffffc0201b1a <vprintfmt+0x86>
            putch(ch, putdat);
ffffffffc0201adc:	85a6                	mv	a1,s1
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0201ade:	0405                	addi	s0,s0,1
            putch(ch, putdat);
ffffffffc0201ae0:	9902                	jalr	s2
        while ((ch = *(unsigned char *)fmt ++) != '%') {
ffffffffc0201ae2:	fff44503          	lbu	a0,-1(s0)
ffffffffc0201ae6:	ff351ae3          	bne	a0,s3,ffffffffc0201ada <vprintfmt+0x46>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0201aea:	00044603          	lbu	a2,0(s0)
        char padc = ' ';
ffffffffc0201aee:	02000793          	li	a5,32
        lflag = altflag = 0;
ffffffffc0201af2:	4c81                	li	s9,0
ffffffffc0201af4:	4881                	li	a7,0
        width = precision = -1;
ffffffffc0201af6:	5c7d                	li	s8,-1
ffffffffc0201af8:	5dfd                	li	s11,-1
ffffffffc0201afa:	05500513          	li	a0,85
                if (ch < '0' || ch > '9') {
ffffffffc0201afe:	4825                	li	a6,9
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0201b00:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0201b04:	0ff5f593          	zext.b	a1,a1
ffffffffc0201b08:	00140d13          	addi	s10,s0,1
ffffffffc0201b0c:	04b56263          	bltu	a0,a1,ffffffffc0201b50 <vprintfmt+0xbc>
ffffffffc0201b10:	058a                	slli	a1,a1,0x2
ffffffffc0201b12:	95d6                	add	a1,a1,s5
ffffffffc0201b14:	4194                	lw	a3,0(a1)
ffffffffc0201b16:	96d6                	add	a3,a3,s5
ffffffffc0201b18:	8682                	jr	a3
            for (fmt --; fmt[-1] != '%'; fmt --)
                /* do nothing */;
            break;
        }
    }
}
ffffffffc0201b1a:	70e6                	ld	ra,120(sp)
ffffffffc0201b1c:	7446                	ld	s0,112(sp)
ffffffffc0201b1e:	74a6                	ld	s1,104(sp)
ffffffffc0201b20:	7906                	ld	s2,96(sp)
ffffffffc0201b22:	69e6                	ld	s3,88(sp)
ffffffffc0201b24:	6a46                	ld	s4,80(sp)
ffffffffc0201b26:	6aa6                	ld	s5,72(sp)
ffffffffc0201b28:	6b06                	ld	s6,64(sp)
ffffffffc0201b2a:	7be2                	ld	s7,56(sp)
ffffffffc0201b2c:	7c42                	ld	s8,48(sp)
ffffffffc0201b2e:	7ca2                	ld	s9,40(sp)
ffffffffc0201b30:	7d02                	ld	s10,32(sp)
ffffffffc0201b32:	6de2                	ld	s11,24(sp)
ffffffffc0201b34:	6109                	addi	sp,sp,128
ffffffffc0201b36:	8082                	ret
            padc = '0';
ffffffffc0201b38:	87b2                	mv	a5,a2
            goto reswitch;
ffffffffc0201b3a:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0201b3e:	846a                	mv	s0,s10
ffffffffc0201b40:	00140d13          	addi	s10,s0,1
ffffffffc0201b44:	fdd6059b          	addiw	a1,a2,-35
ffffffffc0201b48:	0ff5f593          	zext.b	a1,a1
ffffffffc0201b4c:	fcb572e3          	bgeu	a0,a1,ffffffffc0201b10 <vprintfmt+0x7c>
            putch('%', putdat);
ffffffffc0201b50:	85a6                	mv	a1,s1
ffffffffc0201b52:	02500513          	li	a0,37
ffffffffc0201b56:	9902                	jalr	s2
            for (fmt --; fmt[-1] != '%'; fmt --)
ffffffffc0201b58:	fff44783          	lbu	a5,-1(s0)
ffffffffc0201b5c:	8d22                	mv	s10,s0
ffffffffc0201b5e:	f73788e3          	beq	a5,s3,ffffffffc0201ace <vprintfmt+0x3a>
ffffffffc0201b62:	ffed4783          	lbu	a5,-2(s10)
ffffffffc0201b66:	1d7d                	addi	s10,s10,-1
ffffffffc0201b68:	ff379de3          	bne	a5,s3,ffffffffc0201b62 <vprintfmt+0xce>
ffffffffc0201b6c:	b78d                	j	ffffffffc0201ace <vprintfmt+0x3a>
                precision = precision * 10 + ch - '0';
ffffffffc0201b6e:	fd060c1b          	addiw	s8,a2,-48
                ch = *fmt;
ffffffffc0201b72:	00144603          	lbu	a2,1(s0)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0201b76:	846a                	mv	s0,s10
                if (ch < '0' || ch > '9') {
ffffffffc0201b78:	fd06069b          	addiw	a3,a2,-48
                ch = *fmt;
ffffffffc0201b7c:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc0201b80:	02d86463          	bltu	a6,a3,ffffffffc0201ba8 <vprintfmt+0x114>
                ch = *fmt;
ffffffffc0201b84:	00144603          	lbu	a2,1(s0)
                precision = precision * 10 + ch - '0';
ffffffffc0201b88:	002c169b          	slliw	a3,s8,0x2
ffffffffc0201b8c:	0186873b          	addw	a4,a3,s8
ffffffffc0201b90:	0017171b          	slliw	a4,a4,0x1
ffffffffc0201b94:	9f2d                	addw	a4,a4,a1
                if (ch < '0' || ch > '9') {
ffffffffc0201b96:	fd06069b          	addiw	a3,a2,-48
            for (precision = 0; ; ++ fmt) {
ffffffffc0201b9a:	0405                	addi	s0,s0,1
                precision = precision * 10 + ch - '0';
ffffffffc0201b9c:	fd070c1b          	addiw	s8,a4,-48
                ch = *fmt;
ffffffffc0201ba0:	0006059b          	sext.w	a1,a2
                if (ch < '0' || ch > '9') {
ffffffffc0201ba4:	fed870e3          	bgeu	a6,a3,ffffffffc0201b84 <vprintfmt+0xf0>
            if (width < 0)
ffffffffc0201ba8:	f40ddce3          	bgez	s11,ffffffffc0201b00 <vprintfmt+0x6c>
                width = precision, precision = -1;
ffffffffc0201bac:	8de2                	mv	s11,s8
ffffffffc0201bae:	5c7d                	li	s8,-1
ffffffffc0201bb0:	bf81                	j	ffffffffc0201b00 <vprintfmt+0x6c>
            if (width < 0)
ffffffffc0201bb2:	fffdc693          	not	a3,s11
ffffffffc0201bb6:	96fd                	srai	a3,a3,0x3f
ffffffffc0201bb8:	00ddfdb3          	and	s11,s11,a3
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0201bbc:	00144603          	lbu	a2,1(s0)
ffffffffc0201bc0:	2d81                	sext.w	s11,s11
ffffffffc0201bc2:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0201bc4:	bf35                	j	ffffffffc0201b00 <vprintfmt+0x6c>
            precision = va_arg(ap, int);
ffffffffc0201bc6:	000a2c03          	lw	s8,0(s4)
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0201bca:	00144603          	lbu	a2,1(s0)
            precision = va_arg(ap, int);
ffffffffc0201bce:	0a21                	addi	s4,s4,8
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0201bd0:	846a                	mv	s0,s10
            goto process_precision;
ffffffffc0201bd2:	bfd9                	j	ffffffffc0201ba8 <vprintfmt+0x114>
    if (lflag >= 2) {
ffffffffc0201bd4:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0201bd6:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0201bda:	01174463          	blt	a4,a7,ffffffffc0201be2 <vprintfmt+0x14e>
    else if (lflag) {
ffffffffc0201bde:	1a088e63          	beqz	a7,ffffffffc0201d9a <vprintfmt+0x306>
        return va_arg(*ap, unsigned long);
ffffffffc0201be2:	000a3603          	ld	a2,0(s4)
ffffffffc0201be6:	46c1                	li	a3,16
ffffffffc0201be8:	8a2e                	mv	s4,a1
            printnum(putch, putdat, num, base, width, padc);
ffffffffc0201bea:	2781                	sext.w	a5,a5
ffffffffc0201bec:	876e                	mv	a4,s11
ffffffffc0201bee:	85a6                	mv	a1,s1
ffffffffc0201bf0:	854a                	mv	a0,s2
ffffffffc0201bf2:	e37ff0ef          	jal	ra,ffffffffc0201a28 <printnum>
            break;
ffffffffc0201bf6:	bde1                	j	ffffffffc0201ace <vprintfmt+0x3a>
            putch(va_arg(ap, int), putdat);
ffffffffc0201bf8:	000a2503          	lw	a0,0(s4)
ffffffffc0201bfc:	85a6                	mv	a1,s1
ffffffffc0201bfe:	0a21                	addi	s4,s4,8
ffffffffc0201c00:	9902                	jalr	s2
            break;
ffffffffc0201c02:	b5f1                	j	ffffffffc0201ace <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc0201c04:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0201c06:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0201c0a:	01174463          	blt	a4,a7,ffffffffc0201c12 <vprintfmt+0x17e>
    else if (lflag) {
ffffffffc0201c0e:	18088163          	beqz	a7,ffffffffc0201d90 <vprintfmt+0x2fc>
        return va_arg(*ap, unsigned long);
ffffffffc0201c12:	000a3603          	ld	a2,0(s4)
ffffffffc0201c16:	46a9                	li	a3,10
ffffffffc0201c18:	8a2e                	mv	s4,a1
ffffffffc0201c1a:	bfc1                	j	ffffffffc0201bea <vprintfmt+0x156>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0201c1c:	00144603          	lbu	a2,1(s0)
            altflag = 1;
ffffffffc0201c20:	4c85                	li	s9,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0201c22:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0201c24:	bdf1                	j	ffffffffc0201b00 <vprintfmt+0x6c>
            putch(ch, putdat);
ffffffffc0201c26:	85a6                	mv	a1,s1
ffffffffc0201c28:	02500513          	li	a0,37
ffffffffc0201c2c:	9902                	jalr	s2
            break;
ffffffffc0201c2e:	b545                	j	ffffffffc0201ace <vprintfmt+0x3a>
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0201c30:	00144603          	lbu	a2,1(s0)
            lflag ++;
ffffffffc0201c34:	2885                	addiw	a7,a7,1
        switch (ch = *(unsigned char *)fmt ++) {
ffffffffc0201c36:	846a                	mv	s0,s10
            goto reswitch;
ffffffffc0201c38:	b5e1                	j	ffffffffc0201b00 <vprintfmt+0x6c>
    if (lflag >= 2) {
ffffffffc0201c3a:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0201c3c:	008a0593          	addi	a1,s4,8
    if (lflag >= 2) {
ffffffffc0201c40:	01174463          	blt	a4,a7,ffffffffc0201c48 <vprintfmt+0x1b4>
    else if (lflag) {
ffffffffc0201c44:	14088163          	beqz	a7,ffffffffc0201d86 <vprintfmt+0x2f2>
        return va_arg(*ap, unsigned long);
ffffffffc0201c48:	000a3603          	ld	a2,0(s4)
ffffffffc0201c4c:	46a1                	li	a3,8
ffffffffc0201c4e:	8a2e                	mv	s4,a1
ffffffffc0201c50:	bf69                	j	ffffffffc0201bea <vprintfmt+0x156>
            putch('0', putdat);
ffffffffc0201c52:	03000513          	li	a0,48
ffffffffc0201c56:	85a6                	mv	a1,s1
ffffffffc0201c58:	e03e                	sd	a5,0(sp)
ffffffffc0201c5a:	9902                	jalr	s2
            putch('x', putdat);
ffffffffc0201c5c:	85a6                	mv	a1,s1
ffffffffc0201c5e:	07800513          	li	a0,120
ffffffffc0201c62:	9902                	jalr	s2
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc0201c64:	0a21                	addi	s4,s4,8
            goto number;
ffffffffc0201c66:	6782                	ld	a5,0(sp)
ffffffffc0201c68:	46c1                	li	a3,16
            num = (unsigned long long)(uintptr_t)va_arg(ap, void *);
ffffffffc0201c6a:	ff8a3603          	ld	a2,-8(s4)
            goto number;
ffffffffc0201c6e:	bfb5                	j	ffffffffc0201bea <vprintfmt+0x156>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0201c70:	000a3403          	ld	s0,0(s4)
ffffffffc0201c74:	008a0713          	addi	a4,s4,8
ffffffffc0201c78:	e03a                	sd	a4,0(sp)
ffffffffc0201c7a:	14040263          	beqz	s0,ffffffffc0201dbe <vprintfmt+0x32a>
            if (width > 0 && padc != '-') {
ffffffffc0201c7e:	0fb05763          	blez	s11,ffffffffc0201d6c <vprintfmt+0x2d8>
ffffffffc0201c82:	02d00693          	li	a3,45
ffffffffc0201c86:	0cd79163          	bne	a5,a3,ffffffffc0201d48 <vprintfmt+0x2b4>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0201c8a:	00044783          	lbu	a5,0(s0)
ffffffffc0201c8e:	0007851b          	sext.w	a0,a5
ffffffffc0201c92:	cf85                	beqz	a5,ffffffffc0201cca <vprintfmt+0x236>
ffffffffc0201c94:	00140a13          	addi	s4,s0,1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0201c98:	05e00413          	li	s0,94
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0201c9c:	000c4563          	bltz	s8,ffffffffc0201ca6 <vprintfmt+0x212>
ffffffffc0201ca0:	3c7d                	addiw	s8,s8,-1
ffffffffc0201ca2:	036c0263          	beq	s8,s6,ffffffffc0201cc6 <vprintfmt+0x232>
                    putch('?', putdat);
ffffffffc0201ca6:	85a6                	mv	a1,s1
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0201ca8:	0e0c8e63          	beqz	s9,ffffffffc0201da4 <vprintfmt+0x310>
ffffffffc0201cac:	3781                	addiw	a5,a5,-32
ffffffffc0201cae:	0ef47b63          	bgeu	s0,a5,ffffffffc0201da4 <vprintfmt+0x310>
                    putch('?', putdat);
ffffffffc0201cb2:	03f00513          	li	a0,63
ffffffffc0201cb6:	9902                	jalr	s2
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0201cb8:	000a4783          	lbu	a5,0(s4)
ffffffffc0201cbc:	3dfd                	addiw	s11,s11,-1
ffffffffc0201cbe:	0a05                	addi	s4,s4,1
ffffffffc0201cc0:	0007851b          	sext.w	a0,a5
ffffffffc0201cc4:	ffe1                	bnez	a5,ffffffffc0201c9c <vprintfmt+0x208>
            for (; width > 0; width --) {
ffffffffc0201cc6:	01b05963          	blez	s11,ffffffffc0201cd8 <vprintfmt+0x244>
ffffffffc0201cca:	3dfd                	addiw	s11,s11,-1
                putch(' ', putdat);
ffffffffc0201ccc:	85a6                	mv	a1,s1
ffffffffc0201cce:	02000513          	li	a0,32
ffffffffc0201cd2:	9902                	jalr	s2
            for (; width > 0; width --) {
ffffffffc0201cd4:	fe0d9be3          	bnez	s11,ffffffffc0201cca <vprintfmt+0x236>
            if ((p = va_arg(ap, char *)) == NULL) {
ffffffffc0201cd8:	6a02                	ld	s4,0(sp)
ffffffffc0201cda:	bbd5                	j	ffffffffc0201ace <vprintfmt+0x3a>
    if (lflag >= 2) {
ffffffffc0201cdc:	4705                	li	a4,1
            precision = va_arg(ap, int);
ffffffffc0201cde:	008a0c93          	addi	s9,s4,8
    if (lflag >= 2) {
ffffffffc0201ce2:	01174463          	blt	a4,a7,ffffffffc0201cea <vprintfmt+0x256>
    else if (lflag) {
ffffffffc0201ce6:	08088d63          	beqz	a7,ffffffffc0201d80 <vprintfmt+0x2ec>
        return va_arg(*ap, long);
ffffffffc0201cea:	000a3403          	ld	s0,0(s4)
            if ((long long)num < 0) {
ffffffffc0201cee:	0a044d63          	bltz	s0,ffffffffc0201da8 <vprintfmt+0x314>
            num = getint(&ap, lflag);
ffffffffc0201cf2:	8622                	mv	a2,s0
ffffffffc0201cf4:	8a66                	mv	s4,s9
ffffffffc0201cf6:	46a9                	li	a3,10
ffffffffc0201cf8:	bdcd                	j	ffffffffc0201bea <vprintfmt+0x156>
            err = va_arg(ap, int);
ffffffffc0201cfa:	000a2783          	lw	a5,0(s4)
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0201cfe:	4719                	li	a4,6
            err = va_arg(ap, int);
ffffffffc0201d00:	0a21                	addi	s4,s4,8
            if (err < 0) {
ffffffffc0201d02:	41f7d69b          	sraiw	a3,a5,0x1f
ffffffffc0201d06:	8fb5                	xor	a5,a5,a3
ffffffffc0201d08:	40d786bb          	subw	a3,a5,a3
            if (err > MAXERROR || (p = error_string[err]) == NULL) {
ffffffffc0201d0c:	02d74163          	blt	a4,a3,ffffffffc0201d2e <vprintfmt+0x29a>
ffffffffc0201d10:	00369793          	slli	a5,a3,0x3
ffffffffc0201d14:	97de                	add	a5,a5,s7
ffffffffc0201d16:	639c                	ld	a5,0(a5)
ffffffffc0201d18:	cb99                	beqz	a5,ffffffffc0201d2e <vprintfmt+0x29a>
                printfmt(putch, putdat, "%s", p);
ffffffffc0201d1a:	86be                	mv	a3,a5
ffffffffc0201d1c:	00001617          	auipc	a2,0x1
ffffffffc0201d20:	1d460613          	addi	a2,a2,468 # ffffffffc0202ef0 <default_pmm_manager+0x208>
ffffffffc0201d24:	85a6                	mv	a1,s1
ffffffffc0201d26:	854a                	mv	a0,s2
ffffffffc0201d28:	0ce000ef          	jal	ra,ffffffffc0201df6 <printfmt>
ffffffffc0201d2c:	b34d                	j	ffffffffc0201ace <vprintfmt+0x3a>
                printfmt(putch, putdat, "error %d", err);
ffffffffc0201d2e:	00001617          	auipc	a2,0x1
ffffffffc0201d32:	1b260613          	addi	a2,a2,434 # ffffffffc0202ee0 <default_pmm_manager+0x1f8>
ffffffffc0201d36:	85a6                	mv	a1,s1
ffffffffc0201d38:	854a                	mv	a0,s2
ffffffffc0201d3a:	0bc000ef          	jal	ra,ffffffffc0201df6 <printfmt>
ffffffffc0201d3e:	bb41                	j	ffffffffc0201ace <vprintfmt+0x3a>
                p = "(null)";
ffffffffc0201d40:	00001417          	auipc	s0,0x1
ffffffffc0201d44:	19840413          	addi	s0,s0,408 # ffffffffc0202ed8 <default_pmm_manager+0x1f0>
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0201d48:	85e2                	mv	a1,s8
ffffffffc0201d4a:	8522                	mv	a0,s0
ffffffffc0201d4c:	e43e                	sd	a5,8(sp)
ffffffffc0201d4e:	200000ef          	jal	ra,ffffffffc0201f4e <strnlen>
ffffffffc0201d52:	40ad8dbb          	subw	s11,s11,a0
ffffffffc0201d56:	01b05b63          	blez	s11,ffffffffc0201d6c <vprintfmt+0x2d8>
                    putch(padc, putdat);
ffffffffc0201d5a:	67a2                	ld	a5,8(sp)
ffffffffc0201d5c:	00078a1b          	sext.w	s4,a5
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0201d60:	3dfd                	addiw	s11,s11,-1
                    putch(padc, putdat);
ffffffffc0201d62:	85a6                	mv	a1,s1
ffffffffc0201d64:	8552                	mv	a0,s4
ffffffffc0201d66:	9902                	jalr	s2
                for (width -= strnlen(p, precision); width > 0; width --) {
ffffffffc0201d68:	fe0d9ce3          	bnez	s11,ffffffffc0201d60 <vprintfmt+0x2cc>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0201d6c:	00044783          	lbu	a5,0(s0)
ffffffffc0201d70:	00140a13          	addi	s4,s0,1
ffffffffc0201d74:	0007851b          	sext.w	a0,a5
ffffffffc0201d78:	d3a5                	beqz	a5,ffffffffc0201cd8 <vprintfmt+0x244>
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0201d7a:	05e00413          	li	s0,94
ffffffffc0201d7e:	bf39                	j	ffffffffc0201c9c <vprintfmt+0x208>
        return va_arg(*ap, int);
ffffffffc0201d80:	000a2403          	lw	s0,0(s4)
ffffffffc0201d84:	b7ad                	j	ffffffffc0201cee <vprintfmt+0x25a>
        return va_arg(*ap, unsigned int);
ffffffffc0201d86:	000a6603          	lwu	a2,0(s4)
ffffffffc0201d8a:	46a1                	li	a3,8
ffffffffc0201d8c:	8a2e                	mv	s4,a1
ffffffffc0201d8e:	bdb1                	j	ffffffffc0201bea <vprintfmt+0x156>
ffffffffc0201d90:	000a6603          	lwu	a2,0(s4)
ffffffffc0201d94:	46a9                	li	a3,10
ffffffffc0201d96:	8a2e                	mv	s4,a1
ffffffffc0201d98:	bd89                	j	ffffffffc0201bea <vprintfmt+0x156>
ffffffffc0201d9a:	000a6603          	lwu	a2,0(s4)
ffffffffc0201d9e:	46c1                	li	a3,16
ffffffffc0201da0:	8a2e                	mv	s4,a1
ffffffffc0201da2:	b5a1                	j	ffffffffc0201bea <vprintfmt+0x156>
                    putch(ch, putdat);
ffffffffc0201da4:	9902                	jalr	s2
ffffffffc0201da6:	bf09                	j	ffffffffc0201cb8 <vprintfmt+0x224>
                putch('-', putdat);
ffffffffc0201da8:	85a6                	mv	a1,s1
ffffffffc0201daa:	02d00513          	li	a0,45
ffffffffc0201dae:	e03e                	sd	a5,0(sp)
ffffffffc0201db0:	9902                	jalr	s2
                num = -(long long)num;
ffffffffc0201db2:	6782                	ld	a5,0(sp)
ffffffffc0201db4:	8a66                	mv	s4,s9
ffffffffc0201db6:	40800633          	neg	a2,s0
ffffffffc0201dba:	46a9                	li	a3,10
ffffffffc0201dbc:	b53d                	j	ffffffffc0201bea <vprintfmt+0x156>
            if (width > 0 && padc != '-') {
ffffffffc0201dbe:	03b05163          	blez	s11,ffffffffc0201de0 <vprintfmt+0x34c>
ffffffffc0201dc2:	02d00693          	li	a3,45
ffffffffc0201dc6:	f6d79de3          	bne	a5,a3,ffffffffc0201d40 <vprintfmt+0x2ac>
                p = "(null)";
ffffffffc0201dca:	00001417          	auipc	s0,0x1
ffffffffc0201dce:	10e40413          	addi	s0,s0,270 # ffffffffc0202ed8 <default_pmm_manager+0x1f0>
            for (; (ch = *p ++) != '\0' && (precision < 0 || -- precision >= 0); width --) {
ffffffffc0201dd2:	02800793          	li	a5,40
ffffffffc0201dd6:	02800513          	li	a0,40
ffffffffc0201dda:	00140a13          	addi	s4,s0,1
ffffffffc0201dde:	bd6d                	j	ffffffffc0201c98 <vprintfmt+0x204>
ffffffffc0201de0:	00001a17          	auipc	s4,0x1
ffffffffc0201de4:	0f9a0a13          	addi	s4,s4,249 # ffffffffc0202ed9 <default_pmm_manager+0x1f1>
ffffffffc0201de8:	02800513          	li	a0,40
ffffffffc0201dec:	02800793          	li	a5,40
                if (altflag && (ch < ' ' || ch > '~')) {
ffffffffc0201df0:	05e00413          	li	s0,94
ffffffffc0201df4:	b565                	j	ffffffffc0201c9c <vprintfmt+0x208>

ffffffffc0201df6 <printfmt>:
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0201df6:	715d                	addi	sp,sp,-80
    va_start(ap, fmt);
ffffffffc0201df8:	02810313          	addi	t1,sp,40
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0201dfc:	f436                	sd	a3,40(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0201dfe:	869a                	mv	a3,t1
printfmt(void (*putch)(int, void*), void *putdat, const char *fmt, ...) {
ffffffffc0201e00:	ec06                	sd	ra,24(sp)
ffffffffc0201e02:	f83a                	sd	a4,48(sp)
ffffffffc0201e04:	fc3e                	sd	a5,56(sp)
ffffffffc0201e06:	e0c2                	sd	a6,64(sp)
ffffffffc0201e08:	e4c6                	sd	a7,72(sp)
    va_start(ap, fmt);
ffffffffc0201e0a:	e41a                	sd	t1,8(sp)
    vprintfmt(putch, putdat, fmt, ap);
ffffffffc0201e0c:	c89ff0ef          	jal	ra,ffffffffc0201a94 <vprintfmt>
}
ffffffffc0201e10:	60e2                	ld	ra,24(sp)
ffffffffc0201e12:	6161                	addi	sp,sp,80
ffffffffc0201e14:	8082                	ret

ffffffffc0201e16 <readline>:
 * The readline() function returns the text of the line read. If some errors
 * are happened, NULL is returned. The return value is a global variable,
 * thus it should be copied before it is used.
 * */
char *
readline(const char *prompt) {
ffffffffc0201e16:	715d                	addi	sp,sp,-80
ffffffffc0201e18:	e486                	sd	ra,72(sp)
ffffffffc0201e1a:	e0a6                	sd	s1,64(sp)
ffffffffc0201e1c:	fc4a                	sd	s2,56(sp)
ffffffffc0201e1e:	f84e                	sd	s3,48(sp)
ffffffffc0201e20:	f452                	sd	s4,40(sp)
ffffffffc0201e22:	f056                	sd	s5,32(sp)
ffffffffc0201e24:	ec5a                	sd	s6,24(sp)
ffffffffc0201e26:	e85e                	sd	s7,16(sp)
    if (prompt != NULL) {
ffffffffc0201e28:	c901                	beqz	a0,ffffffffc0201e38 <readline+0x22>
ffffffffc0201e2a:	85aa                	mv	a1,a0
        cprintf("%s", prompt);
ffffffffc0201e2c:	00001517          	auipc	a0,0x1
ffffffffc0201e30:	0c450513          	addi	a0,a0,196 # ffffffffc0202ef0 <default_pmm_manager+0x208>
ffffffffc0201e34:	aa8fe0ef          	jal	ra,ffffffffc02000dc <cprintf>
readline(const char *prompt) {
ffffffffc0201e38:	4481                	li	s1,0
    while (1) {
        c = getchar();
        if (c < 0) {
            return NULL;
        }
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc0201e3a:	497d                	li	s2,31
            cputchar(c);
            buf[i ++] = c;
        }
        else if (c == '\b' && i > 0) {
ffffffffc0201e3c:	49a1                	li	s3,8
            cputchar(c);
            i --;
        }
        else if (c == '\n' || c == '\r') {
ffffffffc0201e3e:	4aa9                	li	s5,10
ffffffffc0201e40:	4b35                	li	s6,13
            buf[i ++] = c;
ffffffffc0201e42:	00005b97          	auipc	s7,0x5
ffffffffc0201e46:	1feb8b93          	addi	s7,s7,510 # ffffffffc0207040 <buf>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc0201e4a:	3fe00a13          	li	s4,1022
        c = getchar();
ffffffffc0201e4e:	b06fe0ef          	jal	ra,ffffffffc0200154 <getchar>
        if (c < 0) {
ffffffffc0201e52:	00054a63          	bltz	a0,ffffffffc0201e66 <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc0201e56:	00a95a63          	bge	s2,a0,ffffffffc0201e6a <readline+0x54>
ffffffffc0201e5a:	029a5263          	bge	s4,s1,ffffffffc0201e7e <readline+0x68>
        c = getchar();
ffffffffc0201e5e:	af6fe0ef          	jal	ra,ffffffffc0200154 <getchar>
        if (c < 0) {
ffffffffc0201e62:	fe055ae3          	bgez	a0,ffffffffc0201e56 <readline+0x40>
            return NULL;
ffffffffc0201e66:	4501                	li	a0,0
ffffffffc0201e68:	a091                	j	ffffffffc0201eac <readline+0x96>
        else if (c == '\b' && i > 0) {
ffffffffc0201e6a:	03351463          	bne	a0,s3,ffffffffc0201e92 <readline+0x7c>
ffffffffc0201e6e:	e8a9                	bnez	s1,ffffffffc0201ec0 <readline+0xaa>
        c = getchar();
ffffffffc0201e70:	ae4fe0ef          	jal	ra,ffffffffc0200154 <getchar>
        if (c < 0) {
ffffffffc0201e74:	fe0549e3          	bltz	a0,ffffffffc0201e66 <readline+0x50>
        else if (c >= ' ' && i < BUFSIZE - 1) {
ffffffffc0201e78:	fea959e3          	bge	s2,a0,ffffffffc0201e6a <readline+0x54>
ffffffffc0201e7c:	4481                	li	s1,0
            cputchar(c);
ffffffffc0201e7e:	e42a                	sd	a0,8(sp)
ffffffffc0201e80:	a92fe0ef          	jal	ra,ffffffffc0200112 <cputchar>
            buf[i ++] = c;
ffffffffc0201e84:	6522                	ld	a0,8(sp)
ffffffffc0201e86:	009b87b3          	add	a5,s7,s1
ffffffffc0201e8a:	2485                	addiw	s1,s1,1
ffffffffc0201e8c:	00a78023          	sb	a0,0(a5)
ffffffffc0201e90:	bf7d                	j	ffffffffc0201e4e <readline+0x38>
        else if (c == '\n' || c == '\r') {
ffffffffc0201e92:	01550463          	beq	a0,s5,ffffffffc0201e9a <readline+0x84>
ffffffffc0201e96:	fb651ce3          	bne	a0,s6,ffffffffc0201e4e <readline+0x38>
            cputchar(c);
ffffffffc0201e9a:	a78fe0ef          	jal	ra,ffffffffc0200112 <cputchar>
            buf[i] = '\0';
ffffffffc0201e9e:	00005517          	auipc	a0,0x5
ffffffffc0201ea2:	1a250513          	addi	a0,a0,418 # ffffffffc0207040 <buf>
ffffffffc0201ea6:	94aa                	add	s1,s1,a0
ffffffffc0201ea8:	00048023          	sb	zero,0(s1)
            return buf;
        }
    }
}
ffffffffc0201eac:	60a6                	ld	ra,72(sp)
ffffffffc0201eae:	6486                	ld	s1,64(sp)
ffffffffc0201eb0:	7962                	ld	s2,56(sp)
ffffffffc0201eb2:	79c2                	ld	s3,48(sp)
ffffffffc0201eb4:	7a22                	ld	s4,40(sp)
ffffffffc0201eb6:	7a82                	ld	s5,32(sp)
ffffffffc0201eb8:	6b62                	ld	s6,24(sp)
ffffffffc0201eba:	6bc2                	ld	s7,16(sp)
ffffffffc0201ebc:	6161                	addi	sp,sp,80
ffffffffc0201ebe:	8082                	ret
            cputchar(c);
ffffffffc0201ec0:	4521                	li	a0,8
ffffffffc0201ec2:	a50fe0ef          	jal	ra,ffffffffc0200112 <cputchar>
            i --;
ffffffffc0201ec6:	34fd                	addiw	s1,s1,-1
ffffffffc0201ec8:	b759                	j	ffffffffc0201e4e <readline+0x38>

ffffffffc0201eca <sbi_console_putchar>:
uint64_t SBI_REMOTE_SFENCE_VMA_ASID = 7;
uint64_t SBI_SHUTDOWN = 8;

uint64_t sbi_call(uint64_t sbi_type, uint64_t arg0, uint64_t arg1, uint64_t arg2) {
    uint64_t ret_val;
    __asm__ volatile (
ffffffffc0201eca:	4781                	li	a5,0
ffffffffc0201ecc:	00005717          	auipc	a4,0x5
ffffffffc0201ed0:	14c73703          	ld	a4,332(a4) # ffffffffc0207018 <SBI_CONSOLE_PUTCHAR>
ffffffffc0201ed4:	88ba                	mv	a7,a4
ffffffffc0201ed6:	852a                	mv	a0,a0
ffffffffc0201ed8:	85be                	mv	a1,a5
ffffffffc0201eda:	863e                	mv	a2,a5
ffffffffc0201edc:	00000073          	ecall
ffffffffc0201ee0:	87aa                	mv	a5,a0
    return ret_val;
}

void sbi_console_putchar(unsigned char ch) {
    sbi_call(SBI_CONSOLE_PUTCHAR, ch, 0, 0);
}
ffffffffc0201ee2:	8082                	ret

ffffffffc0201ee4 <sbi_set_timer>:
    __asm__ volatile (
ffffffffc0201ee4:	4781                	li	a5,0
ffffffffc0201ee6:	00005717          	auipc	a4,0x5
ffffffffc0201eea:	5b273703          	ld	a4,1458(a4) # ffffffffc0207498 <SBI_SET_TIMER>
ffffffffc0201eee:	88ba                	mv	a7,a4
ffffffffc0201ef0:	852a                	mv	a0,a0
ffffffffc0201ef2:	85be                	mv	a1,a5
ffffffffc0201ef4:	863e                	mv	a2,a5
ffffffffc0201ef6:	00000073          	ecall
ffffffffc0201efa:	87aa                	mv	a5,a0

void sbi_set_timer(unsigned long long stime_value) {
    sbi_call(SBI_SET_TIMER, stime_value, 0, 0);
}
ffffffffc0201efc:	8082                	ret

ffffffffc0201efe <sbi_console_getchar>:
    __asm__ volatile (
ffffffffc0201efe:	4501                	li	a0,0
ffffffffc0201f00:	00005797          	auipc	a5,0x5
ffffffffc0201f04:	1107b783          	ld	a5,272(a5) # ffffffffc0207010 <SBI_CONSOLE_GETCHAR>
ffffffffc0201f08:	88be                	mv	a7,a5
ffffffffc0201f0a:	852a                	mv	a0,a0
ffffffffc0201f0c:	85aa                	mv	a1,a0
ffffffffc0201f0e:	862a                	mv	a2,a0
ffffffffc0201f10:	00000073          	ecall
ffffffffc0201f14:	852a                	mv	a0,a0

int sbi_console_getchar(void) {
    return sbi_call(SBI_CONSOLE_GETCHAR, 0, 0, 0);
}
ffffffffc0201f16:	2501                	sext.w	a0,a0
ffffffffc0201f18:	8082                	ret

ffffffffc0201f1a <sbi_shutdown>:
    __asm__ volatile (
ffffffffc0201f1a:	4781                	li	a5,0
ffffffffc0201f1c:	00005717          	auipc	a4,0x5
ffffffffc0201f20:	10473703          	ld	a4,260(a4) # ffffffffc0207020 <SBI_SHUTDOWN>
ffffffffc0201f24:	88ba                	mv	a7,a4
ffffffffc0201f26:	853e                	mv	a0,a5
ffffffffc0201f28:	85be                	mv	a1,a5
ffffffffc0201f2a:	863e                	mv	a2,a5
ffffffffc0201f2c:	00000073          	ecall
ffffffffc0201f30:	87aa                	mv	a5,a0

void sbi_shutdown(void)
{
	sbi_call(SBI_SHUTDOWN, 0, 0, 0);
ffffffffc0201f32:	8082                	ret

ffffffffc0201f34 <strlen>:
 * The strlen() function returns the length of string @s.
 * */
size_t
strlen(const char *s) {
    size_t cnt = 0;
    while (*s ++ != '\0') {
ffffffffc0201f34:	00054783          	lbu	a5,0(a0)
strlen(const char *s) {
ffffffffc0201f38:	872a                	mv	a4,a0
    size_t cnt = 0;
ffffffffc0201f3a:	4501                	li	a0,0
    while (*s ++ != '\0') {
ffffffffc0201f3c:	cb81                	beqz	a5,ffffffffc0201f4c <strlen+0x18>
        cnt ++;
ffffffffc0201f3e:	0505                	addi	a0,a0,1
    while (*s ++ != '\0') {
ffffffffc0201f40:	00a707b3          	add	a5,a4,a0
ffffffffc0201f44:	0007c783          	lbu	a5,0(a5)
ffffffffc0201f48:	fbfd                	bnez	a5,ffffffffc0201f3e <strlen+0xa>
ffffffffc0201f4a:	8082                	ret
    }
    return cnt;
}
ffffffffc0201f4c:	8082                	ret

ffffffffc0201f4e <strnlen>:
 * @len if there is no '\0' character among the first @len characters
 * pointed by @s.
 * */
size_t
strnlen(const char *s, size_t len) {
    size_t cnt = 0;
ffffffffc0201f4e:	4781                	li	a5,0
    while (cnt < len && *s ++ != '\0') {
ffffffffc0201f50:	e589                	bnez	a1,ffffffffc0201f5a <strnlen+0xc>
ffffffffc0201f52:	a811                	j	ffffffffc0201f66 <strnlen+0x18>
        cnt ++;
ffffffffc0201f54:	0785                	addi	a5,a5,1
    while (cnt < len && *s ++ != '\0') {
ffffffffc0201f56:	00f58863          	beq	a1,a5,ffffffffc0201f66 <strnlen+0x18>
ffffffffc0201f5a:	00f50733          	add	a4,a0,a5
ffffffffc0201f5e:	00074703          	lbu	a4,0(a4)
ffffffffc0201f62:	fb6d                	bnez	a4,ffffffffc0201f54 <strnlen+0x6>
ffffffffc0201f64:	85be                	mv	a1,a5
    }
    return cnt;
}
ffffffffc0201f66:	852e                	mv	a0,a1
ffffffffc0201f68:	8082                	ret

ffffffffc0201f6a <strcmp>:
int
strcmp(const char *s1, const char *s2) {
#ifdef __HAVE_ARCH_STRCMP
    return __strcmp(s1, s2);
#else
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0201f6a:	00054783          	lbu	a5,0(a0)
        s1 ++, s2 ++;
    }
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0201f6e:	0005c703          	lbu	a4,0(a1)
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0201f72:	cb89                	beqz	a5,ffffffffc0201f84 <strcmp+0x1a>
        s1 ++, s2 ++;
ffffffffc0201f74:	0505                	addi	a0,a0,1
ffffffffc0201f76:	0585                	addi	a1,a1,1
    while (*s1 != '\0' && *s1 == *s2) {
ffffffffc0201f78:	fee789e3          	beq	a5,a4,ffffffffc0201f6a <strcmp>
    return (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0201f7c:	0007851b          	sext.w	a0,a5
#endif /* __HAVE_ARCH_STRCMP */
}
ffffffffc0201f80:	9d19                	subw	a0,a0,a4
ffffffffc0201f82:	8082                	ret
ffffffffc0201f84:	4501                	li	a0,0
ffffffffc0201f86:	bfed                	j	ffffffffc0201f80 <strcmp+0x16>

ffffffffc0201f88 <strncmp>:
 * the characters differ, until a terminating null-character is reached, or
 * until @n characters match in both strings, whichever happens first.
 * */
int
strncmp(const char *s1, const char *s2, size_t n) {
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0201f88:	c20d                	beqz	a2,ffffffffc0201faa <strncmp+0x22>
ffffffffc0201f8a:	962e                	add	a2,a2,a1
ffffffffc0201f8c:	a031                	j	ffffffffc0201f98 <strncmp+0x10>
        n --, s1 ++, s2 ++;
ffffffffc0201f8e:	0505                	addi	a0,a0,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0201f90:	00e79a63          	bne	a5,a4,ffffffffc0201fa4 <strncmp+0x1c>
ffffffffc0201f94:	00b60b63          	beq	a2,a1,ffffffffc0201faa <strncmp+0x22>
ffffffffc0201f98:	00054783          	lbu	a5,0(a0)
        n --, s1 ++, s2 ++;
ffffffffc0201f9c:	0585                	addi	a1,a1,1
    while (n > 0 && *s1 != '\0' && *s1 == *s2) {
ffffffffc0201f9e:	fff5c703          	lbu	a4,-1(a1)
ffffffffc0201fa2:	f7f5                	bnez	a5,ffffffffc0201f8e <strncmp+0x6>
    }
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0201fa4:	40e7853b          	subw	a0,a5,a4
}
ffffffffc0201fa8:	8082                	ret
    return (n == 0) ? 0 : (int)((unsigned char)*s1 - (unsigned char)*s2);
ffffffffc0201faa:	4501                	li	a0,0
ffffffffc0201fac:	8082                	ret

ffffffffc0201fae <strchr>:
 * The strchr() function returns a pointer to the first occurrence of
 * character in @s. If the value is not found, the function returns 'NULL'.
 * */
char *
strchr(const char *s, char c) {
    while (*s != '\0') {
ffffffffc0201fae:	00054783          	lbu	a5,0(a0)
ffffffffc0201fb2:	c799                	beqz	a5,ffffffffc0201fc0 <strchr+0x12>
        if (*s == c) {
ffffffffc0201fb4:	00f58763          	beq	a1,a5,ffffffffc0201fc2 <strchr+0x14>
    while (*s != '\0') {
ffffffffc0201fb8:	00154783          	lbu	a5,1(a0)
            return (char *)s;
        }
        s ++;
ffffffffc0201fbc:	0505                	addi	a0,a0,1
    while (*s != '\0') {
ffffffffc0201fbe:	fbfd                	bnez	a5,ffffffffc0201fb4 <strchr+0x6>
    }
    return NULL;
ffffffffc0201fc0:	4501                	li	a0,0
}
ffffffffc0201fc2:	8082                	ret

ffffffffc0201fc4 <memset>:
memset(void *s, char c, size_t n) {
#ifdef __HAVE_ARCH_MEMSET
    return __memset(s, c, n);
#else
    char *p = s;
    while (n -- > 0) {
ffffffffc0201fc4:	ca01                	beqz	a2,ffffffffc0201fd4 <memset+0x10>
ffffffffc0201fc6:	962a                	add	a2,a2,a0
    char *p = s;
ffffffffc0201fc8:	87aa                	mv	a5,a0
        *p ++ = c;
ffffffffc0201fca:	0785                	addi	a5,a5,1
ffffffffc0201fcc:	feb78fa3          	sb	a1,-1(a5)
    while (n -- > 0) {
ffffffffc0201fd0:	fec79de3          	bne	a5,a2,ffffffffc0201fca <memset+0x6>
    }
    return s;
#endif /* __HAVE_ARCH_MEMSET */
}
ffffffffc0201fd4:	8082                	ret
