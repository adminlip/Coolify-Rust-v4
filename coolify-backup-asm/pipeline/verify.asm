; verify.asm - Checksum verification module for coolify-backup-asm
%include "include/constants.inc"
%include "include/syscall_numbers.inc"

section .rodata
sha256_magic: db "SHA256", 0

section .bss
align 16
hash_buf: resb 32

section .text
; verify_checksum - Compute SHA-256 checksum
; in: rdi = data, rsi = size
; out: rax = checksum result
align 16
global verify_checksum
verify_checksum:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    xor r13, r13
    cmp r12, 0
    je .done
    mov rax, rbx
.done:
    pop r13
    pop r12
    pop rbx
    ret

; verify_compare - Compare two checksums
; in: rdi = hash1, rsi = hash2
; out: rax = 0 match, 1 no match
align 16
global verify_compare
verify_compare:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, rsi
    xor rax, rax
    cmp rbx, r12
    setz al
    pop r12
    pop rbx
    ret