# `zig-kernel-ioctl` — Módulo do kernel Linux com Zig

Atividade para Alpine Linux e Zig 0.16.0. O objetivo é criar um módulo carregável (`.ko`) que registre o dispositivo de caractere `/dev/zigcalc`, receba operações por `ioctl(2)` e execute a lógica matemática em Zig no espaço de kernel.

O enunciado integral está em [`docs/enunciado.md`](docs/enunciado.md).

## Estrutura prevista

- `kernel/zigcalc.zig`: operações matemáticas exportadas pela ABI C.
- `kernel/zigcalc_glue.c`: integração mínima com interfaces do kernel, dispositivo de caractere, `unlocked_ioctl`, `copy_from_user` e `copy_to_user`.
- `kernel/zigcalc_ioctl.h`: contrato de dados e códigos ioctl compartilhados.
- `kernel/Kbuild`: regras Kbuild para o módulo.
- `client/main.zig`: cliente de espaço de usuário.
- `tests/test.sh`: roteiro automatizado de validação em VM.
- `docs/enunciado.md`: enunciado fornecido na atividade.

## Estado

**Estado:** estrutura inicial criada; módulo, integração C/Zig e cliente ainda não foram implementados nem compilados.

## Ambiente obrigatório

- Máquina virtual dedicada com Alpine Linux.
- Zig 0.16.0.
- Compilador C, Make e ferramentas de desenvolvimento correspondentes exatamente ao kernel em execução.
- `kmod`, `strace` e Git.

Confira `uname -r` e a versão do pacote `*-dev` antes de compilar. O Kbuild precisa usar os headers e a configuração do kernel que será alvo do módulo.

## Ordem recomendada

1. Implementar e testar as operações Zig em espaço de usuário, incluindo overflow e divisão por zero.
2. Definir um contrato binário único em `zigcalc_ioctl.h` para cliente e módulo.
3. Criar a camada C do driver de caractere e validar `copy_from_user`/`copy_to_user`.
4. Integrar o objeto Zig com Kbuild e confirmar resolução de símbolos/ABI.
5. Implementar o cliente Zig que apenas envia ioctl e apresenta resultados.
6. Testar em uma VM com snapshot, incluindo carga, operações, erros, concorrência e remoção.
7. Documentar investigação do kernel, logs e rastreamento com `strace`.

## Segurança obrigatória

**Não carregar módulos de desenvolvimento no host nem em máquinas com dados importantes.** Código de kernel pode travar o sistema ou corromper dados. Todos os testes de carga (`insmod`/`rmmod`) devem ocorrer exclusivamente em uma VM descartável, com snapshot anterior. O scaffold deste diretório não produz um `.ko` funcional.
