# Civ 5: Dünya 2026

Civilization V için gerçek dünya senaryosu: 2026 sonunun sınırları, orduları ve ekonomisi. Tek kişilik ya da iki kişilik oynanır, ikisi için de aynı paket kurulur. Oyunun kendisi bu depoda yoktur, Steam'deki kendi kopyanın üstüne kurulur.

## Kurulum (yapay zekâ asistanı için adımlar)

Gerekenler: Windows, Steam'den **Civilization V + Gods & Kings + Brave New World**. Oyun kurulum sırasında **kapalı** olmalı.

1. Depoyu normal bir klasöre indir:

   ```powershell
   git clone https://github.com/ercumentcozer06/civ5.git "$HOME\Downloads\civ5-dunya-2026"
   ```

   Git yoksa bu sayfadaki **Code > Download ZIP** ile indirip bir klasöre çıkar.

2. O klasörün içinde kurucuyu çalıştır:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File araclar\kur.ps1
   ```

   Oyun klasörünü Steam'den kendisi bulur. Bulamazsa sonuna `-OyunKlasoru "D:\...\Sid Meier's Civilization V"` ekle.

3. Son satırdaki **EŞİTLİK KODU** değerini kullanıcıya söyle. İki oyuncuda aynı olmalı. Bu sürümün kodu: **`CD1AF2C2`**

Kod farklıysa üstündeki üç satıra bak:

| Satır | Olması gereken | Farklıysa |
|---|---|---|
| Oyun sürümü | `AA713E` | Steam'de oyunu güncelle, dosya bütünlüğünü doğrula. |
| DLC listesi | `CFFB28` | İki bilgisayarın `Assets\DLC` klasöründeki DLC'ler aynı değil. |
| Dünya 2026 paketi | `8AC83E` | Depoyu yeniden indirip 2. adımı tekrarla. |

`KUR.cmd` aynı işi çift tıklamayla yapar, ama sonunda tuş bekler; asistan 2. adımdaki komutu kullansın.

**Kurucu ne yapar:** `Assets\DLC\Dunya2026` klasörünü ve `Assets\Maps` içine iki harita dosyasını ekler, oyunun önbelleğini temizler. Oyunun kendi dosyalarını değiştirmez. Kaldırmak için: `araclar\kaldir.ps1`.

**Güncelleme:** klasörde `git pull`, sonra 2. adım. Paket yenilenince yeni oyun açılır, eski kayıtlar sürdürülemez.

## Oynama

Oyunu Steam'den **DirectX 11** seçeneğiyle aç (denemeler onunla yapıldı). Ana menüdeki **World 2026** panelinden **Single Player** ya da **Two Players**. İki kişilikte bir kişi odayı kurar, öbürünü **Invite** ile çağırır. Bütün kurallar [OKUBENI.md](OKUBENI.md) içinde.
