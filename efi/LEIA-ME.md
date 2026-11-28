# EFI — o que tem aqui e o que você precisa trocar

```
efi/EFI/                 EFI completa: copie para a raiz do pendrive
│   BOOT/BOOTx64.EFI
│   OC/OpenCore.efi      OpenCore 1.0.8 (build DEBUG, grava log do boot)
│   OC/config.plist      <- SMBIOS ZERADO: gere o seu (ver abaixo)
│   OC/ACPI/              SSDT-EC, SSDT-USBX
│   OC/Kexts/            Lilu, VirtualSMC, WhateverGreen, AppleALC, RestrictEvents,
│                        RealtekRTL8111, USBToolBox, UTBMap, AppleMCEReporterDisabler
│   OC/Drivers/          OpenRuntime, HfsPlus, OpenCanopy, ResetNvramEntry
│   OC/Tools/            OpenShell
│   OC/Resources/        ícones e fontes do OpenCanopy
efi/config-tahoe-radvesa.plist    variante: Tahoe com -radvesa
efi/config-tahoe-sem-voodoo.plist variante: Tahoe sem VoodooHDA
efi/config-nootrx-nootrx.plist    variante: NootRX 1.0.0 no lugar do WhateverGreen
```

Os arquivos `config-*.plist` são **só configuração**: para usar uma variante, troque o
`EFI/OC/config.plist` por ela (e, no caso do NootRX, coloque o `NootRX.kext` em `OC/Kexts` e ligue a
entrada em `Kernel > Add`, desligando o WhateverGreen — os dois juntos não funcionam).

## Obrigatório antes de bootar

Este `config.plist` traz **serial, MLB, UUID e ROM zerados**:

```
SystemSerialNumber = SERIAL000000
MLB                = MLB0000000000000
SystemUUID         = 00000000-0000-0000-0000-000000000000
ROM                = AAAAAAAA   (6 bytes zero)
```

Gere os seus com `GenSMBIOS` (`MacPro7,1`) ou `macserial` do OpenCorePkg e cole em
`PlatformInfo > Generic`. Com serial zerado o macOS não ativa iCloud/iMessage e pode nem concluir
alguns passos da instalação.

## Validar depois de editar

```powershell
..\scripts\verificar-efi.ps1 -Efi E:\EFI
```

Esperado: `No issues found` do `ocvalidate` (versão **1.0.8**, a mesma do OpenCore) e todos os
arquivos referenciados presentes.
