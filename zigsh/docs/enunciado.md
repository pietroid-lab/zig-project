# Trabalho Prático Avaliativo: Shell Básico em Linux (`zigsh`)

## 1. Apresentação

Desenvolver um interpretador de comandos minimalista em Linux, utilizando Zig 0.16.x. O projeto exercita gerenciamento de processos, execução em primeiro e segundo plano, pipelines, redirecionamento e manipulação de descritores de I/O.

## 2. Requisitos funcionais

### R1 — REPL e prompt dinâmico

- Exibir um prompt no formato `zigsh [/diretorio/atual]> `.
- Ler uma linha por vez.
- Encerrar de forma graciosa ao receber EOF (`Ctrl+D`).

### R2 — Parsing e tokenização

- Separar argumentos por espaços.
- Reconhecer redirecionamentos `>`, `2>` e `<`.
- Reconhecer `&` no final para execução em background.
- Reconhecer `|` para pipelines com dois ou mais comandos.

### R3 — Built-ins

Executar no próprio processo do shell, sem criar filhos:

- `cd [diretório]`, usando `std.process.changeCurDir()` conforme a API compatível com a versão exigida.
- `pwd`.
- `help`.
- `exit [código]`, encerrando o shell.

### R4 — Comandos externos

- Criar processos filhos com `std.process.Child`.
- Em foreground, aguardar a finalização antes de mostrar o próximo prompt.
- Em background, iniciar sem aguardar imediatamente.

### R5 — Redirecionamentos

- `>`: redirecionar stdout para arquivo.
- `2>`: redirecionar stderr para arquivo.
- `<`: ler stdin de arquivo.
- Configurar os canais de I/O do processo filho e transferir os dados necessários.

### R6 — Background

Para comandos terminados em `&`, iniciar o filho, informar que foi disparado e retornar imediatamente ao REPL. O tratamento de processos terminados e a prevenção de zombies devem ser documentados/implementados de acordo com a estratégia escolhida.

### R7 — Pipelines

Conectar stdout do processo anterior ao stdin do próximo por pipes. Aguardar todos os processos do pipeline antes de retornar ao prompt. Tratar fechamento dos descritores para que o pipeline receba EOF corretamente.

## 3. Testes exigidos

1. Built-ins: `pwd`, `cd`, `help`, `exit`.
2. Saída: `/bin/echo ... > saida.txt`.
3. Erro: `/bin/ls /caminho_inexistente 2> erros.log`.
4. Entrada: `/bin/grep ... < saida.txt`.
5. Background: `/bin/sleep 5 &`, verificando que o prompt retorna imediatamente.
6. Pipeline: `/bin/echo ... | /bin/grep ...`.
7. EOF (`Ctrl+D`), comando inexistente, linha vazia e argumentos ausentes.

Os testes devem ser executados em Linux. O projeto deve registrar os comandos usados e seus resultados.

## 4. Organização sugerida

```text
zigsh/
├── README.md
├── docs/
│   └── enunciado.md
├── src/
│   ├── main.zig
│   ├── parser.zig
│   └── executor.zig
├── tests/
│   └── README.md
└── fixtures/
    └── README.md
```

## 5. Observação de compatibilidade

O enunciado exige Zig 0.16.x. O trecho de starter code fornecido na atividade usa APIs de I/O que podem pertencer a versões anteriores. Antes de copiar esse trecho, verificar a documentação e os exemplos da versão efetivamente instalada (`zig version`). Manter parsing, execução, built-ins e testes separados para facilitar a validação.
