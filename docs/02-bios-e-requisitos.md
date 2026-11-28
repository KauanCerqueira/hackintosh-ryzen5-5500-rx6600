# BIOS, firmware e patches

## Firmware (UEFI)

| Opção | Valor | Por quê |
|---|---|---|
| CSM / Legacy boot | **desligado** | macOS só inicia em UEFI puro |
| Boot mode | UEFI | — |
| Above 4G Decoding | **ligado** | a RX 6600 precisa de BAR acima de 4G |
| Resizable BAR | **desligado** | com REBAR ligado a Navi 23 dá tela preta no macOS |
| Secure Boot | desligado durante a instalação | reative depois, com o OpenCore assinado, se quiser |
| SATA mode | **AHCI** | nunca RAID/IDE |
| XMP/DOCP | desligado para instalar | memória instável é a causa nº 1 de reset "sem motivo" |
| TPM | indiferente | o macOS não usa; o Windows 11 da mesma máquina sim |

## Patches de kernel para AMD

`Kernel > Patch` precisa das faixas do [AMD_Vanilla](https://github.com/AMD-OSX/AMD_Vanilla) para
**todos** os Darwin que você pretende bootar:

| Faixa | Cobre |
|---|---|
| Darwin 17 – 24 | High Sierra até Sequoia |
| Darwin 25 | macOS 26 (Tahoe) |

O patch de núcleos (`algrey - cpuid_set_cpufamily - force CPUFAMILY_INTEL_PENRYN` e o
`mov edx, <núcleos>`) tem de bater com a CPU: **Ryzen 5 5500 = 6 núcleos → `ba 06 00 00 00`**.
Núcleo a mais ou a menos dá boot em loop ou kernel panic no começo.

Como conferir no log do OpenCore: o build DEBUG imprime o kernel lido (`OCAK: Read kernel version
25.6.0 (250600)`) e descarta as faixas que não casam. Se o seu patch estiver só até Darwin 24 e
você bootar o 26, o sistema morre antes da GPU — foi um dos sustos desta máquina.

## Debug de boot (recomendado enquanto testa)

`Misc > Debug`:

| Chave | Valor | Efeito |
|---|---|---|
| `AppleDebug` | true | grava o log do boot em `opencore-AAAA-MM-DD-HHMMSS.txt` na raiz da ESP |
| `ApplePanic` | true | salva `panic.txt` quando existe kernel panic |
| `DisableWatchDog` | true | não reinicia sozinho por timeout do firmware |
| `Target` | 65 | log em arquivo + tela |
| `LogModules` | `*` | tudo |

Sem isso, "reiniciou e voltou pro Windows" é indistinguível de "kernel panic" e você fica às cegas.
Build RELEASE **não grava log nenhum**.

## NVRAM

Se você mudar `boot-args` no `config.plist` e o valor antigo voltar, é o NVRAM guardando o
anterior. Duas formas de resolver:

- `NVRAM > Delete` com a entrada `boot-args` (o OpenCore apaga o valor gravado antes de gravar o novo);
- ou, no menu do OpenCore, usar a entrada **Reset NVRAM** (o `ResetNvramEntry.efi` já está nos Drivers).

Reset NVRAM **não** apaga o Windows, mas apaga a ordem de boot da BIOS: você vai precisar escolher o
disco de novo com `F8`/`F11`.
