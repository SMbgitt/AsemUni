section .data
    extern a2, b2, c2
    extern numerator2, denominator2, result2
section .text
global main16

main16:
    ; (a+b*c-1)/(a/3+1)
    movzx rax, word [b2]
    movzx rbx, word [c2]
    imul rbx                ; rax = b * c 


    movzx rcx, word [a2]
    add rax, rcx            ; rax = rax + a

    ; (a + b * c) - 1
    sub rax, 1
    mov [numerator2], rax

    ; a / 3
    movzx rax, word [a2]
    mov rbx, 3
    cqo
    idiv rbx               ; rax = a / 3 (знаковое)

    ; (a / 3) + 1
    add rax, 1
    mov [denominator2], rax

    ; (a+b*c-1)/(a/3+1)
    mov rax, [numerator2]
    cqo
    idiv qword [denominator2]
    mov [result2], rax
    
    ret