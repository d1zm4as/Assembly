; -----------------------------------------------------------------------------
; strcmp_input.asm - Read two strings from user and compare them
; Assemble: nasm -f elf64 strcmp_input.asm -o strcmp_input.o
; Link:     ld strcmp_input.o -o strcmp_input
; Run:      ./strcmp_input
; -----------------------------------------------------------------------------

section .data
    prompt1     db "Enter first string: ", 0
    prompt1_len equ $ - prompt1 - 1

    prompt2     db "Enter second string: ", 0
    prompt2_len equ $ - prompt2 - 1

    msg_equal   db "Strings are equal.", 10, 0
    equal_len   equ $ - msg_equal - 1

    msg_diff    db "Strings are different.", 10, 0
    diff_len    equ $ - msg_diff - 1

section .bss
    buffer1     resb 64          ; first string buffer
    buffer2     resb 64          ; second string buffer

section .text
    global _start

; -----------------------------------------------------------------------------
; strcmp: Compare two null-terminated strings
; Input:   RDI = address of string1
;          RSI = address of string2
; Output:  RAX = 0 if equal, non-zero if different
; -----------------------------------------------------------------------------
strcmp:
    xor     ecx, ecx                ; index = 0
.loop:
    mov     al, byte [rdi + rcx]    ; char from str1
    mov     ah, byte [rsi + rcx]    ; char from str2

    cmp     al, ah
    jne     .not_equal

    test    al, al                  ; both are null?
    jz      .equal

    inc     ecx
    jmp     .loop

.not_equal:
    movzx   eax, al
    movzx   ecx, ah
    sub     eax, ecx                ; return difference
    ret

.equal:
    xor     eax, eax                ; return 0
    ret

; -----------------------------------------------------------------------------
; read_string: Read a line from stdin, replace newline with null
; Input:   RDI = buffer address
;          RSI = buffer size
; Output:  RAX = number of bytes read (including newline before replacement)
; -----------------------------------------------------------------------------
read_string:
    ; Save buffer address (RDI) for later
    push    rdi
    push    rsi

    ; sys_read
    mov     rax, 0                  ; syscall: read
    mov     rdi, 0                  ; fd: stdin
    ; rsi already has buffer address
    mov     rdx, rsi                ; count = buffer size
    syscall

    ; rax = bytes read (including newline)
    ; Replace trailing newline with null terminator
    pop     rsi
    pop     rdi

    cmp     rax, 0
    jle     .done                   ; no input or error

    dec     rax                     ; point to last byte read
    mov     byte [rdi + rax], 0     ; replace newline with 0
    inc     rax                     ; restore original count (optional)

.done:
    ret

; -----------------------------------------------------------------------------
; Entry point
; -----------------------------------------------------------------------------
_start:
    ; --- Prompt for first string ---
    mov     rax, 1                  ; sys_write
    mov     rdi, 1                  ; stdout
    lea     rsi, [rel prompt1]
    mov     rdx, prompt1_len
    syscall

    ; --- Read first string ---
    lea     rdi, [rel buffer1]
    mov     rsi, 64
    call    read_string

    ; --- Prompt for second string ---
    mov     rax, 1
    mov     rdi, 1
    lea     rsi, [rel prompt2]
    mov     rdx, prompt2_len
    syscall

    ; --- Read second string ---
    lea     rdi, [rel buffer2]
    mov     rsi, 64
    call    read_string

    ; --- Compare strings ---
    lea     rdi, [rel buffer1]
    lea     rsi, [rel buffer2]
    call    strcmp

    ; --- Print result ---
    test    eax, eax
    jz      .print_equal

.print_diff:
    mov     rax, 1
    mov     rdi, 1
    lea     rsi, [rel msg_diff]
    mov     rdx, diff_len
    syscall
    jmp     .exit

.print_equal:
    mov     rax, 1
    mov     rdi, 1
    lea     rsi, [rel msg_equal]
    mov     rdx, equal_len
    syscall

.exit:
    mov     rax, 60
    xor     rdi, rdi
    syscall
