compile and run commands

.\compiler.exe program.hyd
ml /nologo /c /coff program.asm
link /SUBSYSTEM:CONSOLE /MACHINE:X86 program.obj runtime.obj kernel32.lib /OUT:program.exe
program.exe

/lib
    *libs*
/data
    *variables*
/code
    \main
	*some code*
/end



in data section
var name size;
const name size value;
list name size lenght;
clist name vlist;
(size lenght | num num num...)
"Text"
adr name;
adrlist name;
clone name var;

value
no suffix - decimal
b suffix - binary
o suffix - octal
h suffix - hex
'a' - char
list:index
list:start-end

<time>

in code section

math
set var value;
set list vlist;
add var value;
sub var value;
mul var value;
div var value;
mod var value;

s_add var value;
s_sub var value;
s_mul var value;
s_div var value;
s_mod var value

logic
and var value;
or var value;
xor var value;
not var;
bit var point bvalue;

lists
lst_set list lenght arg1 arg2...;
str_set list text;

print
debug var/const;
debug list/clist;

cmp var var boolvar bvalue;
cmp list list boolvar;

constructions
if boolvar:
*some code*
elseif: (optional)
*some code*
else: (optional)
*some code*
end;

for name(counter) value(start) value(end) bvalue(0=(+1),1=(-1)):
*some code*
end;

while boolvar:
*some code*
end;

adresses
put var adr;
get adr var;
send adr var;
put list adrlist;
get adrlist list;
send adrlist list;

subfuctions
\subf name
name;

libs
lib name alias;
<alias> func args;

<console>
input value mode;
output value mode;
sep value;
encode value; (set encode win1250+value)

mode
b - binary
o - octal
d - decimal
s - signed decimal
h - hex
c - char

<math>
abs var;
neg var;
pow var value;
root var value;
max value value var;
min value value var;

<random>
generate value value var;

<time>
date var var var; (gives year, month, day)
time var var var; (gives hours, mins, secs)
time+ var var var var; (gives hours, mins, secs, milsecs)
wait value; (secs)
wait+ value; (milsecs)
start timer;
pause timer;
resume timer;
stop timer;
take timer var; (secs)
take+ timer var; (milsecs)