all:
	gcc -c -g -ggdb -o lb1_8c.o lb1_8.c
	nasm -g -f elf64 lb1_8.asm -o lb1_8.o -F dwarf
	gcc -o lb1_8 lb1_8.o lb1_8c.o -m64 -no-pie -z noexecstack
	gcc -c -g -ggdb -o lb1_16c.o lb1_16.c
	nasm -g -f elf64 lb1_16.asm -o lb1_16.o -F dwarf
	gcc -o lb1_16 lb1_16.o lb1_16c.o -m64 -no-pie -z noexecstack
clean:
	rm *.o *.lst