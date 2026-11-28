# macOS Tahoe 26: o que aconteceu, com evidência

Resumo: a atualização do Sequoia 15.8.3 para o Tahoe 26.7.3 terminou, mas o sistema **não passa do
boot**. O OpenCore entrega o kernel, a máquina reseta ~27 s depois e volta para o Windows. Não há
kernel panic registrado. **A hipótese gráfica não foi confirmada** — foi testada e não explicou tudo.

## O que os logs mostram

| Prova | Linha do log |
|---|---|
| O volume iniciado é o Tahoe | `OCAK: Read kernel version 25.6.0 (250600)` |
| Instalação 26.7.3 | entrada `Recovery 26.7.3` nas entradas de boot |
| É o SSD com o sistema, não o pendrive | `\A6F1CA0C-…\System\Library\CoreServices\boot.efi` |
| O OpenCore terminou o trabalho | `EXITBS:START` ~27 s depois do início |
| Não houve panic | `OC: Panic log does not exist` |

`EXITBS:START` = o OpenCore passou o controle ao macOS sem erro. Quem morre é o sistema, depois,
no começo do modo gráfico. Reset sem panic é assinatura de **hang de GPU / reset duro**, não de
kernel panic com texto na tela.

## Placar dos 7 boots testados

As configs foram trocadas uma variável por vez:

| # | Config | `-radvesa` | VoodooHDA | Kext de GPU | Resultado |
|---|---|---|---|---|---|
| 1 | base Tahoe | não | não | WhateverGreen | reset |
| 2 | base Tahoe | não | não | WhateverGreen | reset |
| 3 | com `-radvesa` | **sim** | não | WhateverGreen | **boot OK** |
| 4 | com `-radvesa` | **sim** | não | WhateverGreen | **boot OK** |
| 5 | + áudio VoodooHDA | sim | sim | WhateverGreen | reset |
| 6 | idem, outro boot | sim | sim | WhateverGreen | **boot OK** |
| 7 | NootRX no lugar do WEG | sim | sim | NootRX 1.0.0 | reset |

Conclusões possíveis, e só essas:

- **O único fator presente em todos os sucessos, e ausente em todos os resetes sem ele, é o
  `-radvesa`** (desliga a aceleração da GPU, cai em VESA). Ou seja, o que quebra tem relação com o
  caminho gráfico acelerado.
- **WhateverGreen não é a causa isolada**: trocá-lo pelo NootRX 1.0.0 (o caminho do projeto
  [Tahoe-on-Ryzen](https://github.com/luccaroli/Tahoe-on-Ryzen), mesmo Ryzen 5500 + RX 6600) deu
  reset igual.
- **VoodooHDA apareceu em 2 dos 3 resetes com `-radvesa`, mas teve 1 boot bom** — não é prova,
  ficou como suspeito secundário.
- O reset acontece **também** pela ESP interna do SSD e **também** pelo pendrive, com arquivos
  idênticos (SHA-256 iguais): não é cópia corrompida de EFI.

## O que não foi testado

- BIOS: CSM off / Above 4G on / **Resizable BAR off** / XMP off.
- Saída de vídeo: a máquina estava numa **TV que negocia 1360×768**, modo não nativo da RX 6600;
  HDMI vs DisplayPort e monitor de verdade não foram testados.
- `csr-active-config`, SIP e `SecureBootModel` no 26.
- Regressão do AMD_Vanilla para Darwin 25 em Zen 3 (o patch aplica, mas não há confirmação de que a
  combinação 5500 + 26 esteja limpa).

## O que se perde no 26, mesmo se o boot funcionar

- **Áudio analógico onboard**: segundo o guia do Dortania para o Tahoe, o `AppleHDA.kext` não faz
  mais parte do macOS 26, então o AppleALC fica sem base. HDMI/DisplayPort e áudio USB continuam;
  o onboard só voltaria com VoodooHDA e SIP rebaixado.
- **É a última versão para Intel/AMD via patches**: o macOS 27 é só Apple Silicon.
- O Dortania registra panic do WhateverGreen com GPU AMD no 26, sem contorno além de remover o kext.

## Como repetir o diagnóstico

1. Use OpenCore build **DEBUG** (`Misc > Debug`: `AppleDebug`, `ApplePanic`, `DisableWatchDog`).
2. Boote, deixe morrer, e leia o `opencore-*.txt` na raiz da ESP.
3. Procure: versão do kernel lido, `EXITBS:START`, `Panic log does not exist`.
4. Mude **uma** variável por boot e anote o placar — como na tabela acima.

Os logs de exemplo desta máquina, com serial/MLB/MAC trocados, estão em
[`logs/`](../logs/).
