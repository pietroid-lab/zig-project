# Cliente `zigcalc` — Zig 0.16.0

O cliente de espaço de usuário apenas faz parse dos argumentos, abre `/dev/zigcalc`, envia uma estrutura por `ioctl(2)` e imprime o resultado. As operações matemáticas são executadas pelo módulo.

## Compilar

```sh
zig version
# deve mostrar 0.16.0
zig build
```

O executável é gerado em `zig-out/bin/zigcalc`.

## Exemplos

```sh
./zig-out/bin/zigcalc soma 10 20
./zig-out/bin/zigcalc sub 50 15
./zig-out/bin/zigcalc mult 7 8
./zig-out/bin/zigcalc div 100 4
./zig-out/bin/zigcalc div 10 0
```

É necessário que o módulo esteja carregado e que `/dev/zigcalc` exista. O cliente não deve executar as contas em user space.

Os testes de comunicação reais dependem do driver compilado e devem ocorrer exclusivamente em VM Alpine descartável com snapshot.