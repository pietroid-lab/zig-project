# Módulo do Kernel

17 de nov. de 2026Leitura de 16 min

> **Informações da atividade**
>
> **Disciplina:** Sistemas Operacionais\
> **Sistema operacional:** Alpine Linux\
> **Linguagem:** Zig 0.16.0\
> **Tema:** Módulos do Kernel Linux e chamadas de sistema\
> **Projeto:** `zig-kernel-ioctl`\
> **Branch de entrega:** `zig-kernel-ioctl`\
> **Modalidade:** Desenvolvimento prático e investigação técnica

## 1. Apresentação

O kernel é o componente central de um sistema operacional, responsável por gerenciar os recursos computacionais e disponibilizar serviços aos processos executados em espaço de usuário.

No Linux, parte das funcionalidades do kernel pode ser estendida por meio de **módulos carregáveis**, conhecidos como *Loadable Kernel Modules* (LKM).

Esses módulos permitem adicionar funcionalidades ao sistema operacional sem a necessidade de modificar ou recompilar integralmente o kernel.

Nesta atividade, vocês deverão desenvolver um **módulo para o kernel Linux utilizando Zig 0.16.0**.

O módulo deverá implementar operações matemáticas executadas em espaço de kernel e disponibilizá-las para um programa executado em espaço de usuário.

A comunicação será realizada utilizando uma chamada de sistema já existente no Linux: `ioctl(2)`.

> **Desafio central**
>
> Desenvolver uma funcionalidade executada dentro do kernel Linux, implementada em Zig 0.16.0, que possa ser utilizada por um programa em espaço de usuário **sem criar uma nova chamada de sistema**.

A atividade envolve programação de baixo nível, integração entre linguagens, interfaces do kernel, gerenciamento de dispositivos e investigação dos mecanismos internos do Linux.

---

## 2. Objetivos

Ao concluir a atividade, vocês deverão ser capazes de:

- Compreender o funcionamento de módulos carregáveis do kernel Linux.
- Diferenciar espaço de usuário (*user space*) e espaço de kernel (*kernel space*).
- Compreender como os processos utilizam chamadas de sistema.
- Investigar o funcionamento da chamada `ioctl(2)`.
- Implementar funcionalidades de baixo nível utilizando Zig 0.16.0.
- Integrar código Zig a um módulo do kernel Linux.
- Implementar e utilizar um dispositivo de caractere.
- Compreender os mecanismos de transferência de dados entre espaços de endereçamento.
- Utilizar ferramentas de diagnóstico e investigação do Linux.
- Avaliar os riscos associados à execução de código em espaço de kernel.

---

## 3. Descrição do projeto

O projeto será denominado:

`zig-kernel-ioctl`

Vocês deverão desenvolver um módulo carregável do kernel Linux que disponibilize um dispositivo virtual denominado:

```
/dev/zigcalc

```

Esse dispositivo implementará uma calculadora cujas operações serão executadas **dentro do kernel Linux**.

Um programa cliente, também desenvolvido em Zig 0.16.0, deverá enviar requisições ao módulo e apresentar os resultados obtidos.

### 3.1. Arquitetura da solução

A comunicação deverá seguir a seguinte arquitetura:

```
             ESPAÇO DE USUÁRIO
    ┌──────────────────────────────┐
    │                              │
    │      Programa cliente        │
    │         Zig 0.16.0           │
    │                              │
    │   open("/dev/zigcalc")       │
    │              │               │
    │         ioctl(fd, ...)       │
    │              │               │
    └──────────────┼───────────────┘
                   │
              SYSTEM CALL
                   │
    ═══════════════╪═══════════════
         FRONTEIRA ENTRE
       USER SPACE E KERNEL
    ═══════════════╪═══════════════
                   │
             KERNEL LINUX
                   │
    ┌──────────────▼───────────────┐
    │                              │
    │      Driver de caractere     │
    │                              │
    │       unlocked_ioctl()       │
    │              │               │
    │              ▼               │
    │      Funções em Zig          │
    │                              │
    │       - Soma                 │
    │       - Subtração            │
    │       - Multiplicação        │
    │       - Divisão              │
    │                              │
    └──────────────┬───────────────┘
                   │
                   ▼
               RESULTADO
                   │
                   ▼
             ESPAÇO DE USUÁRIO

```

