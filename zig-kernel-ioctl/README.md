# zig-kernel-ioctl

Projeto de módulo de caractere Linux que expõe a calculadora Zig em `/dev/zigcalc` por meio de `ioctl(2)`.

## Estado

- [x] Lógica matemática em Zig com tratamento de overflow e erros.
- [x] ABI C exportada pela função `zigcalc_execute`.
- [x] Contrato ioctl compartilhado em `kernel/zigcalc_ioctl.h`.
- [x] Glue C com registro do dispositivo, `unlocked_ioctl`, `copy_from_user` e `copy_to_user`.
- [x] Kbuild/Makefile para tentar gerar um objeto Zig e compor `zigcalc.ko`.
- [ ] Validar o objeto Zig e a linkedição contra os headers do kernel específico da VM Alpine.
- [ ] Implementar o cliente Zig.
- [ ] Executar carga, operações, erros e remoção em VM descartável com snapshot.

O código acima ainda é um scaffold de integração: não considerar o módulo carregável até compilar com o kernel-alvo e executar os testes na VM.

## Ambiente

A atividade exige Alpine Linux em VM, Zig 0.16.0, compilador C, Make e os headers correspondentes ao kernel em execução. Verifique:

```sh
uname -r
uname -m
zig version
test -e /lib/modules/$(uname -r)/build
```

## Testar somente as operações Zig

```sh
zig test kernel/zigcalc.zig
```

## Tentar compilar o módulo na VM

```sh
make ZIG=zig
```

O Makefile usa `/lib/modules/$(uname -r)/build` por padrão. Para cross-build, informe `KDIR`, `ZIG_TARGET` e `ZIG_KERNEL_FLAGS` conforme a configuração do kernel.

No x86_64, o objeto é solicitado com `-mcmodel=kernel`, `-mno-red-zone` e sem PIC/stack protector/unwind tables. Isso é necessário para aproximar a geração de código das convenções comuns de módulos x86_64, mas não substitui a validação contra o kernel real.

## Testes do driver

Somente depois de obter um `.ko` válido, em VM descartável com snapshot:

```sh
sudo insmod kernel/zigcalc.ko
ls -l /dev/zigcalc
dmesg | tail -n 30
# executar cliente/testes
sudo rmmod zigcalc
```

Nunca carregue módulos experimentais no host ou em uma máquina com dados importantes.
