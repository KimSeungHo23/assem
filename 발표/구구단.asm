
.386
.model flat, stdcall
option casemap:none

includelib kernel32.lib

STD_INPUT_HANDLE EQU -10
STD_OUTPUT_HANDLE EQU -11

GetStdHandle PROTO STDCALL :DWORD
WriteConsoleA PROTO STDCALL :DWORD, :PTR BYTE, :DWORD, :PTR DWORD, :DWORD
ReadConsoleA PROTO STDCALL :DWORD, :PTR BYTE, :DWORD, :PTR DWORD, :DWORD
ExitProcess PROTO STDCALL :DWORD

.data

hInput DWORD ?
hOutput DWORD ?

bytesWritten DWORD ?
bytesRead DWORD ?

tableNumber DWORD ?
currentNumber DWORD ?

inputBuffer BYTE 16 DUP(0)
outputChar BYTE ?

tensDigit BYTE ?
onesDigit BYTE ?

msgTitle BYTE "=== Multiplication Table ===",13,10,0
msgPrompt BYTE "Enter a number (2-9): ",0
msgInvalid BYTE "Invalid input. Please enter 2 to 9.",13,10,0
msgTimesTable BYTE " times table",13,10,13,10,0
msgX BYTE " x ",0
msgEqual BYTE " = ",0
msgNewLine BYTE 13,10,0
msgFinished BYTE 13,10,"Finished.",13,10,0

PRINT_TEXT MACRO pText
    invoke WriteConsoleA, hOutput, ADDR pText, SIZEOF pText - 1, ADDR bytesWritten, 0
ENDM

.code

main PROC

    ; Get console handles
    invoke GetStdHandle, STD_OUTPUT_HANDLE
    mov hOutput, eax

    invoke GetStdHandle, STD_INPUT_HANDLE
    mov hInput, eax

    PRINT_TEXT msgTitle

INPUT_AGAIN:

    ; Get user input
    PRINT_TEXT msgPrompt

    invoke ReadConsoleA, hInput, ADDR inputBuffer, SIZEOF inputBuffer, ADDR bytesRead, 0

    ; Check input range (2 to 9)
    mov al, inputBuffer

    cmp al, '2'
    jb INVALID_INPUT

    cmp al, '9'
    ja INVALID_INPUT

    sub al, '0'
    movzx eax, al
    mov tableNumber, eax

    jmp START_TABLE

INVALID_INPUT:

    PRINT_TEXT msgInvalid
    jmp INPUT_AGAIN

START_TABLE:

    ; Display selected number
    mov eax, tableNumber
    add al, '0'
    mov outputChar, al

    invoke WriteConsoleA, hOutput, ADDR outputChar, 1, ADDR bytesWritten, 0

    PRINT_TEXT msgTimesTable

    ; Start multiplication from 1
    mov currentNumber, 1

CALC_LOOP:

    ; Display first number
    mov eax, tableNumber
    add al, '0'
    mov outputChar, al

    invoke WriteConsoleA, hOutput, ADDR outputChar, 1, ADDR bytesWritten, 0

    PRINT_TEXT msgX

    ; Display second number
    mov eax, currentNumber
    add al, '0'
    mov outputChar, al

    invoke WriteConsoleA, hOutput, ADDR outputChar, 1, ADDR bytesWritten, 0

    PRINT_TEXT msgEqual

    ; Calculate multiplication
    mov eax, tableNumber
    mov ecx, currentNumber
    mul ecx

    ; Convert result to decimal
    xor edx, edx
    mov ecx, 10
    div ecx

    mov tensDigit, al
    mov onesDigit, dl

    ; Display tens digit if needed
    cmp tensDigit, 0
    je OUTPUT_ONES

    add tensDigit, '0'
    mov al, tensDigit
    mov outputChar, al

    invoke WriteConsoleA, hOutput, ADDR outputChar, 1, ADDR bytesWritten, 0

OUTPUT_ONES:

    ; Display ones digit
    add onesDigit, '0'
    mov al, onesDigit
    mov outputChar, al

    invoke WriteConsoleA, hOutput, ADDR outputChar, 1, ADDR bytesWritten, 0

    PRINT_TEXT msgNewLine

    ; Increase counter
    inc currentNumber

    ; Repeat until 9
    cmp currentNumber, 10
    jne CALC_LOOP

    PRINT_TEXT msgFinished

    invoke ExitProcess, 0

main ENDP

END main