> **Atenção**
>
> A chamada de sistema `ioctl(2)` já existe no Linux.
>
> Vocês não deverão implementar uma nova syscall, modificar a tabela de chamadas de sistema ou alterar o código-fonte original do kernel.
>
> A implementação deverá utilizar os mecanismos de extensão já disponibilizados pelo Linux.

---

## 4. Requisitos funcionais

### 4.1. Módulo do kernel

O módulo deverá:

1. Ser construído para o kernel Linux utilizado no Alpine Linux.
2. Incorporar código desenvolvido em Zig 0.16.0.
3. Produzir um arquivo carregável com extensão `.ko`.
4. Registrar um dispositivo de caractere.
5. Disponibilizar a interface `/dev/zigcalc`.
6. Implementar um manipulador para requisições `ioctl`.
7. Executar as operações matemáticas em espaço de kernel.
8. Validar os dados recebidos dos processos.
9. Registrar informações relevantes no log do kernel.
10. Liberar corretamente os recursos durante o descarregamento.

### 4.2. Operações matemáticas

O módulo deverá disponibilizar as seguintes operações:

| Operação      | Entrada       | Resultado               |
| :------------ | :------------ | :---------------------- |
| Soma          | Dois inteiros | Soma dos operandos      |
| Subtração     | Dois inteiros | Diferença dos operandos |
| Multiplicação | Dois inteiros | Produto dos operandos   |
| Divisão       | Dois inteiros | Quociente inteiro       |

Os operandos e os resultados deverão utilizar inteiros com sinal de 32 bits.

As operações deverão ser implementadas em Zig.

> **Tratamento de erros**
>
> O módulo deverá tratar explicitamente:
>
> - Divisão por zero.
> - Transbordamento aritmético.
> - Comandos desconhecidos.
> - Dados inválidos provenientes do espaço de usuário.
>
> O kernel não poderá sofrer falhas em decorrência dessas situações.

### 4.3. Programa cliente

O programa cliente deverá ser implementado em Zig 0.16.0.

Ele deverá:

1. Abrir o dispositivo `/dev/zigcalc`.
2. Preparar os operandos e a operação solicitada.
3. Enviar a requisição utilizando `ioctl(2)`.
4. Receber o resultado produzido pelo módulo.
5. Apresentar o resultado ao usuário.
6. Fechar o descritor do dispositivo.

Exemplo de utilização:

```
$ ./zigcalc soma 10 20
Resultado: 30

$ ./zigcalc sub 50 15
Resultado: 35

$ ./zigcalc mult 7 8
Resultado: 56

$ ./zigcalc div 100 4
Resultado: 25

$ ./zigcalc div 10 0
Erro: divisão por zero

```

> **Restrição obrigatória**
>
> O programa cliente não poderá realizar diretamente as operações matemáticas.
>
> Todos os cálculos deverão ser executados pelas funções Zig integradas ao módulo do kernel.
>
> O programa cliente será responsável exclusivamente pela interação com o usuário e pela comunicação com o dispositivo.

---

## 5. Requisitos técnicos

### 5.1. Implementação em Zig 0.16.0

A lógica funcional do módulo deverá ser implementada em Zig 0.16.0.

O código Zig deverá implementar obrigatoriamente:

- As operações matemáticas.
- A identificação das operações solicitadas.
- A validação dos operandos.
- O tratamento de transbordamento aritmético.
- A produção dos resultados.
- O tratamento dos erros relacionados aos cálculos.

> **Integração com C**
>
> Será permitida a utilização de uma camada mínima de integração em C para acessar as interfaces do kernel Linux.
>
> Essa camada poderá realizar o registro do dispositivo, implementar os pontos de entrada exigidos pelo kernel e efetuar a transferência de dados entre os espaços de endereçamento.
>
> Entretanto, as operações matemáticas deverão permanecer implementadas em Zig.

Os alunos deverão investigar como exportar funções Zig compatíveis com a ABI C.

Por exemplo:

```
pub export fn zig_soma(a: i32, b: i32) i32 {
    return a + b;
}

```

> **Sobre o exemplo**
>
> O código anterior demonstra apenas a exportação de uma função Zig.
>
> Ele não representa a implementação definitiva da operação, pois ainda não trata o transbordamento aritmético.
>
> Os alunos deverão pesquisar os mecanismos oferecidos por Zig 0.16.0 para realizar operações aritméticas com verificação de transbordamento.

### 5.2. Integração com o kernel

A construção do módulo deverá utilizar a infraestrutura de compilação do kernel Linux, conhecida como **Kbuild**.

Vocês deverão investigar:

