main.exe: main.obj
	gcc main.obj -o main.exe -nostdlib -e _start -lkernel32

main.obj: main.asm
	nasm -f win64 main.asm -o main.obj