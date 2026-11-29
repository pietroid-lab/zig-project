Interpretador de MBR
tags	
sistemas-operacionais
,
ciencia-da-computacao
,
zig
,
mbr
,
armazenamento
,
projeto-pratico
aliases	Interpretador de MBR
13 de out. de 2026Leitura de 10 min

Interpretador de MBR em Zig 0.16.0
Identificação

Curso: Ciência da Computação
Disciplina: Sistemas Operacionais
Modalidade: Projeto prático em grupo
Linguagem obrigatória: Zig 0.16.0
Entrega: Repositório privado na organização GitHub da disciplina >

1. Contextualização
Um dispositivo de armazenamento pode conter uma ou mais partições. No esquema clássico de particionamento MBR (Master Boot Record), o primeiro setor lógico de 512 bytes contém informações utilizadas para identificar as partições do disco.

Neste projeto, o grupo desenvolverá o mbrcli, um interpretador de MBR que lê uma imagem binária de disco e apresenta informações sobre suas partições. A ferramenta deve interpretar diretamente os bytes da imagem, sem delegar essa tarefa a programas ou bibliotecas que já implementem o formato MBR.

Atenção: este é um analisador somente de leitura. O projeto não deve modificar partições, escrever em imagens ou acessar dispositivos de bloco reais.

2. Objetivos de aprendizagem
Ao concluir o projeto, espera-se que os estudantes consigam:

Explicar a finalidade do MBR e sua relação com o processo de inicialização e com o particionamento de discos.
Manipular dados binários utilizando offsets e tamanhos de campos.
Interpretar números inteiros em representação little-endian.
Diferenciar os conceitos de endereçamento CHS e LBA.
Utilizar recursos de leitura de arquivos e tratamento de erros da linguagem Zig 0.16.0.
Detectar entradas de partição inconsistentes ou inválidas.
Produzir testes automatizados e documentação técnica.
Trabalhar colaborativamente usando Git e GitHub, com histórico individual de contribuições.
3. Formato do MBR
O trabalho considerará imagens cujos setores lógicos possuem 512 bytes. O MBR está localizado no setor lógico de índice LBA 0, correspondente aos primeiros 512 bytes do arquivo.

3.1. Organização dos 512 bytes
Offset absoluto (bytes)	Comprimento	Descrição
0–439	440 bytes	Área convencional de código de inicialização
440–443	4 bytes	Identificador do disco (disk signature)
444–445	2 bytes	Campo reservado
446–509	64 bytes	Tabela com quatro entradas de partição
510–511	2 bytes	Assinatura do setor: 55 AA
Verificação da assinatura

Os bytes nos offsets 510 e 511 devem ser, respectivamente, 0x55 e 0xAA. O grupo deverá detectar a ausência dessa assinatura e produzir um diagnóstico claro.

3.2. Entradas da tabela de partições
A tabela contém quatro entradas, cada uma com 16 bytes. A primeira começa no offset absoluto 446; as demais começam em 462, 478 e 494.

Offset relativo à entrada	Tamanho	Campo
0	1 byte	Indicador de inicialização (boot flag)
1	3 bytes	Endereço CHS inicial
4	1 byte	Código do tipo de partição
5	3 bytes	Endereço CHS final
8	4 bytes	LBA inicial
12	4 bytes	Número de setores
Os campos LBA inicial e número de setores são inteiros sem sinal de 32 bits em little-endian.

Por exemplo, os bytes 00 08 00 00, lidos como um inteiro de 32 bits em little-endian, representam o valor decimal 2048.

Os indicadores de inicialização convencionais são 0x80 (ativa) e 0x00 (não ativa); outros valores devem gerar diagnóstico.

4. Problema a resolver
O programa receberá o caminho de uma imagem binária de disco e deverá:

Abrir o arquivo em modo somente de leitura.
Ler os 512 primeiros bytes e verificar se há dados suficientes.
Validar a assinatura do setor MBR.
Interpretar o identificador de disco de 4 bytes.
Interpretar as quatro entradas de 16 bytes.
Identificar entradas vazias e descrever as entradas ocupadas.
Calcular o início, o tamanho e o término de cada partição, em termos de setores e bytes.
Apresentar um relatório legível, com mensagens de erro e avisos quando necessário.
4.1. Interface mínima
A aplicação deverá ser executada a partir do terminal:


mbrcli caminho/para/disco.img
O comando sem argumentos, com argumentos inválidos ou com arquivo inexistente deve retornar uma mensagem de uso ou de erro apropriada.

4.2. Exemplo ilustrativo de saída
Os valores a seguir são fictícios e servem apenas como referência para o conteúdo do relatório; não é obrigatório reproduzir exatamente a formatação.


