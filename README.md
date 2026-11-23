# Decodificador UTF-8 em Assembly

Trabalho Prático 3 de MAC0216 — **Grupo 5**

Programa em NASM x86-64 para Linux que lê um arquivo de texto codificado em UTF-8
e gera outro arquivo com o code point Unicode de cada caractere, em hexadecimal,
um por linha.

## Integrantes

- Davi Mendonça
- Leandro Takara
- Marcelo Zhang
- Marcos Akira

## Exemplo

Para um arquivo contendo `ABç` seguido de quebra de linha, a saída é:

```console
0x41
0x42
0xE7
0xA
```

## Requisitos

- Linux x86-64
- `nasm`, `ld` e `make`

## Como compilar

```bash
make
```

Isso monta `tarefa3-Grupo5.asm` e gera o executável `tarefa3-Grupo5`.
Para apagar os arquivos gerados: `make clean`.

## Como executar

```bash
./tarefa3-Grupo5
```

O programa pede o nome do arquivo de entrada e o do arquivo de saída:

```console
Digite o nome do arquivo de entrada: entradas/teste2_multibyte.txt
Digite o nome do arquivo de saída: minha_saida.txt
```

Se algum dos arquivos não puder ser aberto, o programa mostra
`Erro ao abrir o arquivo` e termina com código de saída 1.

## Como testar

```bash
make test
```

Roda o programa com os três arquivos de `entradas/` e compara cada resultado com
o arquivo correspondente em `saidas_esperadas/`. Cada teste correto imprime `OK`;
se houver diferença, o `diff` é mostrado.

Para comparar manualmente:

```bash
diff saidas_esperadas/teste2_multibyte_saida.txt minha_saida.txt
```

Se o `diff` não imprimir nada, os arquivos são iguais.

## Estrutura

```bash
.
├── tarefa3-Grupo5.asm   # código-fonte
├── Makefile
├── entradas/            # arquivos de teste
└── saidas_esperadas/    # saídas de referência
```

## Funções

Todas as funções obrigatórias recebem os parâmetros pela pilha (8 bytes cada) e
devolvem o resultado em `rax`, conforme o enunciado.

| Função | Descrição |
| --- | --- |
| `le_string(buffer, tam_max)` | Lê uma linha do teclado |
| `escreve_string(buffer)` | Escreve uma string na tela |
| `abre_arquivo(nome, modo)` | Abre um arquivo (0 = leitura, 577 = escrita) |
| `fecha_arquivo(descritor)` | Fecha um arquivo |
| `le_byte_arquivo(descritor, byte)` | Lê um byte do arquivo |
| `grava_string_arquivo(descritor, buffer)` | Grava uma string no arquivo |
| `gera_string_hexadecimal(valor, buffer)` | Converte um valor para `0x...` + LF |
| `gera_codepoint(descritor, code_point)` | *Auxiliar:* lê de 1 a 4 bytes e reconstrói o code point |