- A finalidade dos arquivos objeto `.o`.
- A estrutura dos módulos `.ko`.
- A utilização de `Makefile` e `Kbuild`.
- A diretiva `obj-m`.
- A integração de arquivos objeto produzidos por diferentes compiladores.
- A resolução de símbolos durante a construção do módulo.
- A importância da compatibilidade entre o módulo e o kernel em execução.

O código Zig deverá ser efetivamente incorporado ao arquivo `.ko`.

Não será suficiente produzir uma biblioteca Zig independente.

> **Compatibilidade**
>
> Zig não possui uma integração nativa e oficialmente suportada pelo Kbuild equivalente à integração tradicional da linguagem C.
>
> Portanto, a compatibilidade dos arquivos objeto, as opções de compilação e a ausência de dependências incompatíveis com o ambiente do kernel deverão ser investigadas.
>
> A simples geração de um arquivo `.o` pelo compilador Zig não garante sua utilização correta dentro de um módulo Linux.

### 5.3. Interface ioctl

O módulo deverá disponibilizar uma interface baseada em `ioctl(2)`.

Vocês deverão investigar a estrutura:

```
struct file_operations

```

Em especial, o campo:

```
.unlocked_ioctl

```

O manipulador deverá identificar os comandos recebidos e encaminhá-los às funções Zig apropriadas.

Os comandos deverão ser definidos utilizando as convenções do kernel Linux, incluindo o emprego de `_IOWR`, quando adequado.

A interface deverá utilizar uma estrutura compartilhada com os seguintes dados:

| Campo       | Tipo      | Descrição             |
| :---------- | :-------- | :-------------------- |
| `a`         | `int32_t` | Primeiro operando     |
| `b`         | `int32_t` | Segundo operando      |
| `resultado` | `int32_t` | Resultado da operação |

A representação binária dos dados deverá ser compatível entre o código C e o código Zig.

Os comandos e as estruturas deverão ser definidos de maneira consistente entre o módulo e o programa cliente.

### 5.4. Transferência de dados

Vocês deverão investigar e utilizar mecanismos apropriados para a transferência de dados entre espaço de usuário e espaço de kernel.

Em particular:

```
copy_from_user()
copy_to_user()

```

> **Segurança**
>
> Um ponteiro recebido de um programa executado em espaço de usuário não poderá ser tratado como um ponteiro comum e acessado diretamente pelo módulo.
>
> Os mecanismos de acesso à memória do usuário deverão ser utilizados corretamente.
>
> O relatório deverá explicar os motivos dessa restrição.

### 5.5. Tratamento de erros

A implementação deverá seguir o seguinte contrato:

| Situação                     | Código de erro |
| :--------------------------- | :------------- |
| Comando desconhecido         | `-ENOTTY`      |
| Ponteiro de usuário inválido | `-EFAULT`      |
| Divisão por zero             | `-EDOM`        |
| Transbordamento aritmético   | `-ERANGE`      |
| Operação válida              | Sucesso        |

Os alunos deverão compreender como os códigos de erro são propagados até o processo cliente.

---

## 6. Ambiente de desenvolvimento

A atividade deverá ser realizada em uma máquina virtual utilizando Alpine Linux.

### 6.1. Ferramentas necessárias

O ambiente deverá possuir:

- Zig 0.16.0.
- Compilador C.
- GNU Make.
- Ferramentas de desenvolvimento do kernel.
- `strace`.
- `kmod`.
- Git.

Parte das ferramentas poderá ser instalada utilizando:

```
apk add build-base make kmod strace git

```

O compilador Zig 0.16.0 deverá ser instalado e configurado separadamente, conforme o ambiente utilizado.

### 6.2. Verificação do kernel

Identifique a versão do kernel em execução:

```
uname -r

```

Verifique o compilador Zig:

```
zig version

```

A versão apresentada deverá ser:

```
0.16.0

```

Os arquivos de desenvolvimento do kernel deverão corresponder à variante e à versão do kernel utilizado.

Por exemplo, sistemas Alpine que utilizam o kernel LTS normalmente precisam do pacote:

```
apk add linux-lts-dev

```

> **Atenção**
>
> O pacote de desenvolvimento deverá ser compatível com o kernel efetivamente carregado.
>
> O nome do pacote poderá variar conforme a variante do kernel utilizada.
>
> Se houver incompatibilidade entre os arquivos de desenvolvimento e o kernel em execução, o módulo poderá não ser compilado ou carregado corretamente.

