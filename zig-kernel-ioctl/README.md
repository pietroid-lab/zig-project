# zig-kernel-ioctl — operações matemáticas em Zig

## Estado desta etapa

A lógica matemática pura foi implementada em Zig e possui testes unitários próprios. Ainda não existe um módulo `.ko` funcional: o driver C, o contrato ioctl e a integração Kbuild continuam pendentes.

## Códigos de operação

| Código | Operação |
|---:|---|
| 1 | Soma |
| 2 | Subtração |
| 3 | Multiplicação |
| 4 | Divisão inteira, truncada em direção a zero |

Códigos de erro seguem o contrato Linux do enunciado: `-EINVAL` (-22), `-EDOM` (-33) e `-ERANGE` (-34).

## Testar a lógica Zig

Com Zig 0.16.0:

```sh
zig version
zig test kernel/zigcalc.zig
```

Os testes abrangem operações válidas, overflow nas quatro operações, divisão por zero e operação desconhecida. Estes testes não carregam nem acessam o kernel.

## Próximas etapas

1. Definir os comandos `_IOWR` e a estrutura compartilhada no header.
2. Implementar no C o registro de dispositivo de caractere e `unlocked_ioctl`.
3. Usar `copy_from_user` e `copy_to_user` para transferências entre espaços.
4. Integrar o objeto Zig ao Kbuild, comprovando compatibilidade do ABI e da toolchain.
5. Implementar o cliente Zig em espaço de usuário.
6. Só então testar carga/descarga e ioctl em VM Alpine descartável com snapshot.

**Segurança:** não executar `insmod`/`rmmod` no host. A compilação isolada das funções Zig não prova que o `.ko` seja carregável.