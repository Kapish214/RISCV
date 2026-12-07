lui x10, 0x80000
lui x1, 0x04030
addi x1, x1, 0x201
sw x1, 0(x10)
lui x1, 0x08070
addi x1, x1, 0x605
sw x1, 4(x10)
lui x1, 0x0c0b1
addi x1, x1, -0x5f7
sw x1, 8(x10)
lui x1, 0x100f1
addi x1, x1, -0x1f3
sw x1, 12(x10)

lui x1, 0x04030
addi x1, x1, 0x201
sw x1, 256(x10)
lui x1, 0x01020
addi x1, x1, 0x304
sw x1, 260(x10)
lui x1, 0x03040
addi x1, x1, 0x102
sw x1, 264(x10)
lui x1, 0x02010
addi x1, x1, 0x403
sw x1, 268(x10)

addi x1, x0, 1
sw x1, 512(x10)
lw x12, 768(x10)
lw x13, 772(x10)
lw x14, 776(x10)
lw x15, 780(x10)
lw x16, 784(x10)
lw x17, 788(x10)
lw x18, 792(x10)
lw x19, 796(x10)
lw x20, 800(x10)
lw x21, 804(x10)
lw x22, 808(x10)
lw x23, 812(x10)
lw x24, 816(x10)
lw x25, 820(x10)
lw x26, 824(x10)
lw x27, 828(x10)

addi x2, x0, 0x5a6
sw x2, 64(x0)
lw x11, 64(x0)
addi x31, x0, 1
jal x0, 0
