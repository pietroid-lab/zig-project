# zig-kernel-ioctl

Projeto de módulo de caractere Linux que expõe a calculadora Zig em `/dev/zigcalc` por meio de `ioctl(2)`.

## Estado

- [x] Lógica matemática em Zig com tratamento de overflow e erros.
- [x] ABI C exportada pela função `zigcalc_execute`.
- [x] Contrato ioctl compartilhado em `kernel/zigcalc_ioctl.h`.
- [x] Glue C com registro do dispositivo, `unlocked_ioctl`, `copy_from_user` e `copy_to_user`.
- [x] Kbuild/Makefile para gerar objeto Zig e compor o módulo externo.
- [x] Cliente de espaço de usuário em Zig: parse de argumentos, `open`, `ioctl`, resultado e `close`.
- [x] CI compila o objeto matemático e o cliente com Zig 0.16.0.
- [ ] Validar a compilação do módulo contra os headers exatos do kernel Alpine da VM.
- [ ] Carregar o módulo e executar os testes de integração na VM.

**Atenção:** CI confirma a lógica Zig, o objeto Zig x86_64 e o build do cliente; não confirma que o módulo final `.ko` seja compatível/carregável no kernel em execução.

## Ambiente

A atividade exige Alpine Linux em VM, Zig 0.16.0, compilador C, Make e headers correspondentes ao kernel que será usado. Verifique:

```sh
uname -r
uname -m
zig version
test -e /lib/modules/$(uname -r)/build
```

## Compilar componentes em user space

```sh
zig test kernel/zigcalc.zig
cd client
zig build
```

## Compilar o módulo na VM

Volte para a raiz de `zig-kernel-ioctl`:

```sh
make ZIG=zig
```

O Makefile usa `/lib/modules/$(uname -r)/build` por padrão. Para cross-build, informe `KDIR`, `ZIG_TARGET` e `ZIG_KERNEL_FLAGS` conforme a arquitetura e configuração do kernel.

No x86_64, o objeto Zig é construído com `-mcmodel=kernel`, `-mno-red-zone` e sem PIC/stack protector/unwind tables. Isso aproxima a geração de código das convenções usadas em módulos x86_64, mas não substitui a validação e linkedição contra o kernel real.

## Carregar e testar

**Somente em VM Alpine descartável, depois de criar um snapshot.** Não carregue módulos experimentais no host.

```sh
sudo insmod kernel/zigcalc.ko
ls -l /dev/zigcalc
dmesg | tail -n 30

cd client
zig build
cd ..
ZIGCALC_TEST_VM=1 sudo -E sh tests/test.sh

sudo rmmod zigcalc
```

O script exige `/etc/alpine-release`, a variável explícita `ZIGCALC_TEST_VM=1` e o dispositivo de caractere presente. Cobre as quatro operações, divisão por zero, overflow e chamadas concorrentes.

Caso a criação de `/dev/zigcalc` falhe, confira o log do kernel e os números major/minor antes de prosseguir.