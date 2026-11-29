# `zigsh` — Shell básico em Zig

Implementação do trabalho prático de Shell para Linux, com Zig 0.16.x.

## Escopo

O shell deverá implementar REPL com prompt dinâmico, built-ins (`cd`, `pwd`, `help`, `exit`), execução de programas externos, redirecionamentos (`>`, `2>`, `<`), background (`&`) e pipelines (`|`). Consulte [`docs/enunciado.md`](docs/enunciado.md) para o resumo dos requisitos.

## Estrutura

- `src/main.zig`: ciclo REPL e integração dos módulos.
- `src/parser.zig`: tokenização e representação dos comandos.
- `src/executor.zig`: built-ins, processos, redirecionamentos e pipelines.
- `tests/`: testes unitários e de integração executados em Linux.
- `fixtures/`: arquivos usados nos testes.

## Estado

**Estado:** estrutura inicial criada; implementação e validação funcional ainda pendentes.

Não use o starter code da atividade sem revisar as APIs: a versão exigida é Zig 0.16.x e as APIs de I/O/processos mudaram entre versões. Registre no README as versões de Zig e Linux usadas nos testes.

## Plano recomendado

1. Implementar o parser sem iniciar processos e cobrir tokens/operadores com testes.
2. Implementar REPL, `pwd`, `help`, `exit` e `cd`.
3. Implementar execução externa em foreground.
4. Acrescentar redirecionamentos.
5. Implementar pipelines, garantindo fechamento correto dos pipes.
6. Implementar background e o recolhimento dos processos finalizados.
7. Executar todos os testes de integração em Linux.

## Segurança e escopo

O programa deve executar somente os comandos informados pelo usuário, sem `eval` ou interpretação via shell externo como substituto do parser. Não use privilégios administrativos para os testes.
