# Civ 5: Dünya 2026

2026 sonunun gerçek dünyası: Atlantik'ten Orta Asya'ya gerçek sınırlar, gerçek yerlerinde şehirler, dünya harikaları ve eserler, gerçek adlarıyla silahlar. Bir tur bir ay, oyun Ocak 2027'de başlar, bitiş tarihi ve zafer koşulu yoktur. Tek kişilik de iki kişilik de aynı kurulumla oynanır.

Gerekenler: Steam'den Civilization V, Gods & Kings ve Brave New World. Başka mod gerekmez, mod menüsü kullanılmaz.

## Kurulum

Oyunu kapat ve **KUR.cmd** dosyasına çift tıkla. Aynı işi PowerShell'den yapmak istersen:

    powershell -ExecutionPolicy Bypass -File araclar\kur.ps1

Zip'ten kuruyorsan önce zip'i bir klasöre çıkar, içinden çalıştırma. Windows "bilinmeyen yayımcı" uyarısı verirse Ek bilgi, Yine de çalıştır de.

Sonunda bir **EŞİTLİK KODU** yazar. İki kişi oynayacaksanız ikinizde de aynı kod çıkmalı. Farklıysa üstteki üç satırdan hangisi farklıysa sorun oradadır (oyun sürümü, DLC listesi, paket).

İlk açılış normalden uzun sürer, çünkü oyun veri önbelleğini yeniden kurar.

Paketi yenilediysen yeni oyun aç: eski sürümde başlamış bir kayıt yeni sürümle sürdürülemez, çünkü harita ve birlik listesi değişti. İki bilgisayara da aynı zip kurulmalı.

## Tek kişilik

Ana menüdeki **World 2026** panelinden **Single Player**, ülkeni ve zorluğu seç, **Begin**. Dünyanın kurulması bir dakikayı bulabilir.

## İki kişilik

1. Kuran kişi **Two Players** der, önce kendi ülkesini, sonra arkadaşınınkini seçer, **Host Online** (aynı evdeyseniz **Host on LAN**) ile odayı açar. Ülkeler ve yerler hazır gelir: kuran 1. sırada, arkadaş 2. sırada, kalan yirmisi yapay zekâ.
2. Arkadaşı çağırmanın en kolay yolu odadaki **Invite** düğmesi: Steam arkadaş listesi açılır. Arkadaş isterse Multiplayer, Internet (ya da Local Network) listesinden de girer; odanın adı **World 2026**.
3. İkiniz de hazır (Ready) deyince on saniyelik geri sayım başlar ve oyun açılır.
4. Arada bir State Affairs penceresinin altındaki **Sync code** değerini karşılaştırın. Aynıysa dünyalarınız aynı.

Başka gün devam etmek için: kuran kişi Multiplayer, Internet (ya da Local Network), **Load Game** ile kaydı seçer, arkadaş aynı yoldan odaya girer, ikiniz hazır deyince kaldığınız aydan sürer. Otomatik kayıtlar her ay alınır.

**Bağlantı koparsa:** Oyun kendisi bekler. Kalan tarafta "Connection lost" penceresi açılır, ay bitirme düğmesi kilitlenir. Kopan kişi oyunu açıp aynı odaya yeniden girer; yüklenmesi bitince pencere kapanır ve ay kaldığı yerden sürer. Kopan ülkenin o ayki hamlesini yapay zekâ oynar, sonraki ay yine sahibindedir. Dönmeyecekse kalan kişi **Go on without them** ile devam eder, ülkeyi yapay zekâ yönetir; arkadaş sonradan yine katılabilir.

İki kişilik oyunda Civ 5'in kendi casus birimleri kapalıdır: oyun onları kayda eksik yazıyor ve kopup dönen oyuncunun dünyası birkaç ay sonra ayrışıyordu. İstihbarat, ağlar ve darbeler bizim ekranlarda, iki modda da aynen çalışır.

