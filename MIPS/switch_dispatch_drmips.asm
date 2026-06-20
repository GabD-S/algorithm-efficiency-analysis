.data
# Demo compatível com DrMIPS (pipeline-extended.cpu)
# Método: switch dispatch
#
# Observação importante:
# - este arquivo NÃO usa syscall/j/jr/jal/sll/addiu/addu/subu;
# - ao chegar em HALT ele grava os resultados na memória e entra
#   em loop infinito em done, para você inspecionar no Datapath,
#   Registers e Data memory do DrMIPS.

# Bytecodes:
# 0 = PUSH
# 1 = ADD
# 2 = SUB
# 3 = LOAD
# 4 = STORE
# 5 = HALT

# Programa de teste:
# PUSH 10 / PUSH 20 / ADD / PUSH 5 / SUB / STORE 0 / LOAD 0 / HALT
program:
    .word 0, 10
    .word 0, 20
    .word 1
    .word 0, 5
    .word 2
    .word 4, 0
    .word 3, 0
    .word 5

vm_stack:           .space 64
vm_mem:             .space 16

# Área de observação no painel "Data memory"
metric_bytecodes:   .word 0
metric_branches:    .word 0
result_mem0:        .word 0
result_top:         .word 0
halt_flag:          .word 0

.text

main:
    la $s0, program          # ip
    la $s1, vm_stack         # topo da pilha virtual
    la $s2, vm_mem           # memória virtual

    li $s7, 0                # bytecodes executados
    li $s6, 0                # branches de dispatch

    sw $zero, 0($s2)
    sw $zero, 4($s2)
    sw $zero, 8($s2)
    sw $zero, 12($s2)

    b dispatch
    nop

dispatch:
    lw $t0, 0($s0)
    addi $s0, $s0, 4
    addi $s7, $s7, 1

    addi $s6, $s6, 1
    li $t1, 0
    beq $t0, $t1, handle_push
    nop

    addi $s6, $s6, 1
    li $t1, 1
    beq $t0, $t1, handle_add
    nop

    addi $s6, $s6, 1
    li $t1, 2
    beq $t0, $t1, handle_sub
    nop

    addi $s6, $s6, 1
    li $t1, 3
    beq $t0, $t1, handle_load
    nop

    addi $s6, $s6, 1
    li $t1, 4
    beq $t0, $t1, handle_store
    nop

    addi $s6, $s6, 1
    li $t1, 5
    beq $t0, $t1, handle_halt
    nop

    b error_loop
    nop

handle_push:
    lw $t2, 0($s0)
    addi $s0, $s0, 4
    sw $t2, 0($s1)
    addi $s1, $s1, 4
    b dispatch
    nop

handle_add:
    addi $s1, $s1, -4
    lw $t2, 0($s1)
    addi $s1, $s1, -4
    lw $t3, 0($s1)
    add $t4, $t3, $t2
    sw $t4, 0($s1)
    addi $s1, $s1, 4
    b dispatch
    nop

handle_sub:
    addi $s1, $s1, -4
    lw $t2, 0($s1)
    addi $s1, $s1, -4
    lw $t3, 0($s1)
    sub $t4, $t3, $t2
    sw $t4, 0($s1)
    addi $s1, $s1, 4
    b dispatch
    nop

handle_load:
    lw $t2, 0($s0)           # deslocamento em bytes dentro de vm_mem
    addi $s0, $s0, 4
    add $t3, $s2, $t2
    lw $t4, 0($t3)
    sw $t4, 0($s1)
    addi $s1, $s1, 4
    b dispatch
    nop

handle_store:
    lw $t2, 0($s0)           # deslocamento em bytes dentro de vm_mem
    addi $s0, $s0, 4
    add $t3, $s2, $t2
    addi $s1, $s1, -4
    lw $t4, 0($s1)
    sw $t4, 0($t3)
    b dispatch
    nop

handle_halt:
    addi $t2, $s1, -4
    lw $t3, 0($t2)           # topo final da pilha
    lw $t4, 0($s2)           # vm_mem[0]

    la $t5, metric_bytecodes
    sw $s7, 0($t5)

    la $t5, metric_branches
    sw $s6, 0($t5)

    la $t5, result_mem0
    sw $t4, 0($t5)

    la $t5, result_top
    sw $t3, 0($t5)

    li $t6, 1
    la $t5, halt_flag
    sw $t6, 0($t5)

done:
    beq $zero, $zero, done
    nop

error_loop:
    li $t6, -1
    la $t5, halt_flag
    sw $t6, 0($t5)
    beq $zero, $zero, error_loop
    nop
