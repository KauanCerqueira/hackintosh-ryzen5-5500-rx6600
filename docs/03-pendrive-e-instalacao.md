# Pendrive, instalação e dual boot

## 1. Monte o pendrive

Precisa de: pendrive ≥ 16 GB em **FAT32**, os arquivos deste repo, acesso à internet por cabo
(a recuperação do macOS é baixada da Apple, ~800 MB) e um Windows ou Linux para preparar.

```text
E:\                        <- raiz do pendrive (FAT32)
├── EFI\                   <- a pasta efi/EFI deste repo, com o seu SMBIOS
│   ├── BOOT\BOOTx64.EFI
│   └── OC\                <- OpenCore.efi, config.plist, Kexts, Drivers, ACPI, Resources
└── com.apple.recovery.boot\
    ├── BaseSystem.dmg
    └── BaseSystem.chunklist
```

Para baixar a recuperação, use o `macrecovery.py` que vem no
[OpenCorePkg](https://github.com/acidanthera/OpenCorePkg) (`Utilities/macrecovery`):

```bash
python macrecovery.py -b Mac-27AD2F918AE68F61 -m 00000000000000000 download
```

Ele cria a pasta `com.apple.recovery.boot` no diretório atual. O board id acima é do `MacPro7,1`.

## 2. Boot

1. Reinicie e aperte `F8` (ou `F11`) na tela do firmware.
2. Escolha a entrada **UEFI** do pendrive — não a entrada sem "UEFI".
3. No menu do OpenCore: **macOS Base System** (para instalar) ou o volume já instalado.
4. `-v` está ligado: vai rolar texto. Tela preta depois de "`EXITBS:START`" é GPU, não é o
   instalador.

## 3. Partição de destino

No Utilitário de Disco:

- Selecione o **disco inteiro** (não o volume), formato APFS, mapa GUID.
- Dual boot: deixe o disco do Windows intocado. Cada sistema pode ter a sua ESP; o firmware lista
  as duas entradas. Se usar uma ESP só, ela precisa de espaço livre (~200 MB) para o OpenCore e a
  recuperação.

## 4. Instalação

1. "Reinstalar macOS" → aceite o contrato → escolha o volume APFS criado.
2. A máquina reinicia 2 a 3 vezes. **Sempre escolha a entrada certa no OpenCore**: primeiro
   `macOS Installer`, depois `macOS`, e no fim o volume do sistema.
3. Na primeira vez dentro do sistema, o `-v` continua ligado: quando estiver estável, tire
   `-v keepsyms=1 debug=0x100` do `boot-args`.

## 5. Checklist de pós-instalação (o que se confere, e como)

| Item | Onde olhar | Esperado |
|---|---|---|
| GPU com Metal | Sobre este Mac → Gráficos; `system_profiler SPDisplaysDataType` | Radeon RX 6600 8 GB, Metal 3 |
| USB | `ioreg -p IOService -c AppleUSBHostController -r -d 1` | 26 portas com tipo de conector |
| Rede | `ifconfig en0` | IP e `ping apple.com` |
| Áudio | Ajustes → Som | saída onboard, fone e HDMI |
| Sleep | menu Apple → Suspender | volta com teclado/mouse |
| iCloud/iMessage | Ajustes → ID Apple | depende do **seu** SMBIOS, não do daqui |

## 6. Dual boot

- Windows e macOS no mesmo NVMe/SSD: instale o **Windows primeiro** ou garanta que a instalação do
  macOS não apague a ESP do Windows.
- Ordem de boot: escolha no firmware (`F8`) ou deixe o OpenCore na frente e selecione `Windows`
  pelo menu dele — nesse caso o SMBIOS falso do OpenCore também vai para o Windows, o que pode
  exigir reativação do Windows. Preferir o `Windows Boot Manager` direto do firmware.
- Relógio: o Windows usa horário local, o macOS UTC. No Windows, `reg add
  "HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /t REG_DWORD
  /d 1` resolve.

## 7. Erros comuns nesta máquina

| Sintoma | Causa provável | O que fazer |
|---|---|---|
| Reinicia ~25 s depois do handoff, sem panic | GPU/WhateverGreen, estado gráfico | ver [05-tahoe-26-o-que-falhou.md](05-tahoe-26-o-que-falhou.md) |
| Tela preta, PC ligado | conector/modo não negociado (TV em 1360×768) | trocar HDMI ↔ DisplayPort, testar monitor |
| Boot loop antes do instalador | patch de núcleos errado | conferir `ba 06 00 00 00` |
| `boot-args` não muda | NVRAM | `NVRAM > Delete` ou Reset NVRAM |
| Teclas `Fn` do teclado AULA F75 erradas | modo Windows/Mac do próprio teclado | `Fn`+`E` (troca de modo), não é o mapa USB |
