# `zigsh` — Shell básico em Zig

Implementação do trabalho prático de Shell para Linux, com Zig 0.16.x.

## Estado atual

**Etapa 1 implementada:** tokenizer e parser de comandos, incluindo aspas, escapes, redirecionamentos, pipelines e background. O REPL e o executor ainda serão implementados nas próximas etapas.

## Compilar e testar o parser

```sh
zig version
# deve mostrar 0.16.x

zig build test
```

## Estrutura

- `src/parser.zig`: tokenização e representação da pipeline.
- `src/main.zig`: ciclo REPL (próxima etapa).
- `src/executor.zig`: built-ins, processos e I/O (próxima etapa).
- `tests/`: roteiro de validação.
- `fixtures/`: arquivos para testes de redirecionamento.

## Sintaxe coberta pelo parser

- Palavras separadas por espaços.
- Aspas simples e duplas para argumentos com espaços.
- Barra invertida para escapar o próximo caractere.
- `>`, `2>` e `<`.
- Pipeline com `|`.
- Background com `&` somente no fim da linha.
- Erros para aspas não fechadas, escapes incompletos, destinos ausentes, redirecionamentos duplicados e estágios vazios.

A implementação do parser não invoca comandos nem executa shell externo.

## Compatibilidade

O projeto exige Zig 0.16.x. O código usa `std.ArrayList` no modelo unmanaged e allocator explícito. Como o compilador não foi executado durante esta etapa, rode `zig build test` no ambiente Linux com a versão exigida antes de considerar os testes aprovados.