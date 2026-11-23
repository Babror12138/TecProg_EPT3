; Trabalho Prático 3 de MAC0216 - Decodificador UTF-8 em Assembly
; Grupo 5 - Composto por:
; Davi Mendonça, Leandro Takara, Marcelo Zhang e Marcos Akira

global _start
default rel

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    msg_saida   db "Digite o nome do arquivo de saída: ", 0
    msg_erro    db "Erro ao abrir o arquivo", 10, 0

section .bss
    nome_entrada resb 256
    nome_saida   resb 256
    byte_arq     resb 1
    buffer_hex   resb 16
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1

section .text

_start:
    ; imprime mensagem solicitando nome do arquivo de entrada
    push msg_entrada
    call escreve_string
    add rsp, 8

    ; lê o nome do arquivo de entrada
    push 256
    push nome_entrada
    call le_string
    add rsp, 16

    ; imprime mensagem solicitando nome do arquivo de saída
    push msg_saida
    call escreve_string
    add rsp, 8

    ; lê o nome do arquivo de saída
    push 256
    push nome_saida
    call le_string
    add rsp, 16
    
    ; abre entrada para leitura
    push 0
    push nome_entrada
    call abre_arquivo
    add rsp, 16

    ; checa se o descritor é negativo (erro)
    cmp rax, 0
    jl erro_abertura

    mov [descr_entrada], rax
    
    ; abre saída para escrita
    push 577
    push nome_saida
    call abre_arquivo
    add rsp, 16

    ; checa se o descritor é negativo (erro)
    cmp rax, 0
    jl erro_abertura

    mov [descr_saida], rax

; loop de leitura byte a byte
.loop_leitura:
    ; leitura de bytes e construção do codepoint
    push code_point
    push qword [descr_entrada]
    call gera_codepoint
    add rsp, 16

    ; retorno 0 em rax indica fim do arquivo
    cmp rax, 0
    je .fim_arquivo

    ; converte codepoint para hexadecimal
    push buffer_hex
    push qword [code_point]
    call gera_string_hexadecimal
    add rsp, 16

    ; grava string hexadecimal no arquivo de saída
    push buffer_hex
    push qword [descr_saida]
    call grava_string_arquivo
    add rsp, 16

    jmp .loop_leitura

.fim_arquivo:
    ; fecha o arquivo de entrada
    push qword [descr_entrada]
    call fecha_arquivo
    add rsp, 8

    ; fecha o arquivo de saída
    push qword [descr_saida]
    call fecha_arquivo
    add rsp, 8

fim_programa:
    mov rax, 60
    xor rdi, rdi
    syscall


; le_string(char* buffer, int tam_max)
; Lê uma linha do stdin, byte a byte, até \n ou tam_max-1 caracteres,
; e termina a string com NUL (o \n não é guardado)
; Recebe:  [rbp+16] = buffer, [rbp+24] = tam_max
; Retorna: rax = quantidade de caracteres lidos (sem o \n)
le_string:
    ; prólogo da função
    push rbp
    mov rbp, rsp
    
    ; registradores que devem ser preservados
    push rbx
    push r12
    push r13

    ; rbx = buffer, r12 = tam_max - 1 (porque reserva um pro NUL) e r13 será nossa variável de loop (i)
    mov rbx, [rbp+16]
    mov r12, [rbp+24]
    dec r12
    mov r13, 0

.loop:
    ; se i >= tam_max - 1 -> acaba
    cmp r13, r12
    jge .fim
    
    ; faz a chamada para ler um novo caractere
    mov rax, 0
    mov rdi, 0
    lea rsi, [rbx+r13]
    mov rdx, 1
    syscall

    ; se rax <= 0 (não leu nada) -> acaba
    cmp rax, 0
    jle .fim

    ; se o caractere lido for \n
    cmp byte [rbx+r13], 10
    je .fim

    ; incrementa i e continua o loop
    inc r13
    jmp .loop

.fim:
    ; buffer[i] = NUL e rax = i
    mov byte [rbx+r13], 0
    mov rax, r13

    ; restaura registradores
    pop r13
    pop r12
    pop rbx

    ; restaura rbp e retorna
    pop rbp
    ret


; escreve_string(char* buffer)
; Escreve no stdout a string terminada em NUL (o NUL não é escrito)
; Recebe:  [rbp+16] = buffer
; Retorna: nada
escreve_string:
    ; prólogo da função
    push rbp
    mov rbp, rsp

    ; rsi = buffer e rdx será nossa variável de iteração (i)
    mov rsi, [rbp+16]
    xor rdx, rdx

