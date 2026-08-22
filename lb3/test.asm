section .data
    msg DB 'hello, world!', 10
    len equ $ - msg
    ent_msg db 'Enter a, b, c:',10
    len_ent equ $ - ent_msg
    num_msg db 'Numerator: ', 10
    len_num equ $ - num_msg
    den_msg db 'Denominator: ', 10
    len_den equ $ - den_msg
    res_msg db 'Result: ', 10
    len_res equ $ - res_msg
    

section .bss
buf resb 8

section .text
global main
main:
    ;test
    mov eax, 4
    mov ebx, 0
    mov ecx, ent_msg
    mov edx, len_ent
    int 0x80


    mov eax, 4
    mov ebx, 0
    mov ecx, num_msg
    mov edx, len_num
    int 0x80

    ;Ввод
    mov eax, 3
    mov ebx, 0
    mov ecx, buf
    mov edx, 8
    int 0x80

    ;Конвертация из string->int
    mov esi, buf
    sub esi, '0'

    ;1
    mov eax, 4
    mov ebx, 1
    mov ecx, msg
    mov edx, len
    int 0x80
    
    ;2
    mov rdx, len
    mov rsi, msg
    mov rdi, 1
    mov rax, 1
    syscall

    mov rax, 60
    syscall