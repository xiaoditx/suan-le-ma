; main.asm
; 链接时依赖 kernel32.lib（或 kernel32.dll）

; ---------------------------------------
; 文件内的所有功能函数，如果没有注释，均采用
; Microsoft x64调用约定，但不需要影子空间
; ---------------------------------------

bits 64
default rel

; 从kernel32.dll导入的函数
extern GetStdHandle
extern WriteConsoleA
extern ReadConsoleA
extern ExitProcess
extern SetConsoleCP
extern SetConsoleOutputCP

; 常量表
STD_INPUT_HANDLE  equ -10
STD_OUTPUT_HANDLE equ -11

; 程序静态数据
section .data
    ; 期待的问题输入以及答案字符串
    question1      db "你有没有驾照？", 13, 10, 0
    question2      db "有就请出示驾照", 13, 10, 0
    answer1        db "有", 13, 10, 0
    answer2        db "算了嘛警官", 13, 10, 0

section .bss
    stdin_handle   resq 1
    stdout_handle  resq 1
    bytes_read     resq 1
    bytes_written  resq 1
    input_buffer   resb 256           ; 最大读取 255 个字符 + 结尾

section .text
    global _start

; [函数] 主程序
_start:
    ; 函数序言
    push rbp
    mov rbp,rsp
    sub rsp,32      ; 准备影子空间

    ; ----------环境准备------------
    
    ; 设置控制台代码页到65001（UTF-8）以防乱码
    mov rcx, 65001
    call SetConsoleOutputCP
    mov rcx, 65001
    call SetConsoleCP   
    
    ; 获取标准输出句柄
    mov rcx, STD_OUTPUT_HANDLE
    call GetStdHandle
    mov [stdout_handle], rax

    ; 获取标准输入句柄
    mov rcx, STD_INPUT_HANDLE
    call GetStdHandle
    mov [stdin_handle], rax
    
    ; ---------环境准备完毕------------
    
    ; 条件循环，当输入与问题1、2均不匹配时跳出
    .loop:
        ; 读取一行输入
        call get_input
        
        ; 把输入和问题1比较
        mov rcx, input_buffer
        mov rdx, question1
        call if_string_equal
        ; 结果为则去与问题2比较
        cmp rax, 0
        je .next_cmp
        
        ; 输入为问题1，输出回答1
        mov rcx, answer1
        call print
        
        ; 跳至循环首
        jmp .loop

    .next_cmp:
        ; 和问题2进行比较
        mov rcx, input_buffer
        mov rdx, question2
        call if_string_equal
        
        ; 如果为0，跳出循环
        cmp rax, 0
        je .loop_done

        ; 输入为问题2，输出回答2
        mov rcx, answer2
        call print

        ; 跳至循环首
        jmp .loop

    .loop_done:     ; 循环跳出
    
    ; 退出
    ; ExitProcess(0)
    xor ecx, ecx
    call ExitProcess
    
    ; 理论上执行不到这里，为了特殊情况考虑还是写一下比较好
    add rsp, 32
    leave
    ret


; [函数] 输入
; 该函数无参数，结果写入全局输入buffer
; 自动附加结尾0，最高255字
get_input:
    ; 函数序言
    push rbp
    mov rbp,rsp
    
    ; ReadConsoleA(
    ;   handle, buffer_ptr, max_size, &read, NULL
    ; )
    mov rcx, [stdin_handle]
    lea rdx, [input_buffer]
    mov r8, 255   ; 最多读 255 个字符
    lea r9, [bytes_read]
    sub rsp, 48     ; 影子空间+数据+对齐 32+8+8
    mov [rsp+32],0  ; 传入NULL
    call ReadConsoleA
    add rsp, 48
    
    ; 在结尾补0
    mov rax, [bytes_read]
    lea rcx, [input_buffer]
    mov byte [rcx + rax], 0
    
    ; mov rax,input_buffer
    
    ; 函数尾声
    leave
    ret


; [函数] 输出
; 参数:
; - str_pointer 欲输出的字符串指针，置于rcx，需要结尾0
print:
    ; 函数序言
    push rbp
    mov rbp,rsp
    sub rsp,48

    ; 统计字符串长度
    push rcx
    xor r8,r8
    .loop:
        ; 使用r8计数，因为下面的调用正好是r8传长度
        mov dl,byte [rcx]
        cmp dl,0
        je .done
        inc rcx
        inc r8
        jmp .loop
    .done:
    pop rcx
    
    ; WriteConsoleA(
    ;   handle, str_ptr, length, &written, NULL
    ; )
    mov rdx, rcx
    mov rcx, [stdout_handle]
    ; r8在上面已经写好长度数据了
    lea r9, [bytes_written]
    mov qword [rsp+32], 0
    call WriteConsoleA

    ; 函数尾声
    leave
    ret

; [函数] 字符串是否相等
; 接收两个以\0结尾的字符串，比较是否相等
; 参数:
; - str1 欲比较字符串1，存在rcx
; - str2 欲比较字符串2，存在rdx
; 返回值:
; 存于rax，无符号整数，如果为0，字符串不同，如果为1，字符串相同
if_string_equal:
    push rbp
    mov rbp,rsp
    
    xor r8,r8
    .loop:
        mov al,byte [rcx+r8]
        mov r9b,byte [rdx+r8]
        cmp al,r9b
        jne .not_match
        cmp al,0
        je .match
        inc r8
        jmp .loop
    .not_match:
        xor rax, rax
        jmp .done
    .match:
        mov rax,1
    .done:    
    leave
    ret