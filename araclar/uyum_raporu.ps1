# Oyundan sonra: tur tur uyum kodlarını tek yazı dosyasına çıkarır; -Diger ile arkadaşınkiyle karşılaştırır.
param([string]$BelgeKlasoru, [string]$Cikti, [string]$Diger)
. "$PSScriptRoot\ortak.ps1"
if (-not $BelgeKlasoru) { $BelgeKlasoru = Join-Path ([Environment]::GetFolderPath('MyDocuments')) "My Games\Sid Meier's Civilization 5" }
if (-not $Cikti) { $Cikti = Join-Path $ProjeKoku 'uyum_raporu.txt' }
$db = Join-Path $BelgeKlasoru 'ModUserData\Dunya2026-1.db'
if (-not (Test-Path -LiteralPath $db)) { throw "Oyun kaydı bulunamadı: $db" }
$akis = [IO.File]::Open($db, 'Open', 'Read', 'ReadWrite')
try { $tampon = New-Object byte[] $akis.Length; [void]$akis.Read($tampon, 0, $tampon.Length) } finally { $akis.Dispose() }
$metin = [Text.Encoding]::GetEncoding(28591).GetString($tampon)
$kayit = [Collections.Generic.SortedDictionary[string, string]]::new([StringComparer]::Ordinal)
foreach ($m in [regex]::Matches($metin, 'D26\|(G\d{5})\|(T\d{4})\|([0-9A-F]{4})\|ad=\d+\|top=\d+\|[a-z ]+')) {
    $kayit[$m.Groups[1].Value + ' ' + $m.Groups[2].Value] = $m.Groups[3].Value
}
[IO.File]::WriteAllLines($Cikti, [string[]]@($kayit.GetEnumerator() | ForEach-Object { $_.Key + ' ' + $_.Value }))
Write-Host "$($kayit.Count) tur yazıldı: $Cikti"
if ($Diger) {
    $ayni = 0; $ilk = $null
    foreach ($s in [IO.File]::ReadAllLines($Diger)) {
        $p = $s.Split(' ')
        if ($p.Count -ne 3) { continue }
        $a = $p[0] + ' ' + $p[1]
        if ($kayit.ContainsKey($a)) {
            if ($kayit[$a] -ceq $p[2]) { $ayni++ } elseif (-not $ilk) { $ilk = $a }
        }
    }
    if ($ilk) { Write-Host "KOPMA: ilk farklı tur $ilk (o ana kadar ve sonrasında aynı olan tur sayısı: $ayni)" }
    elseif ($ayni -eq 0) { Write-Host 'Ortak tur yok: iki rapor aynı oyuna ait değil.' }
    else { Write-Host "TAMAM: $ayni ortak turun hepsinde kodlar aynı." }
}
