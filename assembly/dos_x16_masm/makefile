main.exe : main.obj
	link main.obj;

main.obj : main.asm
	masm main.asm;

clean:
	del main.obj
	del main.exe