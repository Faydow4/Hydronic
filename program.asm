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

