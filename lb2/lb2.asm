section .data
    extern a, b
    extern a1, b1
    extern result
section .text
global mainsign
mainsign:
    movsx eax, word[a]    ; Загружаем a в EAX
    movsx ebx, word[b]    ; Загружаем b в EBX
    cmp eax, ebx          ; Сравниваем a и b
    je @a_eq_b
    jg @a_greater_b
    
    ; a < b: result = (b / 8) * b
    movsx eax, word[b]    ; EAX = b
    mov ecx, 8
    cdq                   ; Расширяем EAX в EDX:EAX
    idiv ecx              ; EAX = b / 8
    movsx ebx, word[b]    ; EBX = b (загружаем снова)
    imul eax, ebx         ; EAX = (b / 8) * b
    mov [result], eax
    jmp @end_if
    
@a_eq_b:
    mov dword[result], 23
    jmp @end_if
    
@a_greater_b:
    ; result = (a + b) / (a - 1)
    movsx eax, word[a]    ; EAX = a
    movsx ebx, word[b]    ; EBX = b
    mov ecx, eax          ; ECX = a
    add eax, ebx          ; EAX = a + b
    sub ecx, 1            ; ECX = a - 1
    cdq                   ; Расширяем EAX в EDX:EAX
    idiv ecx              ; EAX = (a + b) / (a - 1)
    mov [result], eax
    
@end_if:
    ret

global mainu
mainu:
    movzx eax, word[a1]   ; Загружаем a1 в EAX (без знака)
    movzx ebx, word[b1]   ; Загружаем b1 в EBX (без знака)
    cmp eax, ebx
    je @u_eq_b
    ja @u_greater_b
    
    ; a < b: result = (b / 8) * b
    movzx eax, word[b1]   ; EAX = b
    mov ecx, 8
    xor edx, edx          ; Обнуляем EDX для деления
    div ecx               ; EAX = b / 8
    movzx ebx, word[b1]   ; EBX = b (загружаем снова)
    mul ebx               ; EDX:EAX = (b / 8) * b
    mov [result], eax     ; Сохраняем младшие 32 бита
    jmp @u_end_if
    
@u_eq_b:
    mov dword[result], 23
    jmp @u_end_if
    
@u_greater_b:
    ; result = (a + b) / (a - 1)
    movzx eax, word[a1]   ; EAX = a
    movzx ebx, word[b1]   ; EBX = b
    mov ecx, eax          ; ECX = a
    add eax, ebx          ; EAX = a + b
    sub ecx, 1            ; ECX = a - 1
    xor edx, edx          ; Обнуляем EDX для деления
    div ecx               ; EAX = (a + b) / (a - 1)
    mov [result], eax
    
@u_end_if:
    ret