.conta:
    ; se buffer[i] for NUL -> escreve
    cmp byte [rsi+rdx], 0
    je .escreve

    ; incrementa i e continua o loop
    inc rdx
    jmp .conta

.escreve:
    ; escreve a string em stdout
    mov rax, 1
    mov rdi, 1
    syscall

    ; restaura rbp e acaba
    pop rbp
    ret
    

; abre_arquivo(char* nome_arquivo, int modo_abertura)
; Abre um arquivo com sys_open, usando 438 (0o666) como permissões
; modo_abertura = 0 -> leitura; 577 -> escrita, criação e truncamento
; Recebe:  [rbp+16] = nome_arquivo, [rbp+24] = modo_abertura
; Retorna: rax = descritor do arquivo (negativo em caso de erro)
abre_arquivo:
    ; prólogo da função
    push rbp
    mov rbp, rsp
    
    ; abrir arquivo
    mov rax, 2
    mov rdi, [rbp + 16]
    mov rsi, [rbp + 24]
    mov rdx, 438
    syscall
    
    ; restaura rbp e acaba
    pop rbp
    ret


; grava_string_arquivo(int descritor_arquivo, char* buffer)
; Grava no arquivo a string terminada em NUL com sys_write
; (o LF é gravado, o NUL não)
; Recebe:  [rbp+16] = descritor_arquivo, [rbp+24] = buffer
; Retorna: nada
grava_string_arquivo:
    ; prólogo da função
    push rbp
    mov rbp, rsp

    ; rsi = buffer
    ; rdi = descriptor
    ; rdx = variável de iteração (i)

    mov rsi, [rbp+24]
    mov rdi, [rbp+16]
    xor rdx, rdx

.conta:
    ; se buffer[i] for NUL -> escreve
    cmp byte [rsi+rdx], 0
    je .escreve

    ; incrementa i e continua o loop
    inc rdx
    jmp .conta

.escreve:
    ; escreve a string no arquivo
    mov rax, 1
    syscall

    ; restaura rbp e acaba
    pop rbp
    ret


; gera_string_hexadecimal(int valor, char* buffer)
; Converte valor para hexadecimal maiúsculo com prefixo 0x, sem zeros
; à esquerda, seguido de LF e NUL. Ex.: 0x1F60E -> "0x1F60E\n\0"
; Usa a pilha para inverter a ordem dos dígitos
; Recebe:  [rbp+16] = valor, [rbp+24] = buffer
; Retorna: nada
gera_string_hexadecimal:
    ; prólogo da função
    push rbp
    mov rbp, rsp

    ; rax = valor
    ; rdi = buffer
    ; rdx = variável de posição no buffer (i=2)
    ; rsi = variável de contagem de digitos (j)
    mov rax, [rbp+16]
    mov rdi, [rbp+24]
    mov rdx, 2
    mov rsi, 0

    ; adição do prefixo "0x"
    mov byte [rdi], '0'
    mov byte [rdi+1], 'x'

.shift_loop:
    ; digito = valor & 0b1111
    mov rcx, rax
    and rcx, 0b1111

    ; valor >> 4
    shr rax, 4

    ; conveter digito para letra ou numero
    ; se digito < 10 é número, senão é letra
    cmp rcx, 9
    jg .letra

    ; converte valor em [0, 9] para numero ASCII
    add rcx, 48
    jmp .salva

.letra:
    ; converte valor em [10, 15] para letra ASCII
    add rcx, 55

.salva:
    ; salva digito na stack
    push rcx

    ; j++
    inc rsi

    ; vai para inverte_char_loop se o valor for 0 e continua caso contrário
    cmp rax, 0
    jne .shift_loop

.inverte_char_loop:
    ; j == 0 -> .fim
    cmp rsi, 0
    je .fim

    ; pop digito e salva no buffer
    pop rcx
    mov byte [rdi+rdx], cl

    ; j--, i++ e repete loop
    inc rdx
    dec rsi
    jmp .inverte_char_loop

.fim:
    ; adição do sufixo "\n\0"
    mov byte [rdi+rdx], 10
    inc rdx
    mov byte [rdi+rdx], 0

    ; restaura rbp e acaba
    pop rbp
    ret


