# Projetos de Sistemas Operacionais — Zig 0.16.0

Monorepo para as atividades práticas da disciplina. Cada atividade mantém fontes, testes e documentação próprios.

| Diretório | Atividade | Estado verificado |
|---|---|---|
| [`mbrcli/`](mbrcli/README.md) | Interpretador MBR | Build e testes automatizados aprovados em CI com Zig 0.16.0 |
| [`zigsh/`](zigsh/README.md) | Shell minimalista Linux | Build, testes unitários e integração aprovados em CI com Zig 0.16.0 |
| [`zig-kernel-ioctl/`](zig-kernel-ioctl/README.md) | Módulo Linux + cliente ioctl | Aritmética Zig, objeto x86_64 e cliente aprovados em CI; linkedição/teste do módulo real pendentes de VM Alpine |

## Requisitos comuns

- Zig 0.16.0 para todas as atividades.
- Linux para compilar/executar o `zigsh` e para a integração com ioctl.
- Alpine Linux em VM dedicada, com headers correspondentes ao kernel em execução, para o projeto de módulo.

## Comandos de validação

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

### Kernel ioctl

```sh
cd zig-kernel-ioctl
zig test kernel/zigcalc.zig
cd client && zig build
```

A compilação do módulo externo e os testes do dispositivo dependem do kernel e dos headers exatos da VM Alpine. Não declarar o `.ko` como pronto até concluir essa etapa.

## Colaboração

Abra Issues por requisito, desenvolva em branches e use Pull Requests. Registre somente testes executados e peça revisão de outro integrante.

## Segurança

- MBR: usar somente imagens sintéticas, nunca dispositivos reais como `/dev/sda` ou `/dev/nvme0n1`.
- Shell: executar os testes sem privilégios administrativos.
- Kernel: carregar/descarregar módulos somente em VM descartável com snapshot, nunca no host.