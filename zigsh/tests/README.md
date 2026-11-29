# Testes do zigsh

Os testes unitários do parser ficam em `src/parser.zig` e são executados com `zig build test`.

Para os testes de integração em Linux:

```sh
zig build
sh tests/integration.sh
```

O script cobre built-ins, mudança de diretório, redirecionamento de stdout/stderr/stdin, pipeline e retorno ao prompt enquanto um processo de background ainda está ativo. Execute os testes com Zig 0.16.0 e registre os resultados reais.
