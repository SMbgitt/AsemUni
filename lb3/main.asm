section .data
    ; Global variables
    global a_1, b_1, a_2, b_2, result_1, result_2
    
    a_1 dw 0
    b_1 dw 0
    a_2 dw 0
    b_2 dw 0
    result_1 dd 0
    result_2 dd 0
    
    ; Messages for input
    msg_input_a_s db "Enter a (signed): ", 0x0a
    len_input_a_s equ $-msg_input_a_s
    
    msg_input_b_s db "Enter b (signed): ", 0x0a
    len_input_b_s equ $-msg_input_b_s
    
    msg_input_a_us db "Enter a (unsigned): ", 0x0a
    len_input_a_us equ $-msg_input_a_us
    
    msg_input_b_us db "Enter b (unsigned): ", 0x0a
    len_input_b_us equ $-msg_input_b_us
    
    msg_result_1 db "Result 1: ", 0x0a
    len_result_1 equ $-msg_result_1
    
    msg_result_2 db "Result 2: ", 0x0a
    len_result_2 equ $-msg_result_2
    
    msg_error db "error!", 0x0a
    len_error equ $-msg_error
    
    newline db 0x0a

section .bss
    input_buffer resb 16 ; reservation for 16 bytes, address - 4 bytes
    output_buffer resb 16

section .text
    extern ifelse_signed, ifelse_unsigned
global _start
_start:
    ; Input signed variables (a_1, b_1)
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_input_a_s
    mov edx, len_input_a_s
    int 0x80
    
    call read_number_signed  
    ; jc - CF == 1 - error
    jc error
    mov [a_1], ax
    
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_input_b_s
    mov edx, len_input_b_s
    int 0x80
    
    call read_number_signed
    ; CF == 1 - error
    jc error
    mov [b_1], ax
    
    ; function for result - lab2
    call ifelse_signed
    
    ; input unsigned variables (a_2, b_2)
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_input_a_us
    mov edx, len_input_a_us
    int 0x80
    
    call read_number_unsigned
    jc error
    mov [a_2], ax
    
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_input_b_us
    mov edx, len_input_b_us
    int 0x80
    
    call read_number_unsigned
    jc error
    mov [b_2], ax
    
    call ifelse_unsigned
    
    ; printing results
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_result_1
    mov edx, len_result_1
    int 0x80
    
    mov eax, [result_1]
    call print_number
    
    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 1
    int 0x80
    
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_result_2
    mov edx, len_result_2
    int 0x80
    
    mov eax, [result_2]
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

; FUNCTION FOR READING SIGNED VARIABLES
; RANGE: FROM -32768 TO 32767
read_number_signed:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
    ; reading string
    mov eax, 3
    mov ebx, 0
    mov ecx, input_buffer
    mov edx, 16
    int 0x80
    
    ; esi - address for input_buffer
    mov esi, input_buffer
    call find_string_length
    cmp eax, 0
    ; je - if eax == 0
    je .read_error
    
    ; checking for invalid input - letters etc.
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
    
    ; checnkig out of range
    cmp eax, 32767
    jg .read_error ; eax > 32767
    cmp eax, -32768
    jl .read_error ; eax < -32768
    
    mov ax, ax ; lower part of number - 16bit
    clc ; CF == 0
    jmp .read_exit

.read_error:
    stc ; CF == 1 - error

.read_exit:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret

; FUNCTION FOR READING UNSIGNED VARIABLES 
; RANGE: FROM 0 TO 65535
read_number_unsigned:
    push ebx
    push ecx
    push edx
    push esi
    push edi
    
    ; reading string
    mov eax, 3
    mov ebx, 0
    mov ecx, input_buffer
    mov edx, 16
    int 0x80
    
    mov esi, input_buffer
    call find_string_length
    cmp eax, 0
    je .read_error
    
    ; checking for invalid input
    mov ecx, eax
    mov edi, esi
.check_digits:
    mov al, [edi]
    cmp al, 0x0a
    je .check_done
    cmp al, 0
    je .check_done
    
    cmp al, '0'
    jb .read_error
    cmp al, '9'
    ja .read_error
    
    cmp edi, input_buffer
    jne .next_char
    
    cmp al, '0'
    jne .next_char
    
    mov bl, [edi+1]
    cmp bl, 0
    je .check_done
    cmp bl, 0x0a
    je .check_done
    jmp .read_error

.next_char:
    inc edi
    jmp .check_digits

.check_done:
    ; making int
    mov esi, input_buffer
    call string_to_int
    jc .read_error
    
    ; cheching range
    cmp eax, 65535
    ja .read_error
    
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
    
    ; searching minus
    mov bl, [esi]
    cmp bl, '-'
    jne .cycle
    inc esi
    mov cl, 1  ; flag for minus

.cycle:
    mov bl, [esi]
    cmp bl, 0
    je .cycle_done
    cmp bl, 0x0a
    je .cycle_done
    
    ; from string to int
    sub bl, '0'
    
    ; eax = eax * 10
    imul eax, 10
    jo .convert_error ; overflow
    
    ; eax = eax + new number
    add eax, ebx
    jo .convert_error
    
    inc esi
    jmp .cycle

.cycle_done:
    test cl, cl
    jz .convert_success ; if zero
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
    
    ; searching minus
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
    
    ; adding minus if it was
    pop ecx
    test ecx, ecx
    jz .print
    dec edi
    mov byte [edi], '-'

.print:
    ; counting length
    mov esi, edi
    mov ecx, output_buffer
    add ecx, 16
    sub ecx, edi
    
    ; printing result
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