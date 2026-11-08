ASM = tarefa3-Grupo5

all: $(ASM)

$(ASM): $(ASM).o
	ld -o $@ $<

$(ASM).o: $(ASM).asm
	nasm -f elf64 -g -F dwarf -o $@ $<

test: $(ASM)
	@for t in teste1_ascii teste2_multibyte teste3_misto; do \
		printf "entradas/$$t.txt\n/tmp/$$t.out\n" | ./$(ASM) > /dev/null; \
		diff saidas_esperadas/$${t}_saida.txt /tmp/$$t.out && echo "$$t OK"; \
	done

clean:
	rm -f $(ASM) $(ASM).o

.PHONY: all test clean