# Dünya 2026 paketini kaldırır ve oyunu eski haline döndürür.
param([string]$OyunKlasoru, [string]$BelgeKlasoru)
. "$PSScriptRoot\ortak.ps1"
Assert-OyunKapali
$oyun = Find-OyunKlasoru $OyunKlasoru
$hedef = Join-Path $oyun "Assets\DLC\$PaketAdi"
if (Test-Path -LiteralPath $hedef) {
    Assert-BizimPaket $hedef
    Remove-Item -LiteralPath $hedef -Recurse -Force -Confirm:$false
    foreach ($h in 'Dunya_2026.Civ5Map', 'Dunya_2026_Iki.Civ5Map') {
        $harita = Join-Path $oyun "Assets\Maps\$h"
        if (Test-Path -LiteralPath $harita) { Remove-Item -LiteralPath $harita -Force -Confirm:$false }
    }
    # Bizim paketle üretilmiş önbelleği at, varsa ilk kurulumdan önceki temiz halini geri koy.
    $onbellek = Get-Onbellek $BelgeKlasoru
    foreach ($ad in @($OnbellekDosyalari) + 'Localization-Dunya 2026.db') {
        $d = Join-Path $onbellek $ad
        if (Test-Path -LiteralPath $d) { Remove-Item -LiteralPath $d -Force -Confirm:$false }
        if (Test-Path -LiteralPath "$d.d26yedek") { Move-Item -LiteralPath "$d.d26yedek" -Destination $d }
    }
    Write-Host "Kaldırıldı: $hedef"
} else { Write-Host 'Paket zaten kurulu değil.' }
