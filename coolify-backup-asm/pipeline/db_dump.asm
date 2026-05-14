; db_dump.asm - SQLite database dump module for coolify-backup-asm
; Dumps SQLite .db/.sqlite files to backup stream
%include "include/constants.inc"
%include "include/syscall_numbers.inc"

section .rodata
sqlite_magic: db "SQLite format 3", 0

section .bss
align 8
db_buffer: resb 4096

section .data
db_file_fd: dq 0
db_offset: dq 0

section .text
; db_dump_open - Open SQLite database file
; in: rdi = pathname
; out: rax = fd or -errno
align 16
global db_dump_open
db_dump_open:
    push rbx
    mov rbx, rdi
    mov rdi, rbx
    mov rsi, 0
    mov rdx, 0o644
    mov rax, 2
    syscall
    test rax, rax
    js .err
    mov [db_file_fd], rax
    xor rax, rax
    pop rbx
    ret
.err:
    pop rbx
    ret

; db_dump_read_page - Read a database page
; in: rdi = fd, rsi = buffer, rdx = page_num
; out: rax = bytes read or -errno
align 16
global db_dump_read_page
db_dump_read_page:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    imul r13, 4096
    mov rdi, rbx
    mov rsi, r12
    mov rdx, 0
    mov rax, 8
    syscall
    test rax, rax
    js .err
    mov rdi, rbx
    mov rsi, r12
    mov rdx, 4096
    mov rax, 0
    syscall
    test rax, rax
    js .err
    pop r13
    pop r12
    pop rbx
    ret
.err:
    pop r13
    pop r12
    pop rbx
    ret

; db_dump_close - Close database handle
align 16
global db_dump_close
db_dump_close:
    push rbx
    mov rbx, [db_file_fd]
    test rbx, rbx
    jz .closed
    mov rdi, rbx
    mov rax, 3
    syscall
    mov qword [db_file_fd], 0
.closed:
    xor rax, rax
    pop rbx
    ret