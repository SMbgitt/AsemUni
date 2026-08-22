section .data
    ; Сообщения для ввода
    prompt_a     db 'Enter a: ', 0
    prompt_b     db 'Enter b: ', 0  
    prompt_c     db 'Enter c: ', 0
    result_msg   db 'Result: ', 0
    newline      db 10, 0
    
    ; Формула для вычисления: (a * b + c - a)
    
section .bss
    ; Буферы для ввода чисел
    a_buffer resb 16
    b_buffer resb 16
    c_buffer resb 16
    result_buffer resb 16
    
    ; Переменные для чисел
    a_num resd 1
    b_num resd 1
    c_num resd 1
    result_num resd 1

section .text
global main

main:
    ; Ввод числа a
    mov eax, 4
    mov ebx, 1
    mov ecx, prompt_a
    mov edx, 9
    int 0x80
    
    mov eax, 3
    mov ebx, 0
    mov ecx, a_buffer
    mov edx, 16
    int 0x80
    
    ; Ввод числа b
    mov eax, 4
    mov ebx, 1
    mov ecx, prompt_b
    mov edx, 9
    int 0x80
    
    mov eax, 3
    mov ebx, 0
    mov ecx, b_buffer
    mov edx, 16
    int 0x80
    
    ; Ввод числа c
    mov eax, 4
    mov ebx, 1
    mov ecx, prompt_c
    mov edx, 9
    int 0x80
    
    mov eax, 3
    mov ebx, 0
    mov ecx, c_buffer
    mov edx, 16
    int 0x80

    ; Преобразование строк в числа
    mov esi, a_buffer
    call string_to_int
    mov [a_num], eax
    
    mov esi, b_buffer
    call string_to_int
    mov [b_num], eax
    
    mov esi, c_buffer
    call string_to_int
    mov [c_num], eax

    ; Вычисление результата: (a * b + c - a)
    mov eax, [a_num]
    mov ebx, [b_num]
    imul ebx            ; eax = a * b
    
    mov ecx, [c_num]
    add eax, ecx        ; eax = a*b + c
    
    mov ecx, [a_num]
    sub eax, ecx        ; eax = a*b + c - a
    
    mov [result_num], eax

    ; Преобразование результата в строку
    mov eax, [result_num]
    mov edi, result_buffer
    call int_to_string

    ; Вывод результата
    mov eax, 4
    mov ebx, 1
    mov ecx, result_msg
    mov edx, 8
    int 0x80
    
    mov eax, 4
    mov ebx, 1
    mov ecx, result_buffer
    mov edx, 16
    int 0x80
    
    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    ; Завершение программы
    mov eax, 1
    mov ebx, 0
    int 0x80

; Функция преобразования строки в число
; Вход: ESI - указатель на строку
; Выход: EAX - число
string_to_int:
    xor eax, eax
    xor ebx, ebx
    xor ecx, ecx
    
.convert_loop:
    mov bl, [esi]
    cmp bl, 10     ; Проверка на новую строку
    je .done
    cmp bl, 0      ; Проверка на конец строки
    je .done
    cmp bl, '0'
    jb .done
    cmp bl, '9'
    ja .done
    
    sub bl, '0'    ; Преобразование символа в цифру
    imul eax, 10
    add eax, ebx
    inc esi
    jmp .convert_loop
    
.done:
    ret

; Функция преобразования числа в строку
; Вход: EAX - число, EDI - буфер для строки
; Выход: EDI - указатель на строку
int_to_string:
    push ebx
    push ecx
    push edx
    push edi
    
    test eax, eax
    jnz .not_zero
    ; Обработка нуля
    mov byte [edi], '0'
    mov byte [edi+1], 0
    jmp .done
    
.not_zero:
    mov ebx, 10
    xor ecx, ecx    ; Счетчик цифр
    
    ; Сохраняем знак
    test eax, eax
    jns .divide_loop
    neg eax
    mov byte [edi], '-'
    inc edi
    
.divide_loop:
    xor edx, edx
    div ebx         ; EDX:EAX / 10
    add dl, '0'
    push dx
    inc ecx
    test eax, eax
    jnz .divide_loop
    
    ; Извлекаем цифры из стека
.pop_loop:
    pop ax
    mov [edi], al
    inc edi
    loop .pop_loop
    
.done:
    mov byte [edi], 0  ; Завершающий ноль
    pop edi
    pop edx
    pop ecx
    pop ebx
    ret