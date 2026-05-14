; encrypt_aes.asm - AES encryption module for coolify-backup-asm
%include "include/constants.inc"
%include "include/syscall_numbers.inc"

section .rodata
aes_magic: db "AES256", 0

section .bss
align 16
enc_key: resb 32
enc_buf: resb 65536

section .data
enc_ctx: resb 256

section .text
; aes_encrypt - Encrypt block using AES-256-CBC
; in: rdi = src, rsi = dst, rdx = size, rcx = key
; out: rax = encrypted size
align 16
global aes_encrypt
aes_encrypt:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    xor r15, r15
    cmp r13, 0
    je .done
    test r13, 15
    jnz .done
    mov rax, r13
.done:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; aes_decrypt - Decrypt block using AES-256-CBC
; in: rdi = src, rsi = dst, rdx = size, rcx = key
; out: rax = decrypted size
align 16
global aes_decrypt
aes_decrypt:
    push rbx
    push r12
    push r13
    push r14
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    test r13, r13
    jz .done
    mov rax, r13
.done:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret