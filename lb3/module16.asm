section .data
    ; Global variables for 16-bit calculations
    global a2, b2, c2, numerator2, denominator2, result2
    
    a2 dw 0
    b2 dw 0
    c2 dw 0
    numerator2 dq 0
    denominator2 dq 0
    result2 dq 0

    ; Messages for input
    msg_enta2 db "Enter a(unsigned16):", 0x0a
    len_enta2 equ $ - msg_enta2

    msg_entb2 db "Enter b(unsigned16):", 0x0a
    len_entb2 equ $ - msg_entb2

    msg_entc2 db "Enter c(unsigned16):", 0x0a
    len_entc2 equ $ - msg_entc2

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
    extern main16
global _start
_start:
    ; Input a,b,c(unsigned16)
    ; a16
    mov rax, 1                   ; sys_write
    mov rdi, 1
    mov rsi, msg_enta2
    mov rdx, len_enta2
    syscall

    call read_number_unsigned
    jc error
    mov [a2], ax
    
    ; b16
    mov rax, 1                   ; sys_write
    mov rdi, 1
    mov rsi, msg_entb2
    mov rdx, len_entb2
    syscall

    call read_number_unsigned
    jc error
    mov [b2], ax

    ; c16
    mov rax, 1                   ; sys_write
    mov rdi, 1
    mov rsi, msg_entc2
    mov rdx, len_entc2
    syscall

    call read_number_unsigned
    jc error
    mov [c2], ax

    call main16
    
    ; Output results
    mov rax, 1                   ; sys_write
    mov rdi, 1
    mov rsi, msg_num
    mov rdx, len_num
    syscall
    
    mov rax, [numerator2]
    call print_number

    mov rax, 1                   ; sys_write
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall

    mov rax, 1                   ; sys_write
    mov rdi, 1
    mov rsi, msg_den
    mov rdx, len_den
    syscall
    
    mov rax, [denominator2]
    call print_number

    mov rax, 1                   ; sys_write
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall

    mov rax, 1                   ; sys_write
    mov rdi, 1
    mov rsi, msg_res
    mov rdx, len_res
    syscall
    
    mov rax, [result2]
    call print_number

    mov rax, 1                   ; sys_write
    mov rdi, 1
    mov rsi, newline
    mov rdx, 1
    syscall

    jmp exit

error:
    mov rax, 1                   ; sys_write
    mov rdi, 1
    mov rsi, msg_error
    mov rdx, len_error
    syscall

exit:
    mov rax, 60                  ; sys_exit
    mov rdi, 0
    syscall

read_number_unsigned:
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi
    
    ; reading string
    mov rax, 0                   ; sys_read
    mov rdi, 0
    mov rsi, input_buffer
    mov rdx, 16
    syscall
    
    mov rsi, input_buffer
    call find_string_length
    cmp rax, 0
    je .read_error
    
    ; checking for invalid input
    mov rcx, rax
    mov rdi, rsi
.check_digits:
    mov al, [rdi]
    cmp al, 0x0a
    je .check_done
    cmp al, 0
    je .check_done
    
    cmp al, '0'
    jb .read_error
    cmp al, '9'
    ja .read_error
    
    cmp rdi, input_buffer
    jne .next_char
    
    cmp al, '0'
    jne .next_char
    
    mov bl, [rdi+1]
    cmp bl, 0
    je .check_done
    cmp bl, 0x0a
    je .check_done
    jmp .read_error

.next_char:
    inc rdi
    jmp .check_digits

.check_done:
    ; making int
    mov rsi, input_buffer
    call string_to_int
    jc .read_error
    
    ; checking range
    cmp rax, 65535
    ja .read_error
    
    mov ax, ax
    clc
    jmp .read_exit

.read_error:
    stc

.read_exit:
    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    ret

string_to_int:
    push rbx
    push rcx
    push rdx
    push rsi

    xor rax, rax
    xor rbx, rbx
    xor rcx, rcx

.cycle:
    mov bl, [rsi]
    cmp bl, 0
    je .cycle_done
    cmp bl, 0x0a
    je .cycle_done

    sub bl, '0'
    imul rax, 10
    jc .convert_error

    add rax, rbx
    jc .convert_error

    inc rsi
    jmp .cycle

.cycle_done:
    clc
    jmp .convert_exit

.convert_error:
    stc

.convert_exit:
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    ret

print_number:
    push rax
    push rbx
    push rcx
    push rdx
    push rsi
    push rdi

    mov rdi, output_buffer
    add rdi, 15
    mov byte [rdi], 0

    mov rbx, 10

    test rax, rax
    jns .positive
    neg rax
    push 1
    jmp .convert

.positive:
    push 0

.convert:
    xor rdx, rdx
    div rbx
    add dl, '0'
    dec rdi
    mov [rdi], dl
    test rax, rax
    jnz .convert

    pop rcx
    test rcx, rcx
    jz .print
    dec rdi
    mov byte [rdi], '-'

.print:
    mov rsi, rdi
    mov rdx, output_buffer
    add rdx, 16
    sub rdx, rdi

    mov rax, 1                   ; sys_write
    mov rdi, 1
    syscall

    pop rdi
    pop rsi
    pop rdx
    pop rcx
    pop rbx
    pop rax
    ret

find_string_length:
    push rsi
    xor rax, rax
.cycle:
    mov dl, [rsi]
    cmp dl, 0
    je .done
    cmp dl, 0x0a
    je .done
    inc rax
    inc rsi
    jmp .cycle
.done:
    pop rsi
    ret