## Oyunun içinde

Sağ üstteki ek bilgi menüsünde dokuz yeni ekran var, hepsi aynı pencerenin sekmeleri:

- **Politics**: meşruiyet, devlet kapasitesi, ordu sadakati, seçimler, istihbarat ağları ve darbeler. Darbe ihtimali sabit değildir, ülkenin o günkü durumundan hesaplanır.
- **Economy**: faiz, enflasyon, kur, borç, bütçe, IMF.
- **Trade Routes**: gerçek enerji, tahıl ve mal akışları, boğazlar, ambargolar.
- **Programs**: F-35 ortaklığı, KAAN, Turan.
- **Future**: 2026 sonrasının teknolojileri, kimde ne var, çip erişimi, otomasyonun götürdüğü işler, siber güç.
- **Military**: nükleer kuvvetler (kimin füzesi kime yetişiyor, gizli program, ikinci vuruş, Dead Hand), boğazlar, silah sanayisi ve yapay zekâ laboratuvarları.
- **Blocs**: NATO, Avrupa Birliği, OPEC+ ve Ukrayna savaşı.
- **Power**: devletin içindeki güç odakları, silahlı örgütler, yükselen sağ, özerklik ve büyük güçler.
- **Society**: toplumsal huzur, ekmek ve sirk, sosyal medya.

Silahlı örgütler haritada kendi adlarıyla birlik çıkarır: PKK, SDF and YPG, Islamic State, Iraqi militias, Libyan militias, Chechen underground, Baloch insurgents. Gücü 55'i geçen örgüt ayaklanabilir: Irak'ta milisler hükümeti devirir, Suriye'de bir şehir Kürdistan Bölgesi'ne geçebilir, Libya'da Doğu Libya (LNA) hükümete savaş açar ve iç savaş ateşkese kadar sürer.

Ayda bir siyasi, bir ekonomik, bir de dünya siyaseti kararı verilir (son dört ekran). Karar ay bitince işler. Üçüncü karar için en az üç şehrin olmalı.

Şehirler yıkılamaz, yalnız el değiştirir. Rastgele barbar yoktur; haritadaki silahlı isyancılar bu örgütlerindir.

İdeolojisi gerçekte belli olmayan ülkeler (Türkiye, Suriye, Irak, Libya) blok seçmeden başlar; oyun seçimi ikinci ayda sana sorar.

## Denizler ve boğazlar

Barışta savaş gemilerin başka ülkelerin sularından geçer ama orada **duramaz**. Aynı yabancı suda iki ay başı üst üste görünen gemi en yakın açık suya çıkarılır. NATO ortağının suyunda ve sınırlarını sana açan ülkede durabilirsin; Türkiye ile Yunanistan birbirine bu hakkı tanımaz. Savaşta düşman suyuna girersin. Karaya asker çıkarmak için yine savaş gerekir.

- **İstanbul Boğazı:** Montrö geçerli. Karadeniz donanmaları barışta geçer; Rusya ile Ukrayna savaşırken ikisi de geçemez. Dışarıdan gelenler ülke başına en çok 3, toplam 8 su üstü gemisiyle bir ay kalır; uçak gemisi ve denizaltı sokamaz. Oyun 2022'den beri uygulanan kuralla başlar: Ankara dışarıdan kimsenin gelmemesini ister. (Gemi sayısı oyun ölçeğidir, süre antlaşmadaki 21 gündür.)
- **Türkiye'ysen** anahtar sende: Montrö'yü harfiyen uygulayabilir, dışarıya kapatabilir ya da antlaşmayı bozup Boğaz'ı dostlara açabilir veya Rusya'ya temelli kapatabilirsin. Bozmanın bedeli Rus ambargosu, imzacılarla soğuma ve artan gerilimdir; dönmek bir yıl bekletir ve para ister. ABD ya da Rusya senden kural değişikliği isteyebilir.
- **Süveyş** 1888'den beri savaşta da barışta da herkese açık. **Danimarka boğazları** yalnız Danimarka'yla savaşana kapanır.

