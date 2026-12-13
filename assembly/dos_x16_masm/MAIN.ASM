; main16.asm
; 16-bit DOS version
; Assembler: MASM 5.00 or above
; Linker:    LINK

.8086
.MODEL small
.STACK 200h

.DATA
    ; Zero-terminated strings for questions and answers.
    question1   db "Do you have a driver's license?",0
    answer1     db "Yes.",0
    question2   db "Please show me your license.",0
    answer2     db "Never mind, officer.",0

    ; Carriage return + Line feed
    crlf        db 13,10,0

    ; Buffer for INT 21h AH=0Ah (buffered input)
    ; Byte 0: Maximum characters allowed (excluding Enter key)
    ; Byte 1: Actual characters read (filled by DOS)
    ; Bytes 2+: The input characters, followed by 0Dh (Enter)
    in_max      db 254
    in_len      db 0
    in_buf      db 255 dup(0)

.CODE

; ------------------------------------------------------------
; print_cstr
; Print a zero-terminated string to standard output.
; Entry: DX = pointer to string
; ------------------------------------------------------------
print_cstr PROC NEAR
    push ax
    push si
    mov  si, dx
print_cstr_loop:
    mov  al, [si]
    test al, al
    jz   print_cstr_done
    mov  dl, al
    mov  ah, 02h
    int  21h
    inc  si
    jmp  print_cstr_loop
print_cstr_done:
    pop  si
    pop  ax
    ret
print_cstr ENDP

; ------------------------------------------------------------
; str_eq
; Compare the user input with a zero-terminated string.
; Entry: SI = pointer to target string
;        DI = pointer to input buffer
;        CX = length of the input
; Exit:  AL = 1 if equal, 0 if not equal
; ------------------------------------------------------------
str_eq PROC NEAR
    push si
    push di
    push cx
str_eq_loop:
    jcxz str_eq_check_end
    mov  al, [di]
    cmp  al, [si]
    jne  str_eq_no
    inc  si
    inc  di
    dec  cx
    jmp  str_eq_loop
str_eq_check_end:
    cmp  byte ptr [si], 0
    jne  str_eq_no
    mov  al, 1
    jmp  str_eq_done
str_eq_no:
    xor  al, al
str_eq_done:
    pop  cx
    pop  di
    pop  si
    ret
str_eq ENDP

; ------------------------------------------------------------
; main
; ------------------------------------------------------------
main PROC
    mov ax, @data
    mov ds, ax

main_loop:
    ; Clear input length (just to be safe)
    mov byte ptr [in_len], 0

    ; Read a line from standard input (no prompt)
    lea dx, in_max
    mov ah, 0Ah
    int 21h

    ; Print CRLF to move to the next line after user presses Enter.
    ; If the screen is full, DOS will automatically scroll it up by 1 line.
    lea dx, crlf
    call print_cstr

    ; Compare input with question1
    lea si, question1
    lea di, in_buf
    mov cl, [in_len]
    xor ch, ch
    call str_eq
    cmp al, 1
    jne try_q2

    ; Print answer1
    lea dx, answer1
    call print_cstr

    ; Print CRLF again. 
    ; This ensures answer1 stays on the second-to-last line, 
    ; and the cursor moves to the last line for the next input.
    lea dx, crlf
    call print_cstr
    jmp main_loop

try_q2:
    ; Compare input with question2
    lea si, question2
    lea di, in_buf
    mov cl, [in_len]
    xor ch, ch
    call str_eq
    cmp al, 1
    jne exit_prog

    ; Print answer2
    lea dx, answer2
    call print_cstr

    ; Print CRLF again.
    lea dx, crlf
    call print_cstr
    jmp main_loop

exit_prog:
    ; Exit to DOS
    mov ax, 4C00h
    int 21h
main ENDP

END main