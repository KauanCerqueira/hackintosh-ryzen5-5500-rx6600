# Licença e créditos

## O que é deste repositório

Textos, tabelas de diagnóstico, scripts PowerShell (`scripts/`) e os `config.plist` montados para
esta máquina: **MIT** — use, copie e adapte, mantendo o aviso de copyright.

```
MIT License

Copyright (c) 2026 Kauan Cerqueira

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## O que NÃO é deste repositório

Os binários em `efi/EFI` (OpenCore, drivers, kexts) são de terceiros e continuam sob as licenças
originais dos seus autores:

| Componente | Origem | Licença |
|---|---|---|
| OpenCore, OpenRuntime, OpenCanopy, OpenShell, ResetNvramEntry, macserial | [Acidanthera/OpenCorePkg](https://github.com/acidanthera/OpenCorePkg) | BSD-3-Clause |
| Lilu | [Acidanthera/Lilu](https://github.com/acidanthera/Lilu) | BSD-3-Clause |
| VirtualSMC | [Acidanthera/VirtualSMC](https://github.com/acidanthera/VirtualSMC) | BSD-3-Clause |
| WhateverGreen | [Acidanthera/WhateverGreen](https://github.com/acidanthera/WhateverGreen) | BSD-3-Clause |
| AppleALC | [Acidanthera/AppleALC](https://github.com/acidanthera/AppleALC) | BSD-3-Clause |
| RestrictEvents | [Acidanthera/RestrictEvents](https://github.com/acidanthera/RestrictEvents) | BSD-3-Clause |
| RealtekRTL8111 | [Mieze/RTL8111_driver_for_OS_X](https://github.com/Mieze/RTL8111_driver_for_OS_X) | GPL-2.0 |
| USBToolBox / UTBMap | [USBToolBox](https://github.com/USBToolBox/tool) | BSD-3-Clause |
| AppleMCEReporterDisabler | [xlnc/AppleMCEReporterDisabler](https://github.com/acidanthera/bugtracker) (comunidade) | conforme o autor |
| NootRX (apenas citado em variante) | [ChefKissInc/NootRX](https://github.com/ChefKissInc/NootRX) | conforme o autor — repositório **arquivado, sem release oficial** |
| HfsPlus.efi | [Acidanthera/OcBinaryData](https://github.com/acidanthera/OcBinaryData) | conforme o autor |

## macOS

Este repositório **não distribui** software da Apple: nenhuma imagem de instalação, nenhum
`BaseSystem.dmg`, nenhum framework. O macOS é baixado direto dos servidores da Apple pelo
`macrecovery`. Instalar macOS em hardware que não é Apple contraria o contrato de licença da Apple —
o conteúdo aqui é registro técnico de uma máquina própria, não incentivo.

## Dados removidos de propósito

Serial, MLB, UUID e ROM do SMBIOS foram zerados nos `config.plist`, e nos logs de boot em `logs/`
os mesmos valores e o MAC da placa de rede foram substituídos por `SERIAL000000`,
`MLB0000000000000`, `00000000-0000-0000-0000-000000000000` e `00:00:00:00:00:00`.
