# `zigsh` — Shell básico em Zig

Shell minimalista para Linux, desenvolvido para o trabalho de Sistemas Operacionais com Zig 0.16.0.

## Funcionalidades desenvolvidas

- REPL com prompt indicando o diretório atual e encerramento por EOF (Ctrl+D).
- Built-ins: `cd`, `pwd`, `help`, `exit`.
- Execução de comandos externos em processos filhos.
- Redirecionamentos `<`, `>` e `2>`.
- Pipelines com dois ou mais comandos.
- Operador `&` para execução em segundo plano; o shell recolhe os jobs ao sair.
- Parser separado, com testes unitários.

## Compilar, testar e executar

```sh
zig version
# deve mostrar 0.16.0
zig build
zig build test
sh tests/integration.sh
zig build run
```

## Limitações conhecidas

- O parser cobre aspas e escapes simples, mas não implementa expansão de variáveis, globbing ou substituição de comandos.
- Em pipelines, a entrada redirecionada é aceita apenas no primeiro estágio e a saída redirecionada apenas no último.
- Não há redirecionamento de built-ins.
- O shell aguarda a conclusão de jobs de background no encerramento.
- O código foi escrito para as APIs `std.Io` e `std.process.spawn` do Zig 0.16.0, mas ainda precisa ser compilado e validado com essa versão. Os testes não devem ser tratados como aprovados até essa execução.
