param(
    [string]$Efi = 'E:\EFI',
    [string]$OcValidate = '.\ocvalidate.exe'
)

# Valida uma EFI antes de bootar:
#   1. roda ocvalidate na config.plist (use a MESMA versao do OpenCore)
#   2. confere se todo caminho citado no config existe no disco
# Uso: .\verificar-efi.ps1 -Efi E:\EFI -OcValidate C:\OpenCorePkg\Utilities\ocvalidate\ocvalidate.exe

$ErrorActionPreference = 'Stop'
$config = Join-Path $Efi 'OC\config.plist'

if (-not (Test-Path $config)) { Write-Host "ERRO: $config nao existe."; exit 1 }
if (-not (Test-Path $OcValidate)) { Write-Host "ERRO: ocvalidate nao encontrado em $OcValidate"; exit 1 }

Write-Host "== ocvalidate =="
& $OcValidate $config
$ocExit = $LASTEXITCODE

Write-Host "`n== arquivos referenciados no config =="
$xml = [xml](Get-Content $config -Raw)
$oc = Join-Path $Efi 'OC'
$faltando = 0
$total = 0

function PegarCaminhos([string]$secao, [string]$chaveAdd, [string]$chaveCaminho) {
    $xp = "/plist/dict/key[text()='$secao']/following-sibling::dict[1]" +
          "/key[text()='$chaveAdd']/following-sibling::array[1]" +
          "/dict/key[text()='$chaveCaminho']/following-sibling::string[1]"
    foreach ($n in $xml.SelectNodes($xp)) { $n.InnerText }
}

function Checar($lista, [string]$sub, [string]$rotulo) {
    foreach ($p in $lista) {
        if ([string]::IsNullOrWhiteSpace($p)) { continue }
        $script:total++
        $alvo = Join-Path (Join-Path $oc $sub) $p
        if (Test-Path -LiteralPath $alvo) { Write-Host ("  ok     [{0}] {1}" -f $rotulo, $p) }
        else { $script:faltando++; Write-Host ("  FALTA  [{0}] {1}" -f $rotulo, $p) -ForegroundColor Red }
    }
}

Checar (PegarCaminhos 'ACPI'   'Add' 'Path')       'ACPI'    'ACPI'
Checar (PegarCaminhos 'Kernel' 'Add' 'BundlePath') 'Kexts'   'KEXT'
Checar (PegarCaminhos 'UEFI'   'Drivers' 'Path')   'Drivers' 'DRIVER'
Checar (PegarCaminhos 'Misc'   'Tools'   'Path')   'Tools'   'TOOL'

Write-Host ""
Write-Host ("Conferidos: {0}   Faltando: {1}" -f $total, $faltando)
if ($total -eq 0) { Write-Host "ATENCAO: nenhum caminho lido do config - o script nao conferiu nada."; exit 3 }
if ($faltando -gt 0) { exit 2 }
if ($ocExit -ne 0) { Write-Host "ocvalidate reprovou a config."; exit $ocExit }
Write-Host "EFI consistente."