MBR Inspector
Arquivo: disco.img
Assinatura: válida (55 AA)
Identificador do disco: 0xA1B2C3D4
 
Partição 1
  Inicializável: sim
  Tipo: 0x83 (Linux)
  LBA inicial: 2048
  Setores: 204800
  Tamanho: 104857600 bytes (100 MiB)
 
Partição 2
  Inicializável: não
  Tipo: 0x07 (HPFS/NTFS/exFAT)
  LBA inicial: 206848
  Setores: 409600
  Tamanho: 209715200 bytes (200 MiB)
 
Partições 3 e 4: vazias
Identificação dos tipos

O código de tipo MBR é apenas um identificador histórico; ele não comprova qual sistema de arquivos está efetivamente gravado na partição. Por exemplo, o código 0x07 é associado a diferentes formatos.

5. Requisitos obrigatórios
R01 — Leitura de arquivo
Ler os primeiros 512 bytes de um arquivo regular, sem precisar carregar a imagem inteira em memória.
Tratar explicitamente arquivos inexistentes, sem permissão e menores que 512 bytes.
Não solicitar privilégios administrativos.
R02 — Assinatura e identificador do disco
Verificar os bytes 0x55 e 0xAA nos offsets corretos.
Informar o identificador do disco como inteiro hexadecimal de 32 bits em little-endian.
Informar com clareza quando a assinatura estiver incorreta.
R03 — Interpretação das partições
Analisar exatamente quatro entradas primárias da tabela MBR.
Informar, para cada entrada ocupada: número da entrada, flag de boot, código de tipo, LBA inicial e número de setores.
Reconhecer entradas totalmente zeradas como vazias.
Não confundir uma entrada vazia com uma partição de tamanho zero preenchida com outros dados.
R04 — Tipos de partição
Exibir sempre o código hexadecimal encontrado.
Fornecer nomes amigáveis, pelo menos para 0x07, 0x0B, 0x0C, 0x82, 0x83, 0x05, 0x0F, 0x85 e 0xEE.
Para códigos desconhecidos, indicar “desconhecido”, sem considerá-los automaticamente inválidos.
Reconhecer os tipos de partição estendida (0x05, 0x0F, 0x85) e o tipo de MBR protetor de GPT (0xEE), sem obrigatoriedade de interpretar EBRs ou GPT.
R05 — Cálculos
Adotando 512 bytes por setor lógico, calcular:

Offset inicial em bytes = LBA inicial × 512.
Tamanho em bytes = número de setores × 512.
LBA final inclusivo = LBA inicial + número de setores − 1 (para entradas com pelo menos um setor).
Capacidade em MiB = tamanho em bytes / 1 048 576.
Utilizar aritmética capaz de representar os resultados sem overflow indevido, mesmo quando os valores dos campos de 32 bits forem elevados.

R06 — Diagnósticos e consistência
Implementar verificações para:

Assinatura MBR ausente ou incorreta.
Valores inesperados da flag de boot.
Entradas não vazias com número de setores igual a zero.
Partições que ultrapassem o fim do arquivo, quando a imagem contiver os setores descritos.
Intervalos LBA que incluam indevidamente o setor 0.
Sobreposição entre intervalos de partições primárias de dados.
Observação: entradas de partição estendida e MBR protetor de GPT exigem interpretação especial. O programa deve identificá-las e evitar classificá-las incorretamente como partições de dados comuns. Não é obrigatório validar a cadeia de partições lógicas nem a tabela GPT.

Critério para tamanho do arquivo: o programa receberá imagens de disco completas, e não cópias isoladas do setor MBR; por isso, poderá comparar os limites das partições com o tamanho do arquivo.

R07 — Testes automatizados
O projeto deverá conter testes que cubram, no mínimo:

Conversão little-endian.
MBR válido sem partições.
Uma partição válida.
Quatro entradas de partição.
Assinatura inválida.
Arquivo truncado.
Flag de boot inesperada.
Intervalos sobrepostos.
Partição que termina além da imagem.
Os testes não podem depender de um dispositivo físico específico.

R08 — Documentação
O arquivo README.md deve apresentar: objetivo, requisitos, versão de Zig, instruções de compilação, execução, testes e exemplos de saída.

Também deve incluir uma breve descrição das decisões de implementação e das verificações realizadas.

6. Restrições técnicas e de segurança
Proteção de dados

**É proibido abrir dispositivos reais (/dev/sda, /dev/nvme0n1, etc.) para os testes deste exercício.**A aplicação não deve escrever no arquivo analisado.

