.386
.model flat, stdcall
option casemap:none

includelib kernel32.lib
DebugNumber PROTO :DWORD, :DWORD
DebugNumberInline PROTO :DWORD, :DWORD
DebugSpace PROTO
DebugNewLine PROTO
ExitProcess PROTO :DWORD

GetStdHandle PROTO :DWORD
WriteConsoleA PROTO :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
ReadConsoleA PROTO :DWORD, :DWORD, :DWORD, :DWORD, :DWORD
SetSeparator PROTO :DWORD
SetConsoleCP PROTO :DWORD
SetConsoleOutputCP PROTO :DWORD
ExitProcess PROTO :DWORD


.data
    _hyd_for_counter_1 BYTE 0
    _hyd_for_bound_1 DWORD 0
    _hyd_list_operand_1 BYTE 0
numberBuffer BYTE 128 DUP(0)
bytesWritten DWORD 0
outputSeparator DWORD 10
encode_error BYTE "Hydronic runtime error: encode expects a value in range [0..7]", 13, 10

.code
PrintNumber PROC value:DWORD, mode:DWORD, bits:DWORD
    LOCAL digitCount:DWORD
    LOCAL digitTotal:DWORD
    LOCAL base:DWORD
    LOCAL isNegative:DWORD
    LOCAL hOutput:DWORD

    push ebx
    push esi
    push edi

    mov isNegative, 0
    mov eax, value
    mov ecx, bits

    cmp ecx, 1
    jb PN_USE32
    cmp ecx, 32
    ja PN_USE32
    cmp ecx, 32
    je PN_MASK_DONE

    mov edx, 1
    shl edx, cl
    dec edx
    and eax, edx
    jmp PN_MASK_DONE

PN_USE32:
    mov ecx, 32

PN_MASK_DONE:
    cmp mode, 0
    jne PN_CHECK_SIGN

    mov BYTE PTR numberBuffer[0], al
    mov digitCount, 1
    jmp PN_PRINT

PN_CHECK_SIGN:
    cmp mode, 20
    jne PN_SELECT_BASE

    cmp ecx, 32
    je PN_SIGN32

    dec ecx
    bt eax, ecx
    jnc PN_SELECT_BASE

    inc ecx
    mov edx, 1
    shl edx, cl
    sub eax, edx

    mov isNegative, 1
    neg eax
    jmp PN_SELECT_BASE

PN_SIGN32:
    test eax, 80000000h
    jz PN_SELECT_BASE
    mov isNegative, 1
    neg eax

PN_SELECT_BASE:
    mov ebx, mode
    cmp ebx, 2
    je PN_BASE_OK
    cmp ebx, 8
    je PN_BASE_OK
    cmp ebx, 16
    je PN_BASE_OK
    mov ebx, 10

PN_BASE_OK:
    mov base, ebx
    mov digitCount, 0

    test eax, eax
    jnz PN_CONVERT
    push 0
    inc digitCount
    jmp PN_BUILD

PN_CONVERT:
    xor edx, edx
    mov ecx, base
    div ecx
    push edx
    inc digitCount
    test eax, eax
    jnz PN_CONVERT

PN_BUILD:
    mov eax, digitCount
    mov digitTotal, eax
    lea edi, numberBuffer

    cmp isNegative, 0
    je PN_WRITE_DIGITS
    mov BYTE PTR [edi], '-'
    inc edi
    inc digitTotal

PN_WRITE_DIGITS:
    mov ecx, digitCount

PN_WRITE_LOOP:
    pop eax
    cmp eax, 9
    jbe PN_DECIMAL_DIGIT
    add al, 'A' - 10
    jmp PN_STORE_DIGIT

PN_DECIMAL_DIGIT:
    add al, '0'

PN_STORE_DIGIT:
    mov BYTE PTR [edi], al
    inc edi
    loop PN_WRITE_LOOP

    mov eax, digitTotal
    mov digitCount, eax

PN_PRINT:
    invoke GetStdHandle, -11
    mov hOutput, eax
    invoke WriteConsoleA, hOutput, ADDR numberBuffer, digitCount, ADDR bytesWritten, 0

    mov eax, outputSeparator
    test eax, eax
    jz PN_NO_SEPARATOR

    mov BYTE PTR numberBuffer[0], al
    invoke WriteConsoleA, hOutput, ADDR numberBuffer, 1, ADDR bytesWritten, 0

PN_NO_SEPARATOR:

    pop edi
    pop esi
    pop ebx
    ret
PrintNumber ENDP


SetSeparator PROC value:DWORD
    mov eax, value
    and eax, 0FFh
    mov outputSeparator, eax
    ret
SetSeparator ENDP

ReadNumber PROC format:DWORD
    LOCAL buffer[128]:BYTE
    LOCAL charsRead:DWORD
    LOCAL hInput:DWORD
    LOCAL negative:DWORD

    push ebx
    push esi
    push edi

    invoke GetStdHandle, -10
    mov hInput, eax
    invoke ReadConsoleA, hInput, ADDR buffer, 127, ADDR charsRead, 0

    xor edi, edi
    mov negative, 0

    cmp format, 0
    jne RN_NUMERIC
    movzx edi, BYTE PTR buffer
    jmp RN_DONE

RN_NUMERIC:
    mov ebx, format
    cmp ebx, 20
    jne RN_BASE_OK
    mov ebx, 10

