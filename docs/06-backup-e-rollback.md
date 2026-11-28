# Backup, troca de EFI e rollback

Backup que nunca foi restaurado não é backup. O que está aqui é o procedimento que foi usado de
verdade nesta máquina — com hash antes e depois de cada cópia.

## 1. Backup antes de mexer em qualquer coisa

```powershell
# zip da ESP inteira (Windows não monta ESP por letra: use mountvol ou o script abaixo)
$zip = "D:\backup\EFI-$(Get-Date -Format yyyyMMdd-HHmm).zip"
Compress-Archive -Path 'E:\EFI' -DestinationPath $zip
# confira a integridade
python -c "import zipfile,sys; z=zipfile.ZipFile(sys.argv[1]); print(len(z.namelist()), z.testzip())" $zip
```

Guarde cópias em **dois lugares**: no pendrive e fora do PC (nuvem/repo). Um zip numa pasta do
mesmo disco não protege de nada.

## 2. Várias EFIs no mesmo pendrive

O jeito mais seguro de testar: manter na raiz do pendrive uma pasta por configuração e só uma
chamada `EFI`.

```text
E:\
├── EFI                 <- a que vai bootar (o firmware procura exatamente esta)
├── EFI-SEQUOIA         <- a que boota hoje
├── EFI-TAHOE           <- a nova, ainda não testada
└── EFI-ATIVA.txt       <- texto dizendo qual é qual
```

[`scripts/trocar-efi.ps1`](../scripts/trocar-efi.ps1) faz a troca renomeando pastas, sem apagar
nada, e aborta se o destino já existir:

```powershell
powershell -ExecutionPolicy Bypass -File trocar-efi.ps1 -Raiz E:\ -Para tahoe
```

## 3. Validação antes de bootar

Sempre passe o `ocvalidate` da **mesma versão** do OpenCore usado:

```powershell
.\ocvalidate.exe E:\EFI\OC\config.plist
# esperado: "No issues found."
```

`scripts/verificar-efi.ps1` faz isso e ainda confere se todo `Path` citado no config existe no disco
(ACPI, kexts, drivers, tools) — foi assim que se descobriu que faltava `UTBMap.kext`.

## 4. Rollback

1. Pendrive na mão com a EFI antiga (pasta `EFI-<antiga>`).
2. `trocar-efi.ps1 -Para <antiga>` ou renomeie na mão: `EFI` → `EFI-NOVA`, `EFI-ANTIGA` → `EFI`.
3. Boote de novo. Se a máquina não mostrar o menu do OpenCore, o problema é firmware: `F8` e
   escolher o pendrive.

## 5. ESP interna do SSD (quando o sistema precisa subir sem pendrive)

A ESP não tem letra. Monte com `diskpart` **em um PowerShell elevado**:

```powershell
diskpart
list disk
select disk 0
list partition
select partition 1        # a de ~200 MB, tipo "Sistema"
assign letter=S
exit
# copie EFI\BOOT e EFI\OC para S:\EFI, confira com hash, e desmonte
diskpart
select disk 0
select partition 1
remove letter=S
```

Motivo para fazer isso só depois que o pendrive já boota estável: você perde a rede de segurança se
a cópia na ESP interna sair errada.

## 6. Sair do build DEBUG

Quando o sistema estiver estável, troque os binários do OpenCore 1.0.8 DEBUG pelos RELEASE (mesma
versão, muda só o log):

```text
BOOT/BOOTx64.EFI, OC/OpenCore.efi, OC/Drivers/*.efi, OC/Tools/*.efi
```

Do pacote oficial do OpenCorePkg 1.0.8. Depois: `ocvalidate` de novo e `boot-args` sem `-v
keepsyms=1 debug=0x100`.