## Toplumsal huzur, ekmek ve sirk

Civ 5'in mutluluk sayısı duruyor, çünkü sınırsız fethi o frenliyor. Anlamı değişti: enflasyon, işsizlik, büyüme, savaş yorgunluğu ve kutuplaşma onu her ay bir puan oynatır. Ocak 2027'deki durum sıfır sayılır.

- **Ekmek:** maaş ve emekli zammı altı ay huzur verir, faturası enflasyonla gelir. Her tekrar daha az işe yarar. IMF programında zam yoktur.
- **Futbol:** Dünya Kupası, Avrupa Şampiyonası, Asya ve Afrika kupaları gerçek takvimiyle oynanır, sonuç takım gücüne ve kuraya bağlıdır. Şampiyonluk sekiz ay 4 puan. Büyük bir etkinliğe ev sahipliği de yapabilirsin; derin krizde stadyum seni ıslıklar.
- **Instagram, X, YouTube, TikTok:** açık bırakırsan oyalar ama ülkeyi böler ve Washington'ın ağları daha yavaş silinir. Yasaklarsan muhalefet büyür.

Hepsi birden en çok 4 puan eder ve kalıcı değildir.

## Şirketler

- **Silah sanayisi:** Baykar, Anduril, Helsing, Elbit ve Rafael, Shahed hattı. Sipariş üç ayda gelir (TB3, Barracuda-500, Ghost Shark, HX-2, Hermes 900, SkyStriker, Shahed-136). Satıcı musluğu kapatırsa o dronlar gücünün dörtte birini kaybeder. Kendi dron hattını kuran kimseye muhtaç kalmaz. Türkiye, ABD, Almanya, İsrail, İran ve Rusya ihracat politikasını kendisi belirler.
- **Yapay zekâ laboratuvarları:** üç öğretiden birini seçersin. *Her emir*: ordu yüzde 5 güçlü, ama savaşta makine bir gün yanlış hedefi seçer. *Sınırlı*: yüzde 5 bilim ve meşruiyet. *Piyasa*: yüzde 3 altın, daha çok iş kaybı. ABD piyasayla başlar.

Güçler, menziller, fiyatlar, işsizlik ve takım güçleri 2026 sonu verilerine yakın tahminlerdir; oyun dengesi için yuvarlandı.

## Nükleer silahlar

Civ 5'in kendi füzesi, patlaması ve çizimi aynen duruyor. Değişen menzil: füze artık her yere yetişmiyor.

| Sınıf | Örnek | Menzil |
|---|---|---|
| Kıtalararası | Minuteman III, RS-24 Yars, Trident II, M51.3 | 9.500 ile 13.000 km, neredeyse her başkent |
| Orta menzil | Jericho III, Oreshnik, Cenk, Khorramshahr 4 | 1.500 ile 5.500 km, kendi bölgesi |
| Kısa menzil | B61-12, Iskander-M, ASMPA-R | 500 ile 1.500 km, cephe silahı |

Kimde ne var:

| Ülke | Uzun | Orta | Kısa |
|---|---|---|---|
| ABD | Minuteman III, denizaltılar | yok | B61-12 |
| Rusya | RS-24 Yars, denizaltılar | Oreshnik | Iskander-M |
| İngiltere | Trident II, hepsi denizaltıda | yok | yok |
| Fransa | M51.3, denizaltıda | yok | ASMPA-R (Rafale'den) |
| İsrail | yok | Jericho III | yok |

Karadan atılan orta ve kısa menzilli füzeler gemiye ya da denizaltına yüklenemez.

- **Gizli program:** aylık parası vardır, yıllar sürer, her ay ortaya çıkma ihtimali vardır. Türkiye gibi ABD şemsiyesindeki ülke önce özerkliğini 50'ye çıkarmalı. Yakalanan programa yaptırım, kırgın hami ve sabotaj gelir. Biri bombayı yaparsa rakipleri de ister.
- **Karşılıklı yok oluş:** Nuclear ekranındaki **Balance with you** satırı söyler. ABD ile Rusya, İngiltere ve Fransa birbirini yok edebilir. ABD ile İsrail arasında denge yoktur: ABD vurabilir, Jericho Amerika'ya yetişmez.
- **Dead Hand:** başkentin ya da üç şehrin vurulursa, saldırana gerçekten yetişen füzeler (ayda en çok on ikisi) kendiliğinden gider. Yetişen füze yoksa cevap da yoktur, oyun bunu haber verir. Yanlış alarm yoktur. Yeni nükleer devlette ancak ikinci vuruş gücü (denizaltı ve silo) tamamlanınca çalışır. Daha küçük vuruşta cevabı vurulan ülke seçer: tam karşılık, ölçülü karşılık ya da susmak.

## NATO, Avrupa Birliği, OPEC+

- **NATO:** her temmuz zirve olur. Üyeler harcama artışı, Ukrayna'ya ortak silah ya da yeni üye önerebilir. Her karar oybirliği ister, tek veto yeter. Davet edilen ülkenin de istemesi gerekir. ABD dahil her üye bir yıl önceden haber verip çıkabilir. 5. madde bir sözdür: her başkent tutup tutmayacağına kendisi karar verir, ABD'de bu Washington'daki hükümete bağlıdır. Sana sorulursa iki ayın var.
- **Avrupa Birliği:** yaptırım, savunma fonu, ortak borç ve genişleme oylanır. Yaptırım ve yeni üye oybirliği, para işleri çoğunluk ister; para ve üyelikte Avrupa Parlamentosu da onay verir. Parlamento seçimi Haziran 2029'da. Üye iki yıllık süreyle Brexit gibi çıkabilir, bedeli üç yıl ticaret ve büyüme kaybıdır. AB üyesinin koyduğu ambargo artık ortak yaptırım önerisine dönüşür.
- **OPEC+:** üç ayda bir kota belirlenir, üye kotayı delebilir, Riyad kızarsa fiyat savaşı açar. Hürmüz'de savaş ya da mayın olunca petrol, navlun ve sigorta birlikte yükselir, bu da bütün dünyada enflasyona yazılır. İran boğazı mayınlayabilir, donanması olan temizleyebilir, ithalatçılar stratejik rezerv açabilir.
- **Ukrayna:** yardım artırılır, kesilir, asker gönderilir. Yardım Kiev'i ayakta tutar, Moskova ile gerginliği yükseltir. İki taraf da yorulunca savaş cephe hattında donabilir, sonra yeniden başlayabilir.

## Devletin içi

- **Güç odakları:** partiler seçim kazanır, odaklar devleti tutar. Türkiye'de milliyetçiler, İslamcılar, Kemalistler ve sermaye var. Birini desteklersin, zamanla sana bağlanır, sonra senin için ötekini tasfiye eder ya da hükümete muhtıra verir. Senin grubun en güçlü değilse dünya siyaseti kararları dörtte bir pahalıdır. En güçlü odak dış ilişkileri kendi yönüne çeker.
- **Ekrem İmamoğlu:** halk yönetimden ne kadar mutsuzsa serbest kalma ihtimali o kadar artar. Çıkınca seçimde hükümete karşı yarışır. İktidara gelirse Avrupa, piyasalar ve Soros yanındadır. Meşruiyeti düşer ve ordu sallanırsa devletin içindeki klikler ona darbe yapabilir.
- **Silahlı örgütler:** PKK, SDG, Irak milisleri, Çeçen yeraltısı, IŞİD, Beluçlar, Libya milisleri ve silahsız olarak Müslüman Kardeşler. Hizbullah ve Husiler haritada kendi topraklarıyla ayrı durur. Para, silah ve istihbarat verirsin, ne yapacaklarına kendileri karar verir. Güçlenen örgüt şehir alabilir ya da hükümeti devirebilir. Kendi topraklarındakiyle barış süreci açabilirsin.
- **Yükselen sağ:** kriz, enflasyon, göç dalgası ve komşudaki başarı aşırı sağı büyütür, iktidar yıpratır. İktidara gelince ülkenin kime güvendiği değişir. Dışarıdan para verilebilir, yakalanırsa ters teper.
- **Özerklik:** kendi silahını, kendi politikanı artırırsın, haminin sabrı azalır. Sabır biterse CAATSA yaptırımı gelir. Çin'den borç ve silah alınabilir, borç büyürse limanların geliri oraya akar.
- **Palantir:** ABD'nin birlikleri yüzde 10 daha iyi savaşır, bir kare daha uzağı görür, ağları daha çok bulur. İngiltere ve İsrail de kullanır; Washington isterse keser.
- **Pasifik ve Tayvan:** ABD filosunu çekerse para ve boş el kazanır, Tayvan riski artar. Kriz çıkarsa bir yıl ileri çip gelmez, dünya yavaşlar.

Arada dünya olayları da olur: petrol tesisine saldırı, kötü hasat, göç dalgası, deprem, suikast, liderin ölümü, siber saldırı, banka krizi, genel grev, yangın ve sel.

## George Soros

Ekonomisi zayıflayan ülkenin parasına George Soros saldırabilir. Oyunun baktığı zaaflar: eriyen rezerv, tutulamayacak bir sabit kur, enflasyonun altında kalan faiz, yüksek enflasyon, ağır borç, düşük meşruiyet. Aynı anda tek ülkeye saldırır; ekonomisi sağlam ülkeye saldırmaz.

1. **Saldırı (3 ay):** kur baskısı artar, rezerv erir. Kurtulmak için faizi artır, rezervi topla, kuru serbest bırak ya da sermaye kontrolü koy. Kırılganlık 22 puanın altına inerse zararına çekilir ve meşruiyetin artar.
2. **Şartlar (3 ay süre):** savunamazsan para teklif eder. Karşılığında 18 ay boyunca dalgalı kur, kemer sıkma, serbest sermaye, bağımsız merkez bankası ve dışarıya açık kurumlar ister.
3. **Kabul:** iki aylık milli gelir kadar borç para ve rezerv gelir. Meşruiyet düşer, dış nüfuz artar; program biterse devlet kapasiten kalıcı olarak yükselir. Program sırasında faiz, kur ve bütçe kararları kilitlidir. İstersen anlaşmayı bozabilirsin, bedeli altı ay baskıdır.
4. **Red ya da cevapsız bırakma:** meşruiyetin biraz artar, baskı altı ay daha sürer.

Ekonomi sayfasında saldırı altındaki ülkenin adının yanında portresi çıkar, tıklayınca durum açılır. Yapay zeka ülkeleri de aynı kurallarla saldırıya uğrar ve kendileri karar verir. ABD (dolar), avro bölgesi, ağır yaptırım altındaki ülkeler ve çok küçük piyasalar hedef olmaz.

Portre bir basın fotoğrafından boyandı. Paket yalnız ikinizin arasında kaldığı sürece sorun olmaz; herkese açık yayımlanacaksa değiştirilmeli.

## Büyük oyuncuların farkı

| Ülke | Elindeki |
|---|---|
| ABD | 11 uçak gemisinin 6'sı (kalanı Pasifik'te, haritanın dışında), F-22 (yalnız onda, yenisi üretilemez), B-2, F-35 satışına onay ya da veto, çip ambargosu, Almanya, Polonya ve Körfez'deki birlikler, dünyanın en güçlü istihbarat ağı, Palantir |
| Rusya | Donbas cephesi, Su-57, S-400, RS-24 Yars, hipersonik silahta ve dron sürüsünde önde başlangıç, gölge filo; karşılığında yaptırım ve kesik çip erişimi |
| İngiltere | Palantir, Queen Elizabeth ve Prince of Wales, Astute denizaltıları, Trident, F-35B, Londra'da siber komutanlık, müdahale gücünde ABD ile Rusya'nın hemen ardı |
| İsrail | Palantir, Iron Dome, Merkava Mk 4 Barak, F-35I Adir, Jericho III, İran'da ve Suriye'de köklü ağlar, Tel Aviv'de siber komutanlık |
| Türkiye | Çorum savunma sanayisi, 2028 sonunda KAAN, otonom uçakta önde başlangıç, boğazlar, F-35'e dönüş yolu, Turan |