RN_BASE_OK:
    lea esi, buffer
    mov ecx, charsRead

RN_SKIP:
    test ecx, ecx
    jz RN_DONE
    movzx eax, BYTE PTR [esi]
    cmp al, ' '
    je RN_SKIP_CHAR
    cmp al, 9
    je RN_SKIP_CHAR
    cmp al, 13
    je RN_DONE
    cmp al, 10
    je RN_DONE
    jmp RN_SIGN

RN_SKIP_CHAR:
    inc esi
    dec ecx
    jmp RN_SKIP

RN_SIGN:
    cmp format, 20
    jne RN_PARSE
    cmp BYTE PTR [esi], '-'
    jne RN_PLUS
    mov negative, 1
    inc esi
    dec ecx
    jmp RN_PARSE

RN_PLUS:
    cmp BYTE PTR [esi], '+'
    jne RN_PARSE
    inc esi
    dec ecx

RN_PARSE:
    test ecx, ecx
    jz RN_DONE
    movzx edx, BYTE PTR [esi]

    cmp dl, '0'
    jb RN_DONE
    cmp dl, '9'
    jbe RN_DIGIT

    cmp dl, 'A'
    jb RN_LOWER
    cmp dl, 'F'
    jbe RN_UPPER

RN_LOWER:
    cmp dl, 'a'
    jb RN_DONE
    cmp dl, 'f'
    ja RN_DONE
    sub edx, 'a' - 10
    jmp RN_CHECK_DIGIT

RN_UPPER:
    sub edx, 'A' - 10
    jmp RN_CHECK_DIGIT

RN_DIGIT:
    sub edx, '0'

RN_CHECK_DIGIT:
    cmp edx, ebx
    jae RN_DONE
    imul edi, ebx
    add edi, edx
    inc esi
    dec ecx
    jmp RN_PARSE

RN_DONE:
    cmp negative, 0
    je RN_RETURN
    neg edi

RN_RETURN:
    mov eax, edi
    pop edi
    pop esi
    pop ebx
    ret
ReadNumber ENDP


.code
main PROC
        mov eax, 0

    invoke SetSeparator, eax

    mov eax, 0
    and eax, 15
    mov BYTE PTR [_hyd_for_counter_1], al
    mov eax, 11
    mov DWORD PTR [_hyd_for_bound_1], eax
_hyd_for_start_1:
    movzx eax, BYTE PTR [_hyd_for_counter_1]
    and eax, 15
    cmp eax, DWORD PTR [_hyd_for_bound_1]
    ja _hyd_for_end_1
    movzx ecx, BYTE PTR [_hyd_for_counter_1]
    and ecx, 15
    cmp ecx, 0
    je _hyd_list_read_2_0
    cmp ecx, 1
    je _hyd_list_read_2_1
    cmp ecx, 2
    je _hyd_list_read_2_2
    cmp ecx, 3
    je _hyd_list_read_2_3
    cmp ecx, 4
    je _hyd_list_read_2_4
    cmp ecx, 5
    je _hyd_list_read_2_5
    cmp ecx, 6
    je _hyd_list_read_2_6
    cmp ecx, 7
    je _hyd_list_read_2_7
    cmp ecx, 8
    je _hyd_list_read_2_8
    cmp ecx, 9
    je _hyd_list_read_2_9
    cmp ecx, 10
    je _hyd_list_read_2_10
    cmp ecx, 11
    je _hyd_list_read_2_11
    jmp list_index_error
_hyd_list_read_2_0:
    mov eax, 72
    jmp _hyd_list_read_done_2
_hyd_list_read_2_1:
    mov eax, 101
    jmp _hyd_list_read_done_2
_hyd_list_read_2_2:
    mov eax, 108
    jmp _hyd_list_read_done_2
_hyd_list_read_2_3:
    mov eax, 108
    jmp _hyd_list_read_done_2
_hyd_list_read_2_4:
    mov eax, 111
    jmp _hyd_list_read_done_2
_hyd_list_read_2_5:
    mov eax, 32
    jmp _hyd_list_read_done_2
_hyd_list_read_2_6:
    mov eax, 87
    jmp _hyd_list_read_done_2
_hyd_list_read_2_7:
    mov eax, 111
    jmp _hyd_list_read_done_2
_hyd_list_read_2_8:
    mov eax, 114
    jmp _hyd_list_read_done_2
_hyd_list_read_2_9:
    mov eax, 108
    jmp _hyd_list_read_done_2
_hyd_list_read_2_10:
    mov eax, 100
    jmp _hyd_list_read_done_2
_hyd_list_read_2_11:
    mov eax, 33
    jmp _hyd_list_read_done_2
_hyd_list_read_done_2:
    and eax, 255
    mov BYTE PTR [_hyd_list_operand_1], al
        movzx eax, BYTE PTR [_hyd_list_operand_1]
    and eax, 255

    invoke PrintNumber, eax, 0, 8

    movzx eax, BYTE PTR [_hyd_for_counter_1]
    and eax, 15
    cmp eax, DWORD PTR [_hyd_for_bound_1]
    je _hyd_for_end_1
    inc BYTE PTR [_hyd_for_counter_1]
    jmp _hyd_for_start_1
_hyd_for_end_1:
    invoke ExitProcess, 0
main ENDP


division_error:
    invoke ExitProcess, 1
list_index_error:
    invoke ExitProcess, 2
adrlist_error:
    invoke ExitProcess, 3
END main