; fecha_arquivo(int descritor_arquivo)
; Fecha um arquivo previamente aberto com sys_close
; Recebe:  [rbp+16] = descritor_arquivo
; Retorna: nada
fecha_arquivo:
    ; prólogo da função
    push rbp 
    mov rbp, rsp

    ; fecha arquivo
    ; rdi = descritor do arquivo
    mov rax, 3
    mov rdi, [rbp+16]
    syscall

    ; restaura rbp e acaba
    pop rbp 
    ret


; le_byte_arquivo(int descritor_arquivo, char* byte_arq)
; Lê um byte do arquivo com sys_read e o guarda em byte_arq
; Recebe:  [rbp+16] = descritor_arquivo, [rbp+24] = byte_arq
; Retorna: rax = bytes lidos (1 = leu, 0 = fim do arquivo, <0 = erro)
le_byte_arquivo:
    ; prólogo da função
    push rbp
    mov rbp, rsp

    ; lê um byte do arquivo
    ; rdi = descritor do arquivo
    ; rsi = byte_arq (destino)
    ; rdx = 1 (lê um byte)
    mov rax, 0
    mov rdi, [rbp+16]
    mov rsi, [rbp+24]
    mov rdx, 1
    syscall

    pop rbp
    ret


; gera_codepoint(int descritor_arquivo, int* code_point)   [auxiliar]
; Lê um caractere UTF-8 (1 a 4 bytes) do arquivo e reconstrói seu code
; point: o 1º byte indica o tamanho, cada continuação soma 6 bits
; Recebe:  [rbp+16] = descritor_arquivo, [rbp+24] = code_point
; Retorna: rax = 1 se leu um caractere, 0 se fim do arquivo ou erro
gera_codepoint:
    ; prólogo da função
    push rbp
    mov rbp, rsp
    
    ; registradores para preservar
    ; rbx = codepoint temporário (ebx)
    ; r12 = quantidade de bytes para ler
    push rbx
    push r12

    ; lê um byte do arquivo para byte_arq
    push byte_arq
    push qword [rbp+16]
    call le_byte_arquivo
    add rsp, 16

    ; zera rbx
    xor rbx, rbx

    ; verificar se le_byte_arquivo retornou 0
    cmp rax, 0
    jle .fim_arquivo

    ; identificando a quantidade de bytes com auxílio de al
    mov al, 10000000B
    and al, [byte_arq]
    cmp al, 0
    je .um_byte

    mov al, 00100000B
    and al, [byte_arq]
    cmp al, 0
    je .dois_bytes

    mov al, 00010000B
    and al, [byte_arq]
    cmp al, 0
    je .tres_bytes

    mov al, 00001000B
    and al, [byte_arq]
    cmp al, 0
    je .quatro_bytes

.um_byte:
    mov al, 01111111B
    and al, [byte_arq]
    xor bl, al 
    jmp .fim_codepoint


.dois_bytes:
    mov al, 00011111B
    and al, [byte_arq]
    xor bl, al
    mov r12, 1
    jmp .loop_le_bytes

.tres_bytes:
    mov al, 00001111B
    and al, [byte_arq]
    xor bl, al
    mov r12, 2
    jmp .loop_le_bytes

.quatro_bytes:
    mov al, 00000111B
    and al, [byte_arq]
    xor bl, al
    mov r12, 3
    jmp .loop_le_bytes

.loop_le_bytes:
    cmp r12, 0
    jle .fim_codepoint

    ; lê próximo byte do arquivo para byte_arq
    push byte_arq
    push qword [rbp+16]
    call le_byte_arquivo
    add rsp, 16

    ; obtém codepoint do byte lido em al
    mov al, 00111111B
    and al, [byte_arq]

    ; desloca ebx e adiciona o codepoint no final
    shl ebx, 6
    xor bl, al

    ; decrementa a quantidade de bytes
    dec r12
    jmp .loop_le_bytes

.fim_codepoint:
    ; move o codepoint para o endereço correto
    ; returna 1
    mov rdi, [rbp+24]
    mov [rdi], rbx
    mov rax, 1
    jmp .fim

.fim_arquivo:
    ; retorna 0
    xor rax, rax
    jmp .fim

.fim:
    ; restaura registratores e retorna
    pop r12
    pop rbx
    pop rbp
    ret

; erro_abertura (só um rótulo, não é uma função: chega por meio de jl em _start)
; Mostra mensagem de erro e encera o programa com código de saída 1
erro_abertura:
    push msg_erro
    call escreve_string
    add rsp, 8
    mov rax, 60
    mov rdi, 1
    syscall
