# Hardware da máquina de referência

Tudo documentado aqui foi verificado nesta máquina, não em teoria.

| Peça | Modelo / identificação | Detalhe |
|---|---|---|
| CPU | AMD Ryzen 5 5500 — 6 núcleos, 12 threads, Zen 3 | `Kernel > Patch` com `cpuid` de **6 núcleos** (`ba 06 00 00 00`) |
| GPU | AMD Radeon RX 6600, 8 GB, Navi 23 (gfx1032) | `agdpmod=pikera`; Metal 3 confirmado no Sequoia |
| Placa-mãe | AM4, chipset B450, BIOS AMI/ALASKA | sem Wi-Fi onboard; rede por cabo |
| RAM | 24 GB | `revpatch=sbvmm` para o "Sobre este Mac" não mentir |
| Rede | Realtek PCIe GbE | `RealtekRTL8111.kext` 3.0.4 |
| Áudio | Realtek ALC S1200A | `AppleALC` 1.9.7, `alcid=1` |
| Armazenamento | SSD SATA 238 GB (macOS) + NVMe 1 TB (Windows) | macOS em AHCI, cada sistema na sua ESP ou uma ESP só |

## USB: 3 controladores, 26 portas

| ACPI | Caminho PCI | Portas | Quem é |
|---|---|---|---|
| `PTXH` | `PciRoot(0x0)/Pci(0x2,0x1)/Pci(0x0,0x0)` | 14 | chipset B450 (Promontory, `1022:43d5`) |
| `XHC0` | `PciRoot(0x0)/Pci(0x8,0x1)/Pci(0x0,0x3)` | 6 | controlador do Ryzen (`1022:1639`) |
| `XHC1` | `PciRoot(0x0)/Pci(0x8,0x1)/Pci(0x0,0x4)` | 6 | controlador do Ryzen (`1022:1639`) |

Nenhum passa de 15 portas, então o mapa USB não precisa cortar nada — o ganho é declarar tipo de
conector e fixar a contagem. O mapa usado está em [04-mapa-usb.md](04-mapa-usb.md).

## Como o hardware foi inventariado (sem chute)

1. **Árvore USB do Windows** (`usbdump.exe` do USBToolBox + IOCTL dos hubs) → caminho PCI, nome
   ACPI e contagem de portas de cada controlador.
2. **DSDT da própria placa** (`GetSystemFirmwareTable`, 44.822 bytes) → `_ADR` e `_UPC` de cada
   porta, ou seja, o que o firmware diz que cada conector é.
3. **Mapa publicado de uma B450M irmã** só para conferir o formato do plist e a divisão de portas
   do chipset (SS 1–4, USB 2 de 5 a 14) — não para copiar valores.

## O que não foi verificado

- Qual conector físico da placa corresponde a cada porta lógica: a contagem e os tipos são
  coerentes com os dispositivos ligados, mas não houve teste plugando em cada buraco.
- No macOS, `ioreg -p IOService -c AppleUSBHostController -r -d 1` mostra `UsbConnector` e `port`
  por controlador; é o teste que fecha essa conta.
