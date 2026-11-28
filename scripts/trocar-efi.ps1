param(
    [string]$Raiz = 'E:\',
    [Parameter(Mandatory = $true)]
    [string]$Para,
    [switch]$Listar
)

# Troca a EFI ativa no pendrive renomeando pastas. Nao apaga nada.
# Uso:
#   .\trocar-efi.ps1 -Listar
#   .\trocar-efi.ps1 -Raiz E:\ -Para tahoe
#   .\trocar-efi.ps1 -Raiz E:\ -Para sequoia

$ErrorActionPreference = 'Stop'

if (-not (Test-Path $Raiz)) { Write-Host "ERRO: $Raiz nao existe."; exit 1 }

$marker     = Join-Path $Raiz 'EFI-ATIVA.txt'
$pastaAtiva = Join-Path $Raiz 'EFI'
$alvo       = Join-Path $Raiz ('EFI-' + $Para.ToUpper().Trim())

if ($Listar) {
    Write-Host "Pasta ativa : $(if (Test-Path $pastaAtiva) {'EFI (existe)'} else {'EFI (nao existe)'})"
    Write-Host "Marcador    : $(if (Test-Path $marker) {(Get-Content $marker -Raw).Trim()} else {'(sem marcador)'})"
    Write-Host "Variantes   :"
    Get-ChildItem $Raiz -Directory | Where-Object { $_.Name -like 'EFI-*' } | ForEach-Object { Write-Host ("  - " + $_.Name) }
    exit 0
}

if (-not (Test-Path $alvo)) { Write-Host "ERRO: nao existe a pasta $alvo"; exit 1 }

$atual = ''
if (Test-Path $marker) { $atual = (Get-Content $marker -Raw).Trim().ToLower() }
if ($atual -eq $Para.ToLower()) { Write-Host "Nada a fazer: '$Para' ja esta ativa."; exit 0 }

if ($atual -ne '') {
    $destino = Join-Path $Raiz ('EFI-' + $atual.ToUpper())
    if (Test-Path $destino) { Write-Host "ERRO: $destino ja existe. Nao mexo em nada."; exit 1 }
    Rename-Item -LiteralPath $pastaAtiva -NewName (Split-Path $destino -Leaf)
}

Rename-Item -LiteralPath $alvo -NewName 'EFI'
Set-Content -LiteralPath $marker -Value $Para.ToLower() -NoNewline

Write-Host "OK: EFI '$Para' ativa. Reinicie e escolha o pendrive no firmware."
