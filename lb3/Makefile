all: program8 program16
module8.o: module8.asm
	nasm -f elf32 -g -F dwarf module8.asm

lb1_8.o: lb1_8.asm
	nasm -f elf32 -g -F dwarf lb1_8.asm

program8: module8.o lb1_8.o
	ld -m elf_i386 -o program8 module8.o lb1_8.o

module16.o: module16.asm
	nasm -f elf64 -g -F dwarf module16.asm

lb1_16.o: lb1_16.asm
	nasm -f elf64 -g -F dwarf lb1_16.asm

program16: module16.o lb1_16.o
	ld -o program16 module16.o lb1_16.o

clean:
	rm -f *.o program8 program16