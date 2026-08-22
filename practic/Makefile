all:
	nasm -f elf64 -F dwarf -g mytest.asm
	gcc -m64 -o mytest mytest.o -no-pie -z noexecstack
clean:
	rm *.o