---

## 7. Etapas de desenvolvimento

### Etapa 1 — Investigação do kernel Linux

Antes da implementação, vocês deverão consultar o código-fonte oficial do kernel Linux e localizar:

1. A definição de `struct file_operations`.
2. O campo `unlocked_ioctl`.
3. A implementação da chamada de sistema `ioctl`.
4. Os mecanismos utilizados para localizar o manipulador associado a um dispositivo.
5. As funções utilizadas para transferir dados entre espaço de usuário e espaço de kernel.

O relatório deverá identificar os arquivos e as funções encontrados, explicando suas responsabilidades.

### Etapa 2 — Implementação das funções Zig

Implementem as quatro operações matemáticas utilizando Zig 0.16.0.

As funções deverão:

- Receber os operandos.
- Validar os parâmetros.
- Executar as operações.
- Identificar erros.
- Retornar resultados ou códigos de erro.

As operações deverão ser testadas inicialmente fora do kernel.

### Etapa 3 — Desenvolvimento do módulo

Implementem a infraestrutura necessária para:

- Registrar o dispositivo de caractere.
- Associar operações ao dispositivo.
- Receber requisições `ioctl`.
- Encaminhar o processamento às funções Zig.
- Retornar os resultados ao programa cliente.
- Liberar os recursos quando o módulo for removido.

### Etapa 4 — Integração com Kbuild

Criem o processo de compilação necessário para produzir:

```
zigcalc.ko

```

O arquivo deverá incorporar as funções desenvolvidas em Zig.

### Etapa 5 — Implementação do cliente

Desenvolvam o programa `zigcalc` utilizando Zig 0.16.0.

O programa deverá interpretar os argumentos da linha de comando, comunicar-se com o módulo e apresentar os resultados.

### Etapa 6 — Carregamento e testes

Carreguem o módulo:

```
insmod ./zigcalc.ko

```

Verifiquem os módulos carregados:

```
lsmod | grep zigcalc

```

Consultem as informações do módulo:

```
modinfo ./zigcalc.ko

```

Verifiquem a existência do dispositivo:

```
ls -l /dev/zigcalc

```

Consultem as mensagens do kernel:

```
dmesg | tail -n 30

```

Executem os testes do programa cliente.

Ao finalizar, descarreguem o módulo:

```
rmmod zigcalc

```

> **Criação do dispositivo**
>
> Caso o dispositivo `/dev/zigcalc` não seja criado automaticamente, investiguem a relação entre os números *major* e *minor*, o registro de dispositivos e o mecanismo de gerenciamento de dispositivos do Alpine Linux.
>
> O relatório deverá explicar como o dispositivo foi disponibilizado.

### Etapa 7 — Investigação utilizando strace

Utilizem `strace` para observar as chamadas de sistema realizadas pelo programa cliente.

Exemplo:

```
strace -e trace=openat,ioctl,close \
    ./zigcalc soma 10 20

```

Identifiquem:

- A abertura do dispositivo.
- O descritor de arquivo utilizado.
- A chamada `ioctl`.
- O comando enviado ao módulo.
- O valor retornado pela chamada.
- O fechamento do descritor.

> **Questão fundamental**
>
> Por que o `strace` apresenta uma chamada `ioctl`, mas não apresenta uma chamada de sistema denominada `zig_soma`?
>
> Expliquem como a execução chega à função Zig implementada no módulo.

---

## 8. Testes obrigatórios

A solução deverá passar pelos seguintes testes:

| Teste                           | Resultado esperado     |
| :------------------------------ | :--------------------- |
| Carregamento do módulo          | Sucesso                |
| Consulta com `lsmod`            | Módulo identificado    |
| Verificação de `/dev/zigcalc`   | Dispositivo disponível |
| Soma                            | Resultado correto      |
| Subtração                       | Resultado correto      |
| Multiplicação                   | Resultado correto      |
| Divisão                         | Resultado correto      |
| Divisão por zero                | Erro tratado           |
| Comando desconhecido            | Erro tratado           |
| Transbordamento aritmético      | Erro tratado           |
| Execução simultânea de clientes | Resultados corretos    |
| Descarregamento do módulo       | Recursos liberados     |
| Verificação de `dmesg`          | Ausência de falhas     |

Os testes deverão ser reproduzíveis por meio de um script.

---

## 9. Investigação obrigatória

O relatório técnico deverá responder às questões apresentadas a seguir.

