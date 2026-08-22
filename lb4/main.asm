section .data
    msg_enter_min db 'Enter minimum value (D): ', 0
    msg_enter_max db 'Enter maximum value (C): ', 0
    msg_result db 'Count of numbers in range D..C: ', 0
    msg_newline db 0x0A, 0
    msg_no_numbers db 'No numbers in range found', 0
    msg_range_error db 'Error: C must be >= D', 0
    
section .bss
    min_value resw 1      ; минимальное значение D
    max_value resw 1      ; максимальное значение C
    count resd 1          ; счетчик чисел (32-битный)

section .text
    global _start
    extern print_string, input_signed, print_signed, check_arguments
    extern read_file, parse_signed_number, file_buffer

_start:
    ; Проверка аргументов командной строки
    call check_arguments    
    jc .exit               ; если ошибка - выход

    ; Чтение файла         
    call read_file         
    jc .exit               ; если ошибка - выход

    ; Ввод границ интервала
    ; Ввод D (минимальное значение)
    mov esi, msg_enter_min
    call print_string        
    call input_signed        
    jc .exit                
    mov [min_value], ax       

    ; Ввод C (максимальное значение)
    mov esi, msg_enter_max
    call print_string     
    call input_signed       
    jc .exit               
    mov [max_value], ax       

    ; Проверка, что C >= D
    mov cx, [min_value]
    cmp ax, cx
    jge .valid_range
    
    ; Ошибка: C < D
    mov esi, msg_range_error
    call print_string
    jmp .exit

.valid_range:
    ; Обнуление счетчика
    mov dword [count], 0
    
    ; Парсинг чисел из файла и подсчет
    mov esi, file_buffer   ; ESI = указатель на данные файла

.parse_and_count_loop:
    call parse_signed_number  ; парсим одно число из файла
    jc .parse_done           ; если конец файла или ошибка - выходим
    
    ; Проверка попадания в интервал D..C
    cmp ax, [min_value]
    jl .skip_number         ; если число < D - пропускаем
    cmp ax, [max_value]
    jg .skip_number         ; если число > C - пропускаем
    
    ; Число в интервале - увеличиваем счетчик
    inc dword [count]       ; увеличиваем счетчик на 1
    
.skip_number:
    jmp .parse_and_count_loop ; продолжаем парсинг

.parse_done:
    ; Проверка, были ли числа в интервале
    cmp dword [count], 0
    jne .show_result
    
    ; Ни одного числа не найдено
    mov esi, msg_no_numbers
    call print_string
    mov esi, msg_newline
    call print_string
    jmp .exit

.show_result:
    ; Вывод результата
    mov esi, msg_result
    call print_string        
    
    ; Вывод количества как знакового числа
    mov eax, [count]        ; загружаем счетчик
    cmp eax, 32767          ; проверяем, помещается ли в 16 бит
    jle .print_count
    
    ; Если больше 32767, выводим 32767 (максимум для 16-битного)
    mov eax, 32767
    
.print_count:
    call print_signed       ; выводим количество
    
    ; Вывод перевода строки
    mov esi, msg_newline
    call print_string        

.exit:
    mov eax, 1              ; системный вызов exit
    mov ebx, 0              ; код возврата 0
    int 0x80