.data
title:              .asciiz "=== SWITCH DISPATCH / SPIM ===\n"
trace_title:        .asciiz "Trace de handlers (1 iteracao): "
bench_title:        .asciiz "\nBenchmark (1000 iteracoes)\n"
msg_bytecodes:      .asciiz "Bytecodes executados: "
msg_branches:       .asciiz "Branches de dispatch: "
msg_mem0:           .asciiz "Resultado final vm_mem[0]: "
msg_top:            .asciiz "Topo final da pilha: "
msg_ic:             .asciiz "Instrucao/handler: "
space:              .asciiz " "
newline:            .asciiz "\n"
push_name:          .asciiz "PUSH"
add_name:           .asciiz "ADD"
sub_name:           .asciiz "SUB"
load_name:          .asciiz "LOAD"
store_name:         .asciiz "STORE"
halt_name:          .asciiz "HALT"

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

vm_stack: .space 64
vm_mem:   .space 16

.text
.globl main

main:
    la $a0, title
    li $v0, 4
    syscall

    la $a0, trace_title
    li $v0, 4
    syscall

    li $s5, 1                  # trace ligado
    jal run_once
    nop

    la $a0, newline
    li $v0, 4
    syscall

    la $a0, bench_title
    li $v0, 4
    syscall

    li $s7, 0                  # contador de bytecodes
    li $s6, 0                  # contador de branches de dispatch
    li $s3, 1000               # iteracoes

bench_loop:
    beq $s3, $zero, bench_done
    nop
    li $s5, 0                  # trace desligado
    jal run_once
    nop
    addiu $s3, $s3, -1
    j bench_loop
    nop

bench_done:
    move $t8, $v0
    move $t9, $v1

    la $a0, msg_bytecodes
    li $v0, 4
    syscall
    move $a0, $s7
    li $v0, 1
    syscall
    la $a0, newline
    li $v0, 4
    syscall

    la $a0, msg_branches
    li $v0, 4
    syscall
    move $a0, $s6
    li $v0, 1
    syscall
    la $a0, newline
    li $v0, 4
    syscall

    la $a0, msg_mem0
    li $v0, 4
    syscall
    move $a0, $t8
    li $v0, 1
    syscall
    la $a0, newline
    li $v0, 4
    syscall

    la $a0, msg_top
    li $v0, 4
    syscall
    move $a0, $t9
    li $v0, 1
    syscall
    la $a0, newline
    li $v0, 4
    syscall

    li $v0, 10
    syscall

run_once:
    move $s4, $ra
    la $s0, program            # ip
    la $s1, vm_stack           # stack top pointer
    la $s2, vm_mem             # memoria
    sw $zero, 0($s2)

dispatch:
    lw $t0, 0($s0)
    addiu $s0, $s0, 4
    addiu $s7, $s7, 1

    addiu $s6, $s6, 1
    li $t1, 0
    beq $t0, $t1, handle_push
    nop

    addiu $s6, $s6, 1
    li $t1, 1
    beq $t0, $t1, handle_add
    nop

    addiu $s6, $s6, 1
    li $t1, 2
    beq $t0, $t1, handle_sub
    nop

    addiu $s6, $s6, 1
    li $t1, 3
    beq $t0, $t1, handle_load
    nop

    addiu $s6, $s6, 1
    li $t1, 4
    beq $t0, $t1, handle_store
    nop

    addiu $s6, $s6, 1
    li $t1, 5
    beq $t0, $t1, handle_halt
    nop

    jr $s4
    nop

handle_push:
    beq $s5, $zero, push_no_trace
    nop
    la $a0, push_name
    jal print_name
    nop
push_no_trace:
    lw $t2, 0($s0)
    addiu $s0, $s0, 4
    sw $t2, 0($s1)
    addiu $s1, $s1, 4
    j dispatch
    nop

handle_add:
    beq $s5, $zero, add_no_trace
    nop
    la $a0, add_name
    jal print_name
    nop
add_no_trace:
    addiu $s1, $s1, -4
    lw $t2, 0($s1)
    addiu $s1, $s1, -4
    lw $t3, 0($s1)
    addu $t4, $t3, $t2
    sw $t4, 0($s1)
    addiu $s1, $s1, 4
    j dispatch
    nop

handle_sub:
    beq $s5, $zero, sub_no_trace
    nop
    la $a0, sub_name
    jal print_name
    nop
sub_no_trace:
    addiu $s1, $s1, -4
    lw $t2, 0($s1)
    addiu $s1, $s1, -4
    lw $t3, 0($s1)
    subu $t4, $t3, $t2
    sw $t4, 0($s1)
    addiu $s1, $s1, 4
    j dispatch
    nop

handle_load:
    beq $s5, $zero, load_no_trace
    nop
    la $a0, load_name
    jal print_name
    nop
load_no_trace:
    lw $t2, 0($s0)
    addiu $s0, $s0, 4
    sll $t2, $t2, 2
    addu $t3, $s2, $t2
    lw $t4, 0($t3)
    sw $t4, 0($s1)
    addiu $s1, $s1, 4
    j dispatch
    nop

handle_store:
    beq $s5, $zero, store_no_trace
    nop
    la $a0, store_name
    jal print_name
    nop
store_no_trace:
    lw $t2, 0($s0)
    addiu $s0, $s0, 4
    sll $t2, $t2, 2
    addu $t3, $s2, $t2
    addiu $s1, $s1, -4
    lw $t4, 0($s1)
    sw $t4, 0($t3)
    j dispatch
    nop

handle_halt:
    beq $s5, $zero, halt_no_trace
    nop
    la $a0, halt_name
    jal print_name
    nop
halt_no_trace:
    lw $v0, 0($s2)
    addiu $t2, $s1, -4
    lw $v1, 0($t2)
    jr $s4
    nop

print_name:
    addiu $sp, $sp, -4
    sw $ra, 0($sp)
    li $v0, 4
    syscall
    la $a0, space
    li $v0, 4
    syscall
    lw $ra, 0($sp)
    addiu $sp, $sp, 4
    jr $ra
    nop