### 9.1. Arquitetura do Linux

1. Qual é a diferença entre espaço de usuário e espaço de kernel?
2. Por que um programa comum não pode executar diretamente uma função do kernel?
3. O que acontece com o nível de privilégio do processador durante uma chamada de sistema?
4. Qual é a diferença entre uma função do kernel e uma chamada de sistema?
5. O que é um módulo carregável do kernel?

### 9.2. Comunicação utilizando ioctl

6. Por que foi possível implementar uma nova funcionalidade sem criar uma syscall?
7. Qual é o papel da chamada `ioctl(2)`?
8. Como o kernel identifica o dispositivo que deverá receber uma requisição?
9. Como o kernel encontra o manipulador `unlocked_ioctl`?
10. Por que ponteiros provenientes de espaço de usuário exigem tratamento especial?
11. Qual é a finalidade das funções `copy_from_user()` e `copy_to_user()`?

### 9.3. Zig e o kernel Linux

12. Por que foi necessário utilizar uma ABI compatível com C?
13. Qual é a diferença entre compilar um programa Zig convencional e produzir código objeto para o kernel?
14. Por que determinadas funcionalidades da biblioteca padrão Zig não são apropriadas para utilização no kernel?
15. Como o Kbuild incorpora código objeto produzido pelo compilador Zig?
16. Quais dificuldades foram encontradas na integração entre Zig 0.16.0 e o kernel Linux?

### 9.4. Segurança e estabilidade

17. O que poderia acontecer se o módulo acessasse uma posição inválida de memória?
18. Qual é a diferença entre uma falha no programa cliente e uma falha no módulo?
19. Por que o desenvolvimento de módulos exige cuidados adicionais?
20. O que aconteceria se dois processos solicitassem operações simultaneamente?

> **Sobre as respostas**
>
> As respostas deverão demonstrar a compreensão dos mecanismos internos do Linux.
>
> Não será suficiente reproduzir definições ou descrever apenas a sequência de comandos executados.
>
> Utilizem referências ao código-fonte do kernel sempre que apropriado.

---

## 10. Organização do projeto

O projeto deverá possuir, no mínimo, a seguinte estrutura:

```
zig-kernel-ioctl/
│
├── README.md
│
├── Makefile
│
├── kernel/
│   ├── zigcalc.zig
│   ├── zigcalc_glue.c
│   ├── zigcalc_ioctl.h
│   └── Kbuild
│
├── client/
│   └── main.zig
│
├── tests/
│   └── test.sh
│
└── docs/
    └── relatorio.pdf

```

Arquivos adicionais poderão ser incluídos conforme as necessidades da implementação.

O arquivo `README.md` deverá conter as instruções necessárias para:

- Preparar o ambiente.
- Compilar o módulo.
- Compilar o cliente.
- Carregar o módulo.
- Executar os testes.
- Descarregar o módulo.

---

## 11. Entrega

A entrega deverá ser realizada no repositório GitHub utilizado na disciplina.

O branch deverá possuir obrigatoriamente o nome:

```
zig-kernel-ioctl

```

O projeto deverá estar organizado em uma pasta também denominada:

```
zig-kernel-ioctl

```

A entrega deverá incluir:

1. Código-fonte completo do módulo.
2. Código-fonte completo do programa cliente.
3. Arquivos necessários à compilação.
4. Script de testes.
5. Arquivo `README.md`.
6. Relatório técnico em PDF.
7. Evidências dos testes realizados.

> **Entrega de código-fonte**
>
> Não será aceita uma entrega contendo apenas arquivos binários.
>
> Os códigos-fonte e os procedimentos de compilação deverão permitir a reprodução da solução no ambiente especificado.

---

## 12. Relatório técnico

O relatório deverá conter, no mínimo:

### 12.1. Introdução

Apresentação do problema, dos objetivos e da arquitetura adotada.

### 12.2. Fundamentação técnica

Explicação sobre módulos do kernel, dispositivos de caractere, chamadas de sistema e comunicação entre os espaços de execução.

### 12.3. Implementação

Descrição da solução desenvolvida, identificando os componentes implementados em Zig e os mecanismos utilizados para sua integração com o kernel.

### 12.4. Testes e resultados

Apresentação dos testes executados, dos resultados obtidos e das evidências de funcionamento.

### 12.5. Investigação do kernel

Respostas às questões obrigatórias, incluindo referências aos arquivos e às funções examinados no código-fonte do Linux.

### 12.6. Dificuldades encontradas

