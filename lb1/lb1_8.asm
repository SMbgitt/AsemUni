section .data
    extern a, b, c
    extern numerator, denominator, result
section .text
global main8
main8:
    ;(a+b*c-1)/(a/3+1)
    
    ; b * c
    mov al, [b]
    mov bl, [c]
    imul bl              ; AX = b * c
    mov cx, ax
    
    ; a + (b * c)
    movsx ax, byte [a]
    add ax, cx
    
    ; (a + b * c) - 1
    sub ax, 1
    mov dx, ax
    mov [numerator], ax

    ; a / 3
    mov al, [a]
    cbw                  ; расширяем AL до AX
    mov bl, 3
    idiv bl
    
    ; (a / 3) + 1
    movsx bx, al
    add bx, 1
    mov [denominator], bx

    ;(a+b*c-1)/(a/3+1)
    mov ax, dx
    cwd
    idiv bx
    mov [result], ax
    ret