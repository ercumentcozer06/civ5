# Ortak yardımcılar: oyun klasörünü bul, oyun açık mı bak.
$ErrorActionPreference = 'Stop'
$PaketAdi = 'Dunya2026'
$PaketKimligi = '{D26A7C14-5E0B-4B7E-9A63-2F1C8E4D2026}'
$ProjeKoku = Split-Path -Parent $PSScriptRoot

function Find-OyunKlasoru([string]$Verilen) {
    $adaylar = @()
    if ($Verilen) { $adaylar += $Verilen }
    else {
        $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath
        if ($steam) {
            $steam = $steam.Replace('/', '\')
            $kitapliklar = @($steam)
            $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
            if (Test-Path -LiteralPath $vdf) {
                foreach ($m in [regex]::Matches([IO.File]::ReadAllText($vdf), '"path"\s+"([^"]+)"')) {
                    $kitapliklar += $m.Groups[1].Value.Replace('\\', '\')
                }
            }
            foreach ($k in $kitapliklar) { $adaylar += (Join-Path $k "steamapps\common\Sid Meier's Civilization V") }
        }
    }
    foreach ($a in $adaylar) {
        if (Test-Path -LiteralPath (Join-Path $a 'Assets\DLC\Expansion2\Expansion2.Civ5Pkg')) { return $a }
    }
    throw "Civilization V (Brave New World ile) bulunamadı. Klasörü -OyunKlasoru ile ver."
}

function Assert-OyunKapali {
    if (Get-Process -Name 'CivilizationV*' -ErrorAction SilentlyContinue) { throw 'Civilization V açık. Önce oyunu kapat.' }
}

function Assert-BizimPaket([string]$Klasor) {
    # Yalnız bizim paketimizi değiştir ya da sil.
    $pkg = Join-Path $Klasor "$PaketAdi.Civ5Pkg"
    if (-not (Test-Path -LiteralPath $pkg) -or -not [IO.File]::ReadAllText($pkg).Contains($PaketKimligi)) {
        throw "$Klasor bizim paketimiz gibi görünmüyor, dokunmadım."
    }
}

# Oyunun kendiliğinden yeniden ürettiği önbellek dosyaları.
$OnbellekDosyalari = 'Civ5CoreDatabase.db', 'Civ5DebugDatabase.db', 'Localization-Merged.db', 'Localization-Expansion - Brave New World.db'

function Get-Onbellek([string]$BelgeKlasoru) {
    if (-not $BelgeKlasoru) { $BelgeKlasoru = Join-Path ([Environment]::GetFolderPath('MyDocuments')) "My Games\Sid Meier's Civilization 5" }
    Join-Path $BelgeKlasoru 'cache'
}

function Get-Ozet([string]$Dosya) { (Get-FileHash -LiteralPath $Dosya -Algorithm SHA256).Hash }

function Get-YaziOzeti([string]$Yazi) {
    $sha = [Security.Cryptography.SHA256]::Create()
    ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($Yazi)))).Replace('-', '')
}
