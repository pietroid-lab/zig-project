# Projetos de Sistemas Operacionais — Zig 0.16.0

Repositório único para organizar as atividades práticas da disciplina. Cada atividade tem diretório, código, testes e documentação próprios, evitando misturar dependências e ciclos de compilação.

## Projetos

| Diretório | Projeto | Ambiente | Estado |
|---|---|---|---|
| [`mbrcli/`](mbrcli/README.md) | Interpretador/analisador de MBR | Zig 0.16.0; imagens sintéticas | Código e fixtures incluídos; validar build localmente |
| [`zigsh/`](zigsh/README.md) | Shell minimalista | Linux + Zig 0.16.x | Estrutura inicial; implementação pendente |
| [`zig-kernel-ioctl/`](zig-kernel-ioctl/README.md) | Módulo Linux + cliente ioctl | Alpine Linux em VM + Zig 0.16.0 + toolchain do kernel | Estrutura inicial; integração pendente |

## Requisitos comuns

- Instalar/selecionar Zig 0.16.0 e confirmar com `zig version`.
- Cada subprojeto deve manter seu próprio `build.zig`/Makefile quando necessário, README, testes e fixtures.
- Rodar os comandos dentro do diretório da atividade correspondente.
- Não misturar artefatos gerados de uma atividade com os de outra.

## Comandos por atividade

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
# Implementar os módulos e adicionar build.zig/testes.
# Os testes de integração devem rodar em Linux.
```

### Módulo do kernel

```sh
cd zig-kernel-ioctl
# Preparar Alpine Linux em VM e validar headers do kernel-alvo.
# Só depois implementar Kbuild, compilar e testar em VM com snapshot.
```

## Organização Git sugerida

- `main`: integração dos diretórios e documentação geral.
- Branches de trabalho por funcionalidade, por exemplo `feat/mbr-validation`, `feat/zigsh-parser` e `feat/zigsh-pipeline`.
- Para a entrega do módulo, o enunciado exige o branch `zig-kernel-ioctl`; crie esse branch a partir da versão integrada e mantenha nele a pasta `zig-kernel-ioctl/`.
- Abrir Pull Requests com resumo, testes executados e revisão de outro integrante.

Exemplo para publicar o repositório existente sem apagar o histórico:

```sh
git status
git add README.md .gitignore mbrcli zigsh zig-kernel-ioctl
git commit -m "chore: organize OS assignments in monorepo"
git push
```

Se o branch de entrega do módulo ainda não existir:

```sh
git switch -c zig-kernel-ioctl
git push -u origin zig-kernel-ioctl
```

## Segurança

Nunca use dispositivos de bloco reais para testar o MBR: use somente imagens sintéticas. Para o projeto de kernel, faça `insmod`/`rmmod` exclusivamente em uma VM descartável com snapshot. Não carregue código de kernel experimental no computador de uso diário.
