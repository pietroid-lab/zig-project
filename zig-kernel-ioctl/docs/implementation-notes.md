# Estado e diário técnico

## Etapa 1 — Lógica matemática em Zig

- Implementadas soma, subtração, multiplicação e divisão de `i32`.
- Intermediários calculados em `i64`, que comporta o resultado exato de operações de dois operandos `i32`.
- Divisão inteira com truncamento em direção a zero.
- Tratamento de divisão por zero, overflow inclusive `INT32_MIN / -1`, e operação desconhecida.
- Função exportada com ABI C para ser chamada pela cola do driver.

## Validação

Executar em Zig 0.16.0:

```sh
zig test kernel/zigcalc.zig
```

Registrar aqui o resultado observado. Nenhum teste de módulo Linux foi executado nesta etapa.