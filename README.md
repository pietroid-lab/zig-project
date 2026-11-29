# Projetos de Sistemas Operacionais — Zig 0.16.0

Monorepo para as atividades práticas da disciplina. Cada projeto mantém suas fontes, testes e documentação separados.

| Diretório | Atividade | Estado verificado |
|---|---|---|
| [`mbrcli/`](mbrcli/README.md) | Interpretador de MBR | Build e testes automatizados aprovados em CI com Zig 0.16.0 |
| [`zigsh/`](zigsh/README.md) | Shell minimalista Linux | Build, testes unitários e testes de integração aprovados em CI com Zig 0.16.0 |
| [`zig-kernel-ioctl/`](zig-kernel-ioctl/README.md) | Módulo de kernel e cliente ioctl | Aritmética Zig e testes unitários aprovados; driver C/Kbuild/cliente ainda pendentes |

## Requisitos

- Zig 0.16.0 para as atividades Zig.
- Linux para executar e testar o `zigsh`.
- Alpine Linux em uma VM dedicada, com os headers correspondentes ao kernel em execução, para o projeto de módulo.

## Testes

### MBR

```sh
cd mbrcli
zig build
zig build test
zig build run -- fixtures/valid-mbr.img
```

### Shell

```sh
cd zigsh
zig build
zig build test
sh tests/integration.sh
zig build run
```

### Kernel ioctl — lógica Zig isolada

```sh
cd zig-kernel-ioctl
zig test kernel/zigcalc.zig
```

Ainda não existe `.ko` funcional. A integração com Kbuild e os testes de `insmod`/`rmmod` dependem da identificação do kernel exato e devem ocorrer exclusivamente em VM descartável com snapshot.

## Colaboração

Abra Issues por requisito, desenvolva em branches e use Pull Requests. Registre apenas testes realmente executados e peça revisão de outro integrante quando possível.

## Segurança

- Testar o MBR somente com imagens sintéticas, nunca com dispositivos reais como `/dev/sda` ou `/dev/nvme0n1`.
- Testar o shell sem privilégios administrativos.
- Carregar/descarregar módulos somente em VM descartável com snapshot, nunca no host.