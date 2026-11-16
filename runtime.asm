.386
.model flat, stdcall
option casemap:none

includelib kernel32.lib

GetStdHandle PROTO :DWORD
WriteConsoleA PROTO :DWORD, :DWORD, :DWORD, :DWORD, :DWORD

SetConsoleCP PROTO :DWORD
SetConsoleOutputCP PROTO :DWORD

DebugNumberInline PROTO :DWORD, :DWORD
DebugNewLine PROTO
DebugSpace PROTO

.data
debugBuffer BYTE 128 DUP(0)
debugBytesWritten DWORD 0

.code

DebugNumber PROC value:DWORD, bits:DWORD
    invoke DebugNumberInline, value, bits
    invoke DebugNewLine
    ret
DebugNumber ENDP


DebugNumberInline PROC value:DWORD, bits:DWORD
    LOCAL digitCount:DWORD
    LOCAL hOutput:DWORD

    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov eax, value
    mov ecx, bits

    cmp ecx, 1
    jb DNI_USE32
    cmp ecx, 32
    ja DNI_USE32
    cmp ecx, 32
    je DNI_MASK_DONE

    mov edx, 1
    shl edx, cl
    dec edx
    and eax, edx
    jmp DNI_MASK_DONE

DNI_USE32:
    mov ecx, 32

DNI_MASK_DONE:
    mov digitCount, 0
    lea edi, debugBuffer

    test eax, eax
    jnz DNI_CONVERT

    mov BYTE PTR [edi], '0'
    inc edi
    mov digitCount, 1
    jmp DNI_PRINT

DNI_CONVERT:
    mov ebx, 10

DNI_LOOP:
    xor edx, edx
    div ebx
    push edx
    inc digitCount
    test eax, eax
    jnz DNI_LOOP

DNI_WRITE:
    pop eax
    add al, '0'
    mov BYTE PTR [edi], al
    inc edi
    dec digitCount
    jnz DNI_WRITE

    lea eax, debugBuffer
    sub edi, eax
    mov digitCount, edi

DNI_PRINT:
    invoke GetStdHandle, -11
    mov hOutput, eax

    invoke WriteConsoleA, hOutput, ADDR debugBuffer, digitCount, ADDR debugBytesWritten, 0

    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
DebugNumberInline ENDP


DebugSpace PROC
    mov BYTE PTR debugBuffer[0], ' '

    invoke GetStdHandle, -11
    invoke WriteConsoleA, eax, ADDR debugBuffer, 1, ADDR debugBytesWritten, 0

    ret
DebugSpace ENDP


DebugNewLine PROC
    mov BYTE PTR debugBuffer[0], 13
    mov BYTE PTR debugBuffer[1], 10

    invoke GetStdHandle, -11
    invoke WriteConsoleA, eax, ADDR debugBuffer, 2, ADDR debugBytesWritten, 0

    ret
DebugNewLine ENDP


END
