# Hackintosh Ryzen 5 5500 + RX 6600 — EFI OpenCore documentada

EFI de OpenCore para uma máquina AM4 real (**Ryzen 5 5500 + Radeon RX 6600**), com o registro do
que funcionou, do que não funcionou e de como repetir cada passo. Tudo aqui foi feito na máquina,
com os logs de boot guardados em [`logs/`](logs/) — nada é cópia de fórum.

Resumo honesto: **o macOS Sequoia 15.8.3 roda com Metal completo; o macOS Tahoe 26 não passa do
boot** (detalhes em [docs/05](docs/05-tahoe-26-o-que-falhou.md)).

| Versão | Estado |
|---|---|
| macOS Sequoia 15.8.3 | ✅ boot, RX 6600 acelerada (Metal 3), áudio onboard, rede, USB por mapa, sleep |
| macOS Tahoe 26.7.3 | ❌ o OpenCore entrega o kernel e a máquina reseta ~27 s depois, sem kernel panic |

## Hardware

| Peça | Modelo | Observação |
|---|---|---|
| CPU | AMD Ryzen 5 5500 (6 núcleos / 12 threads, Zen 3) | patches AMD com `cpuid` de 6 núcleos |
| GPU | AMD Radeon RX 6600 8 GB (Navi 23) | `agdpmod=pikera` obrigatório |
| Placa-mãe | AM4, chipset B450, BIOS AMI/ALASKA | 3 controladores USB xHCI, 26 portas |
| RAM | 24 GB | — |
| Rede | Realtek PCIe GbE | `RealtekRTL8111.kext` |
| Áudio | Realtek ALC S1200A (onboard) | `AppleALC` com `alcid=1` |
| Discos | SSD SATA 238 GB (macOS) + NVMe 1 TB (Windows) | dual boot por seleção no firmware |

## Antes de usar: gere o seu SMBIOS

O `config.plist` deste repo tem **serial, MLB, UUID e ROM zerados de propósito**
(`SERIAL000000`, `MLB0000000000000`, UUID tudo zero). Não use dado de outra pessoa: além de
problemas de ativação de iMessage/FaceTime, é o tipo de coisa que quebra o serviço para todo mundo.

Gere os seus com [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) ou o `macserial` que vem no
OpenCorePkg, escolhendo `MacPro7,1`, e cole em `PlatformInfo > Generic`. O `ROM` deve ser o MAC da
sua placa de rede (`11:22:33:44:55:66` → base64 de 6 bytes).

## Como montar o pendrive

1. Pendrive de 16 GB ou mais, em **FAT32**.
2. Copie a pasta [`efi/EFI`](efi/EFI) para a **raiz** do pendrive.
3. Gere o seu SMBIOS e cole no `EFI/OC/config.plist` (passo acima).
4. Baixe a recuperação do macOS com o `macrecovery.py` do OpenCorePkg:
   ```bash
   python macrecovery.py -b Mac-27AD2F918AE68F61 -m 00000000000000000 download
   ```
   e copie a pasta `com.apple.recovery.boot` para a **raiz** do pendrive.
5. Boot: `F8` na BIOS → `UEFI: <nome do pendrive>` → no OpenCore escolha **macOS Base System**
   → Utilitário de Disco → APFS no disco de destino → Reinstalar macOS.

Passo a passo completo, com reparticionamento e dual boot, em
[docs/03-pendrive-e-instalacao.md](docs/03-pendrive-e-instalacao.md).

## BIOS (sem isso não sobe)

- CSM **desligado**, boot em modo **UEFI**
- Above 4G Decoding **ligado**
- Resizable BAR **desligado**
- Disco do macOS em **AHCI**
- Secure Boot: funciona, mas só com o OpenCore assinado + `Misc > Security > SecureBootModel`
  configurado; o caminho simples é desligar durante a instalação

## O que tem na EFI

| Componente | Versão | Para quê |
|---|---|---|
| OpenCore | 1.0.8 (build DEBUG) | bootloader; DEBUG grava log do boot na raiz do pendrive |
| Lilu | 1.7.2 | base dos patches |
| VirtualSMC | 1.3.7 | SMC falso (sensores, sleep) |
| WhateverGreen | 1.7.0 | GPU AMD: `agdpmod=pikera`, patch de conector |
| AppleALC | 1.9.7 | áudio onboard (`alcid=1`) |
| RestrictEvents | 1.1.6 | `revpatch=sbvmm` (memória/CPU no Sobre este Mac) |
| RealtekRTL8111 | 3.0.4 | ethernet |
| USBToolBox + UTBMap | 1.2.0 / 1.1 | mapa USB feito para **esta** placa (26 portas) |
| AppleMCEReporterDisabler | 1.2 | evita panic de MCE em AMD |

`boot-args`: `-v keepsyms=1 debug=0x100 agdpmod=pikera revpatch=sbvmm alcid=1`

O build DEBUG do OpenCore foi mantido porque foi ele que bootou; a troca para o RELEASE é só
substituir `BOOT/BOOTx64.EFI`, `OC/OpenCore.efi`, `Drivers/*` e `Tools/*` pelos do OpenCorePkg
1.0.8 (mesma versão, muda só o nível de log). Está descrito em
[docs/06-backup-e-rollback.md](docs/06-backup-e-rollback.md).

## Variantes de configuração

Em [`efi/`](efi/) estão os `config.plist` das tentativas no Tahoe, todos validados com
`ocvalidate 1.0.8`:

| Arquivo | Diferença |
|---|---|
| `EFI/OC/config.plist` | o que boota o Sequoia; WhateverGreen ligado, sem `-radvesa` |
| `config-tahoe-radvesa.plist` | Tahoe com `-radvesa` (isola hipótese gráfica) |
| `config-tahoe-sem-voodoo.plist` | Tahoe sem VoodooHDA, AppleALC + WhateverGreen |
| `config-nootrx-nootrx.plist` | NootRX 1.0.0 no lugar do WhateverGreen (nunca os dois juntos) |

## Estrutura

```
efi/            EFI completa (SMBIOS zerado) + variantes de config
docs/           01 hardware · 02 BIOS · 03 instalação · 04 mapa USB ·
                05 o que falhou no Tahoe · 06 backup e rollback
logs/           logs de boot reais, sanitizados (serial/MLB/MAC trocados)
scripts/        troca de EFI no pendrive e validação com ocvalidate
```

## Créditos

[OpenCore](https://github.com/acidanthera/OpenCorePkg) e os kexts são da Acidanthera e
colaboradores; cada um mantém a sua licença (ver [LICENCA.md](LICENCA.md)). Guias de referência:
[Dortania OpenCore Install Guide](https://dortania.github.io/OpenCore-Install-Guide/) e a página
de [Tahoe](https://github.com/dortania/OpenCore-Install-Guide/blob/master/extras/tahoe.md).
Instalar macOS em hardware que não é Apple contraria o contrato de licença da Apple: este repositório
existe como documentação técnica de quem fez isso na própria máquina.
