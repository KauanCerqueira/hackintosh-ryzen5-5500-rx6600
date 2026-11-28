# Mapa USB (UTBMap.kext) — 3 controladores, 26 portas

Estado: instalado e validado por `ocvalidate` (o teste de boot está descrito em 03-pendrive-e-instalacao.md).

## Por que não havia mapa

`USBToolBox.kext` estava na EFI e era injetado (`OC: Prelinked injection USBToolBox.kext v1.2.0`), mas **não existia `UTBMap.kext`** — nem pasta em `EFI/OC/Kexts`, nem entrada em `Kernel > Add`. O USBToolBox é só a base que lê o mapa; sem mapa ele não injeta nada. O `UTBMap.kext` da ASRock B450M Steel Legend tinha sido removido em 27/11 (mapa de outra placa).

## De onde vieram os dados

Sem chute e sem USBToolBox: leitura da máquina.

1. **Windows, árvore USB** (`usbdump.exe` do projeto USBToolBox + IOCTL do hub): três controladores, com caminho PCI e nome ACPI.
2. **DSDT da própria placa** (dump via `GetSystemFirmwareTable`, 44.822 bytes): dispositivos de porta com `_ADR` e `_UPC`.
3. **Referência de formato**: UTBMap.kext publicado para uma B450M ASUS irmã (TUF B450M-PRO S) para confirmar layout do plist e a divisão de portas do chipset Promontory.

## Controladores

| ACPI | Caminho PCI | Portas (hub) | Quem é |
|---|---|---|---|
| `PTXH` | `PciRoot(0x0)/Pci(0x2,0x1)/Pci(0x0,0x0)` | 14 | chipset B450 (1022:43d5) |
| `XHC0` | `PciRoot(0x0)/Pci(0x8,0x1)/Pci(0x0,0x3)` | 6 | Ryzen 5 5500 (1022:1639) |
| `XHC1` | `PciRoot(0x0)/Pci(0x8,0x1)/Pci(0x0,0x4)` | 6 | Ryzen 5 5500 (1022:1639) |

Nenhum controlador passa de 15 portas (14/6/6), então o mapa não precisa cortar porta nenhuma — o ganho é declarar tipo de conector e fixar a contagem.

## Dispositivos encontrados (Windows, no momento do dump)

| Controlador | Porta | Dispositivo |
|---|---|---|
| PTXH | 5 | controle Xbox 360 (3537:1040) |
| PTXH | 10 | pendrive OPENCORE (1609:3A04) |
| PTXH | 11 | dongle 2.4 GHz do teclado AULA F75 (3554:FA09) |
| PTXH | 14 | dongle 2.4 GHz do mouse (1D57:FA60) |
| XHC0 | 1 | webcam + áudio USB (4C4A:4A55) |
| XHC0 | 2 | mouse gamer com fio (1D57:FA7D) |

## Mapa gravado

Tipos: `3` = USB 3 Type-A, `0` = USB 2 Type-A, `255` = interno.

| Controlador | Portas 1-4 | 5-8 | 9-14 |
|---|---|---|---|
| PTXH | 3 | 3 | 0 |
| XHC0 | 3 (5,6 = 3; 3,4 = 255) | — | — |
| XHC1 | 3 (5,6 = 3; 3,4 = 255) | — | — |

Base de cada escolha:

- **PTXH 1-4 = USB 3**: no xHCI do Promontory as portas SuperSpeed vêm primeiro; a placa B450M irmã publica exatamente `SS01-04`. Os quatro dispositivos ligados nesta máquina estão todos em 5 ou acima, coerente com 5-14 sendo USB 2.
- **PTXH 5-8 = 3**: são o lado USB 2 dos quatro conectores azuis traseiros (mesma marcação da placa irmã). Trocar 3 por 0 aqui muda só potência/cobrança, não o funcionamento.
- **PTXH 9-14 = 0**: os seis conectores USB 2 restantes da placa (2 traseiros pretos + 4 dos dois headers internos).
- **XHC0/XHC1 1,2,5,6 = 3**: o DSDT declara essas quatro como USB 3; 1 e 2 são o lado USB 2 do conector (webcam e mouse estão ali) e 5 e 6 são as SuperSpeed.
- **XHC0/XHC1 3,4 = 255**: o DSDT declara `_UPC` "não conectável" nessas duas; ficam marcadas como internas em vez de sumirem, para não perder porta caso o firmware esteja errado.
- **Tipo-C não foi usado** (o `_UPC` de XHC1 devolve tipo 10 = Type-C em duas portas), porque esta placa **não tem conector Type-C**; é boilerplate do DSDT compartilhado entre modelos ASUS.

## Como foi instalado

- `E:\EFI\OC\Kexts\UTBMap.kext\Contents\Info.plist` (kext só de plist, sem executável)
- `Kernel > Add` do `config.plist`: entrada `UTBMap.kext` **depois** de `USBToolBox.kext`
- Backup: `E:\EFI\OC\config.plist.bak-pre-utbmap`

## O que confirmar no próximo boot

1. Log do OpenCore em `E:\opencore-*.txt`: deve aparecer `OC: Prelinked injection UTBMap.kext ... Success` sem erro.
2. No macOS: `ioreg -p IOService -c AppleUSBHostController -r -d 1 | grep -i -E "UsbConnector|port"` ou o Hackintool na aba USB devem mostrar as 26 portas com os tipos acima.
3. Testar: pendrive no USB 3 traseiro (deve aparecer como SuperSpeed, 5 Gb/s) e o teclado AULA F75 no dongle.

## Pendências

- Confirmar no boot que a injeção passa; se `IONameMatch` não casar (nome ACPI diferente no IORegistry), trocar a chave do personality para `IOPropertyMatch` com `pcidebug` `0:2:1`/`0:8:1`.
- Não se sabe qual índice é cada conector físico do chipset: se algum dia for preciso separar frente/trás, fazer descoberta com USBToolBox plugando um dispositivo em cada porta.
