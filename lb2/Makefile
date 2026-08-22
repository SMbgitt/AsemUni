all:
	gcc -c -g -ggdb -o lb2c.o lb2.c
	nasm -g -f elf64 lb2.asm -o lb2a.o -F dwarf
	gcc -o lb2 lb2a.o lb2c.o -m64 -no-pie -z noexecstack
clean:
	rm *.o *.lst