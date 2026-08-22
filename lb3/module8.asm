section .data
    ; Global variables for 8-bit calculations
    global a1, b1, c1, numerator1, denominator1, result1
    
    a1 dw 0
    b1 dw 0
    c1 dw 0
    numerator1 dd 0
    denominator1 dd 0
    result1 dd 0

    ; Messages for input
    msg_enta1 db "Enter a(signed8):", 0x0a
    len_enta1 equ $ - msg_enta1

    msg_entb1 db "Enter b(signed8):", 0x0a
    len_entb1 equ $ - msg_entb1

    msg_entc1 db "Enter c(signed8):", 0x0a
    len_entc1 equ $ - msg_entc1

    ; Messages for output
    msg_num db "Numerator: ", 0x0a
    len_num equ $ - msg_num

    msg_den db "Denominator: ", 0x0a
    len_den equ $ - msg_den

    msg_res db "Result: ", 0x0a
    len_res equ $ - msg_res

    msg_error db "error!", 0x0a
    len_error equ $ - msg_error

    newline db 0x0a

section .bss
    input_buffer resb 16
    output_buffer resb 16

section .text
    extern main8
global _start
_start:
    ; Input a,b,c(signed)
    ; a8
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_enta1
    mov edx, len_enta1
    int 0x80

    call read_number_signed
    jc error
    mov [a1], ax
    
    ; b8
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_entb1
    mov edx, len_entb1
    int 0x80

    call read_number_signed
    jc error
    mov [b1], ax

    ; c8
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_entc1
    mov edx, len_entc1
    int 0x80

    call read_number_signed
    jc error
    mov [c1], ax

    call main8
    
    ; Output results
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_num
    mov edx, len_num
    int 0x80
    mov eax, [numerator1]
    call print_number

    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, msg_den
    mov edx, len_den
    int 0x80
    mov eax, [denominator1]
    call print_number

    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    mov eax, 4
    mov ebx, 1
    mov ecx, msg_res
    mov edx, len_res
    int 0x80
    mov eax, [result1]
    call print_number

    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80

    jmp exit

error:
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_error
    mov edx, len_error
    int 0x80

exit:
    mov eax, 1
    mov ebx, 0
    int 0x80

read_number_signed:
    push ebx
    push ecx
    push edx
    push esi
    push edi

    ; reading
    mov eax, 3
    mov ebx, 0
    mov ecx, input_buffer
    mov edx, 16
    int 0x80

    ; esi - address for input_buffer
    mov esi, input_buffer
    call find_string_length
    cmp eax, 0
    je .read_error

    mov ecx, eax
    mov edi, esi
.check_digits:
    mov al, [edi]
    cmp al, 0x0a
    je .check_done
    cmp al, 0
    je .check_done

    cmp edi, input_buffer
    jne .not_first_char

    cmp al, '-'
    je .next_char

    cmp al, '0'
    jne .check_first_digit
    mov bl, [edi+1]
    cmp bl, 0
    je .check_done
    cmp bl, 0x0a
    je .check_done
    jmp .read_error

.check_first_digit:
    cmp al, '1'
    jb .read_error
    cmp al, '9'
    ja .read_error
    jmp .next_char

.not_first_char:
    cmp al, '-'
    je .read_error
    cmp al, '0'
    jb .read_error
    cmp al, '9'
    ja .read_error

.next_char:
    inc edi
    jmp .check_digits

.check_done:
    mov esi, input_buffer
    call string_to_int
    jc .read_error
    
    ; -128 to 127
    cmp eax, 127
    jg .read_error
    cmp eax, -128
    jl .read_error

    mov ax, ax
    clc
    jmp .read_exit

.read_error:
    stc

.read_exit:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret

string_to_int:
    push ebx
    push ecx
    push edx
    push esi

    xor eax, eax
    xor ebx, ebx
    xor ecx, ecx

    mov bl, [esi]
    cmp bl, '-'
    jne .cycle
    inc esi
    mov cl, 1 ; minus flag

.cycle:
    mov bl, [esi]
    cmp bl, 0
    je .cycle_done
    cmp bl, 0x0a
    je .cycle_done

    sub bl, '0'
    imul eax, 10
    jo .convert_error

    add eax, ebx
    jo .convert_error

    inc esi
    jmp .cycle

.cycle_done:
    test cl, cl
    jz .convert_success
    neg eax
    jo .convert_error

.convert_success:
    clc
    jmp .convert_exit

.convert_error:
    stc

.convert_exit:
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret

print_number:
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov edi, output_buffer
    add edi, 15
    mov byte [edi], 0

    mov ebx, 10

    test eax, eax
    jns .positive
    neg eax
    push 1
    jmp .convert

.positive:
    push 0

.convert:
    xor edx, edx
    div ebx
    add dl, '0'
    dec edi
    mov [edi], dl
    test eax, eax
    jnz .convert

    pop ecx
    test ecx, ecx
    jz .print
    dec edi
    mov byte [edi], '-'

.print:
    mov esi, edi
    mov ecx, output_buffer
    add ecx, 16
    sub ecx, edi

    mov eax, 4
    mov ebx, 1
    mov edx, ecx
    mov ecx, esi
    int 0x80

    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret

find_string_length:
    push esi
    xor eax, eax
.cycle:
    mov dl, [esi]
    cmp dl, 0
    je .done
    cmp dl, 0x0a
    je .done
    inc eax
    inc esi
    jmp .cycle
.done:
    pop esi
    ret