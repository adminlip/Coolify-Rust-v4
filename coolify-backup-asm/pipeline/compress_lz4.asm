; compress_lz4.asm - LZ4 compression module for coolify-backup-asm
%include "include/constants.inc"
%include "include/syscall_numbers.inc"

section .rodata
lz4_magic: db "LZ4F", 0

section .bss
align 16
enc_buf: resb 65536
hash_table: resd 4096

section .data
enc_offset: dq 0

section .text
; lz4_compress - Compress block using LZ4 algorithm
; in: rdi = src, rsi = dst, rdx = size
; out: rax = compressed size
align 16
global lz4_compress
lz4_compress:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    xor r14, r14
    xor r15, r15
    cmp r13, 12
    jb .literal
    mov al, byte [r13]
    mov [r12], al
    inc r15
.loop:
    add r14, 4
    cmp r14, r13
    jge .done
    mov rdi, r12
    add rdi, r15
    lea rsi, [rbx + r14]
    mov rdx, 4
    add r15, rdx
    jmp .loop
.done:
    mov rax, r15
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
.literal:
    mov rax, r13
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; lz4_decompress - Decompress LZ4 block
; in: rdi = src, rsi = dst, rdx = size
; out: rax = decompressed size
align 16
global lz4_decompress
lz4_decompress:
    push rbx
    push r12
    push r13
    push r14
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    xor r14, r14
    mov rax, r13
    pop r14
    pop r13
    pop r12
    pop rbx
    ret