Linguagem: Zig 0.16.0, especificamente.
A interpretação dos campos do MBR deve ser implementada pelo grupo.
Não é permitido chamar fdisk, parted, lsblk ou utilitários equivalentes para obter os resultados exibidos.
Não são permitidas bibliotecas externas que já decodifiquem MBR.
Não utilizar bibliotecas C para interpretar a tabela de partições.
Devem ser usados mecanismos de leitura de arquivos compatíveis com as APIs de Zig 0.16.0. Exemplos de versões anteriores podem não compilar nessa versão.
O programa deve tratar dados do arquivo como entrada não confiável.
O programa não precisa implementar bootloader, interpretar sistemas de arquivos, montar partições nem modificar tabelas de particionamento.
7. Organização sugerida do código
A estrutura abaixo é uma sugestão, não uma exigência de nomes de arquivos:


mbr-cli/
├── build.zig
├── README.md
├── src/
│   ├── main.zig
│   ├── mbr.zig
│   ├── partition.zig
│   └── validation.zig
├── tests/
│   ├── mbr_test.zig
│   └── validation_test.zig
└── fixtures/
    ├── valid-mbr.img
    ├── invalid-signature.img
    └── overlapping.img
É recomendável separar a leitura do arquivo, a decodificação dos bytes, as validações e a formatação da saída. Essa separação facilitará os testes.

8. Organização do trabalho em grupo no GitHub
O projeto será desenvolvido em grupos de 3 ou 4 alunos, em um repositório privado da organização GitHub da disciplina, seguindo as orientações do professor.

Cada funcionalidade relevante deverá estar associada a uma Issue.
O desenvolvimento deverá ocorrer em branches de trabalho.
A integração na branch principal deverá ser proposta por Pull Request.
Cada Pull Request deverá descrever as alterações e os testes realizados.
Sempre que possível, um integrante diferente do autor deverá revisar o Pull Request antes do merge.
Todos os integrantes devem produzir contribuições técnicas verificáveis.
A avaliação individual considerará qualidade, relevância e participação nas discussões, revisões, testes e código, e não apenas a contagem de commits ou linhas modificadas.

9. Marcos de entrega
Marco 1 — Leitura binária
 Criar o projeto Zig e o repositório.
 Implementar a abertura e leitura da imagem.
 Validar assinatura e identificador do disco.
 Implementar os primeiros testes automatizados.
 Abrir Pull Requests e realizar revisões.
Marco 1: leitura dos 512 bytes e identificação de MBR válido/inválido.

Marco 2 — Decodificação
 Interpretar as quatro entradas.
 Implementar a tabela de tipos reconhecidos.
 Calcular início, fim e capacidade das partições.
 Formatar o relatório apresentado no terminal.
 Ampliar os testes.
Marco 2: interpretação das entradas e relatório completo em casos válidos.

Marco 3 — Robustez e apresentação
 Validar inconsistências e imagens malformadas.
 Concluir os testes automatizados.
 Finalizar o README.md.
 Revisar o histórico de Issues e Pull Requests.
 Preparar uma demonstração funcional.
Marco 3: versão final, testes, documentação e demonstração.

10. Entregáveis
Ao final, o repositório deverá conter:

 Código-fonte completo.
 build.zig configurado para a versão exigida.
 Testes automatizados e instruções para executá-los.
 README.md com instruções de compilação e uso.
 Exemplos de saída para entradas válidas e inválidas.
 Evidências de colaboração por Issues, branches, Pull Requests e revisões.
 Identificação dos integrantes e responsabilidades efetivamente assumidas.
O professor poderá solicitar uma demonstração individual para confirmar a compreensão das partes implementadas. Código que não compila na versão 0.16.0 ou que não pode ser testado terá sua avaliação comprometida nos critérios correspondentes.

11. Questões para a apresentação final
Cada grupo deverá estar preparado para responder:

Qual é a diferença entre partição e sistema de arquivos?
Por que o MBR possui espaço para apenas quatro entradas de partição em sua tabela principal?
O que significa little-endian? Mostre um exemplo com quatro bytes.
Como o programa calcula o início de uma partição em bytes a partir de seu LBA inicial?
Por que não basta converter diretamente os 16 bytes de uma entrada de partição em uma struct Zig? Considere alinhamento, padding, representação em memória e endianness.
O que distingue um MBR clássico de um MBR protetor de GPT?
Quais erros poderiam ocorrer caso os dados de entrada fossem aceitos sem validação?
Como o histórico do GitHub permite identificar e avaliar as contribuições dos integrantes?
Resultado esperado

Ao final do projeto, o grupo terá desenvolvido um programa de programação de sistemas que transforma bytes de uma imagem de disco em informações úteis sobre seu esquema de particionamento, relacionando conceitos de Sistemas Operacionais, armazenamento e programação de baixo nível.