## Bilim ağacının devamı

Ağacın sonuna on iki teknoloji eklendi: ileri çipler, endüstriyel otomasyon, hipersonik silahlar, büyük ölçekli yapay zekâ, küçük modüler reaktör, lazer silahları, dron sürüleri, kuantum bilgisayar, otonom savaş uçağı, füzyon, savaş robotları ve en sonda AGI. Bunlarla gelenler:

| Teknoloji | Ne kurdurur |
|---|---|
| Internet (oyunda zaten var) | Cyber Command |
| İleri çipler | National Chip Foundry |
| Endüstriyel otomasyon | Automated Factory |
| Hipersonik silahlar | Hipersonik füze (Kinzhal, Dark Eagle, Tayfun Block 4, Fattah-2) |
| Yapay zekâ | AI Data Centre |
| Küçük modüler reaktör | Modular Reactor (uranyum ister) |
| Lazer silahları | Laser Air Defence (Gökberk, Iron Beam, DragonFire, Peresvet) |
| Dron sürüleri | Drone Swarm |
| Kuantum bilgisayar | Quantum Codebreaking Centre |
| Otonom savaş uçağı | Kızılelma, YFQ-42A, S-70 Okhotnik, diğerlerinde Loyal Wingman |
| Füzyon | Fusion Power Plant |
| Savaş robotları | Combat Robots |
| AGI | AGI Complex |