Discussão das dificuldades técnicas, especialmente aquelas relacionadas à integração entre Zig e o kernel Linux.

### 12.7. Conclusões

Análise dos conhecimentos adquiridos e das características da solução desenvolvida.

### 12.8. Referências

Identificação das fontes técnicas utilizadas.

---

## 13. Critérios de avaliação

| Critério                                      | Peso     |
| :-------------------------------------------- | :------- |
| Implementação funcional do módulo             | 25%      |
| Utilização efetiva de Zig 0.16.0              | 20%      |
| Comunicação correta por `ioctl`               | 15%      |
| Tratamento de erros e segurança               | 15%      |
| Investigação dos mecanismos internos do Linux | 15%      |
| Qualidade do relatório e dos testes           | 10%      |
| **Total**                                     | **100%** |

A avaliação considerará tanto o funcionamento da solução quanto a compreensão dos mecanismos utilizados.

---

## 14. Segurança do ambiente

> **Atenção — Código em espaço de kernel**
>
> O desenvolvimento e a execução de módulos do kernel envolvem riscos à estabilidade do sistema operacional.
>
> Diferentemente de um programa convencional, uma falha em código executado dentro do kernel poderá comprometer todo o sistema.
>
> **Todos os testes deverão ser realizados exclusivamente em uma máquina virtual destinada à atividade.**
>
> Antes de carregar o módulo pela primeira vez, criem um snapshot da máquina virtual.
>
> Não utilizem servidores de produção ou computadores que armazenem informações importantes.

---

## 15. Desafio adicional — Implementação sem C

> **Desafio avançado**
>
> A utilização de uma camada de integração em C é permitida nesta atividade.
>
> Entretanto, investiguem a possibilidade de implementar diretamente em Zig os mecanismos necessários ao registro e à inicialização do módulo.
>
> A investigação deverá considerar:
>
> - As estruturas e os símbolos esperados pelo kernel.
> - Os pontos de entrada e saída de um módulo.
> - A compatibilidade com as interfaces do kernel.
> - As limitações de Zig 0.16.0.
> - A integração com Kbuild.
>
> Não é obrigatório eliminar a camada C.
>
> O objetivo deste desafio é compreender os obstáculos envolvidos na utilização de uma linguagem diferente de C no desenvolvimento de módulos do kernel Linux.

---

## 16. Referências técnicas

### Kernel Linux

- [**Documentação oficial do kernel Linux**](https://docs.kernel.org/)
- [**Building External Modules — Kbuild**](https://docs.kernel.org/kbuild/modules.html)
- [**Documentação de ioctl**](https://docs.kernel.org/driver-api/ioctl.html)
- [**Código-fonte oficial do Linux**](https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git)

### Zig

- [**Documentação oficial do Zig 0.16.0**](https://ziglang.org/documentation/0.16.0/)
- [**Repositório oficial do Zig**](https://github.com/ziglang/zig)

### Alpine Linux

- [**Alpine Linux Wiki**](https://wiki.alpinelinux.org/)
- [**Repositório de pacotes do Alpine Linux**](https://pkgs.alpinelinux.org/)

### Chamadas de sistema

- [**ioctl(2) — Linux Manual Page**](https://man7.org/linux/man-pages/man2/ioctl.2.html)
- [**strace — Documentação**](https://strace.io/)

---

## 17. Considerações finais

Esta atividade tem como objetivo demonstrar que o kernel Linux pode ser estendido utilizando módulos carregáveis e que novas funcionalidades podem ser disponibilizadas aos processos sem a necessidade de implementar novas chamadas de sistema.

O desenvolvimento deverá explorar a integração entre Zig 0.16.0 e o kernel Linux, a implementação de dispositivos de caractere e a utilização da interface `ioctl(2)`.

Mais importante do que implementar uma calculadora é compreender os mecanismos que permitem a comunicação entre um processo e uma funcionalidade executada dentro do kernel.

> **Resultado esperado**
>
> Ao final da atividade, vocês deverão possuir um módulo funcional que:
>
> - Seja carregado dinamicamente pelo kernel Linux.
> - Execute operações implementadas em Zig 0.16.0.
> - Disponibilize um dispositivo de caractere.
> - Receba requisições por meio de `ioctl(2)`.
> - Retorne resultados para um programa em espaço de usuário.
> - Trate erros sem comprometer a estabilidade do sistema.
>
> **Tudo isso sem criar uma nova chamada de sistema.**