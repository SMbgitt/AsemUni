section .data
    extern a1, b1, c1
    extern numerator1, denominator1, result1
section .text
global main8
main8:
    ;(a+b*c-1)/(a/3+1)
    
    ; b * c
    mov al, [b1]
    mov bl, [c1]
    imul bl              ; AX = b * c
    mov cx, ax
    
    ; a + (b * c)
    movsx ax, byte [a1]
    add ax, cx
    
    ; (a + b * c) - 1
    sub ax, 1
    mov dx, ax
    mov [numerator1], ax

    ; a / 3
    mov al, [a1]
    cbw                  ; расширяем AL до AX
    mov bl, 3
    idiv bl
    
    ; (a / 3) + 1
    movsx bx, al
    add bx, 1
    mov [denominator1], bx

    ;(a+b*c-1)/(a/3+1)
    mov ax, dx
    cwd
    idiv bx
    mov [result1], ax
    ret