Oyuna önde başlayanlar: ABD ileri çiplerde, Rusya hipersonik silahlarda ve dron sürülerinde, Ukrayna dron sürülerinde, Türkiye otonom savaş uçağında.

- **Çip bağımlılığı**: ABD ambargosu altındaki ya da ABD ile savaşan ülke yapay zekâ, kuantum, otonom uçak, robot ve AGI araştırmalarının yarısını kaybeder. Kendi çip fabrikasını kurunca bu biter.
- **Otomasyon**: her otomatik fabrika üretimi artırır ama işsizlik doğurur, işsizlik hükümetin meşruiyetini aşındırır. Gevşek bütçe yarayı daha hızlı sarar.
- **Siber güç**: dışarıdaki ağların daha hızlı büyür, içerideki yabancı ağlar daha sık yakalanır.
- **AGI**: ilk kuran büyük üstünlük kazanır, diğerlerinde kriz artar.

Oyunun dev robotu ve uzay askeri kapalıdır.

## Sorun olursa

Tur tur döküm:

    powershell -ExecutionPolicy Bypass -File araclar\uyum_raporu.ps1

Arkadaşının dosyasıyla karşılaştırmak için sonuna `-Diger dosya_yolu` ekle.

## Kaldırma

**KALDIR.cmd** dosyasına çift tıkla ya da:

    powershell -ExecutionPolicy Bypass -File araclar\kaldir.ps1

Kurulum `Assets\DLC\Dunya2026` klasörünü ve `Assets\Maps` içine iki harita dosyası (`Dunya_2026.Civ5Map`, `Dunya_2026_Iki.Civ5Map`) ekler, oyunun kendi dosyalarını değiştirmez. Normal Civ 5 oyunu oynamadan önce kaldırmak en temizidir. Paketle açılmış kayıtlar paket kaldırılınca açılmaz.
