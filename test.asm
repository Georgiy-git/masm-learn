includelib kernel32.lib

extern WriteFile:proc
extern GetStdHandle:proc

.code
str_size proc
;rcx - адрес первого байта строки 
;с завршающим нулевым байтом
    mov rax, 0
iter_start:
    mov dl, byte ptr [rcx + rax]
    cmp dl, 0
    jz end_proc
    inc ax
    jmp iter_start
end_proc:
    ret
str_size endp

output proc
;rcx - адрес первого байта строки
    call str_size
    mov r8, rax
    mov rdx, rcx
    sub rsp, 40
    mov rcx, -11
    call GetStdHandle
    mov rcx, rax
    mov r9, 0
    mov qword ptr [rsp + 32], 0
    call WriteFile
    add rsp, 40
    ret
output endp

int_to_str proc
;ecx - число (не более 7 знаков)
    push rbp
    mov rbp, rsp
    sub rsp, 8
    mov rbx, 6
    mov r8, 10
iter_start:
    mov edx, 0
    mov eax, ecx
    div r8
    add dl, "0"
    mov byte ptr [rsp + rbx], dl
    mov ecx, eax
    cmp rbx, 0
    jz end_proc
    dec rbx
    jmp iter_start
end_proc:
    mov byte ptr [rsp+7], 0
    mov rax, [rsp]
    mov rsp, rbp
    pop rbp
    ret
int_to_str endp

output_int proc
;ecx - число
    push rbp
    mov rbp, rsp
    call int_to_str
    push rax
    mov rcx, rsp
    call output
    mov rsp, rbp
    pop rbp
    ret
output_int endp

.data
    text byte " ", 0

.code
main proc
    in al, 96
    mov text, al
    lea rcx, text
    call output
    ret
main endp
end