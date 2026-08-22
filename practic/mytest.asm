section .data

msg:    db "Input number: ", 0x0a
len:    dd $-msg

section .bss
inp:    resb 9

section .text
global main
main:
    ; write(1,msg,len)
    mov eax, 4
    mov ebx, 1
    mov ecx, msg
    mov edx, [len]
    int 80h

    mov eax, 3
    mov ebx, 0
    mov ecx, inp
    mov edx, 9
    int 80h

stop:
    mov eax, 4
    mov ebx, 1
    mov ecx, inp
    mov edx, 9
    int 80h
    ret