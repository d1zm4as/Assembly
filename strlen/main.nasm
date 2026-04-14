section .data                           ; no colon
    input_msg  db "Enter a string: ", 10,0   ; removed null terminator
    input_msg_len  equ $ - input_msg

section .bss                            ;
    buffer: resb 1064                   ;
    result: resb 10                     ;

section .text
global _start

_start:
    ; --- Prompt user ---
    mov rax, 1          ; sys_write
    mov rdi, 1          ; stdout
    mov rsi, input_msg
    mov rdx, input_msg_len
    syscall

    ; --- Read input ---
    mov rax, 0          ; sys_read
    mov rdi, 0          ; stdin
    lea rsi, [rel buffer]
    mov rdx, 1064
    syscall

    ; --- Echo input back (logical fix) ---
    mov rbx, rax           ; save byte count (rax contains bytes read)
    dec rbx             ; null-terminate the buffer
    mov byte [buffer+rbx],0 ; remove the /n from the count
    lea r12, [rel buffer]
    mov r14, 0

_strlen_:
    mov al, [r12]
    cmp al, 0
    je convert

    inc r14 ; increment char index
    inc r12 ;get the next char

    jmp _strlen_

convert:
    mov rax,r14
    lea rsi, [rel result+9]
    mov r8,0

convert_to_ascii:
    ;setting the registers
    mov rdx, 0
    mov rcx,10
    div rcx

    add dl, 48
    mov [rsi],dl

    dec rsi
    inc r8

    cmp rax, 0
    jnz convert_to_ascii

    inc rsi

    mov rax,1
    mov rdi,1
    mov rdx,r8
    syscall

program_end:
    ; --- Exit ---
    mov rax, 60
    mov rdi,0
    syscall
