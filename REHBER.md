# Kıvılcım eklentileri: yazar ve katkı rehberi (motor API 1)

*English: [GUIDE.md](GUIDE.md)*

Bu depo, [Kıvılcım / Sırça](https://github.com/icanverse/CudaVisionEngine) görüntü düzenleyicisinin
eklentilerini toplar. Rehber iki şeyi anlatır: bir eklentinin nasıl yazılıp denendiği ve bu depoya
nasıl gönderildiği.

## İçindekiler

1. [Eklenti nedir](#eklenti-nedir)
2. [Depo yapısı](#depo-yapısı)
3. [Hızlı başlangıç](#hızlı-başlangıç)
4. [Kademeler](#kademeler)
5. [Manifest](#manifest)
6. [Ayar ve CUDA çekirdeği (KADEME cekirdek)](#ayar-ve-cuda-çekirdeği-kademe-cekirdek)
7. [İçerik paketi (KADEME icerik)](#içerik-paketi-kademe-icerik)
8. [Betik eklentisi (KADEME betik)](#betik-eklentisi-kademe-betik)
9. [Deneme](#deneme)
10. [Paket özeti ve satır sonları](#paket-özeti-ve-satır-sonları)
11. [Depoya gönderme](#depoya-gönderme)
12. [Keşfet ve yayımlama](#keşfet-ve-yayımlama)
13. [Sürümler ve uyumluluk](#sürümler-ve-uyumluluk)
14. [Lisans](#lisans)
15. [Yakında](#yakında)

## Eklenti nedir

Bir eklenti, içinde `eklenti.kvlcm-eklenti` manifesti bulunan bir klasördür. Sırça açılışta iki
yerden yükler:

- Programla gelen: `<program>/resources/eklentiler/<klasör>/`
- Kullanıcının kurduğu: `%APPDATA%/Sirca/eklentiler/<klasör>/` (Linux: `~/.config/sirca/eklentiler/`)

`KIVILCIM_EKLENTILER` ortam değişkeni kullanıcı klasörünü değiştirir. Geliştirirken eklentiyi
kurmadan denemek için bunu kullanın.

Hatalı bir eklenti uygulamayı çökertmez. Eklenti "hatalı" işaretlenir ve nedeni günlüğe yazılır.

## Depo yapısı

```text
eklentiler/<kimlik>/        yayımlanan eklentiler; klasör adı manifestteki KIMLIK ile aynı
sablonlar/com.ornek.sablon/     çekirdek eklentisi şablonu (iki CUDA ayarı)
sablonlar/com.ornek.onayarlar/  içerik paketi şablonu (iki ön ayar)
sablonlar/com.ornek.betik/      betik eklentisi şablonu (menü, alt bar, panel, sayfa arası, dışa aktarma)
REHBER.md / GUIDE.md        bu rehber
```

## Hızlı başlangıç

1. Uygun şablonu `eklentiler/` altına kopyalayın.
   - CUDA ile yeni bir ayar: `sablonlar/com.ornek.sablon`
   - Yalnızca ön ayar: `sablonlar/com.ornek.onayarlar`
   - Menü, panel ya da belge işlemi: `sablonlar/com.ornek.betik`
2. Klasörü ve manifestteki `KIMLIK`'i kendi kimliğinizle değiştirin, ör. `io.github.kullanici.efekt`.
   Kimlik ters alan adı biçimindedir: küçük harf, rakam, `_` ve `.`, en az iki parça.
   `kivilcim.` ön eki Kıvılcım'ın kendi eklentilerine ayrılmıştır.
3. `AD`, `ACIKLAMA`, `YAYINCI` satırlarını doldurun.
4. [Deneme](#deneme) bölümündeki gibi deneyin.
5. [Depoya gönderme](#depoya-gönderme) bölümündeki gibi gönderin.

## Kademeler

| KADEME | Ne getirir | Kod çalıştırır mı |
| --- | --- | --- |
| `icerik` | ön ayar, LUT, betik, materyal, fırça ucu | Hayır |
| `cekirdek` | CUDA çekirdeğiyle yeni ayar ya da sayfa geçişi (`ARKA_UC cuda` gerekir) | Yalnızca ekran kartında, verilen görüntü üzerinde |
| `betik` | Arayüz öğeleri (menü, alt bar, panel, sayfa arası, dışa aktarma) ve belge işlemleri | Evet, Kıvılcım betik dilinde ve sınırlı: ağ yok; yalnızca açık belge, kendi klasörü ve kullanıcının seçtiği dosyalar |
| `yerel` | DLL | Bu sürümde desteklenmiyor |

Bu depo `icerik`, `cekirdek` ve `betik` kademelerini kabul eder.

## Manifest

Satır tabanlı .kvlcm biçimindedir:

- Her satırın ilk sözcüğü komut kelimesidir.
- Boşluk içeren değerler "çift tırnak" içine yazılır.
- `#` ile başlayan kısım yorumdur.
- Ad ve açıklamalarda önce Türkçe, sonra İngilizce metin gelir. İngilizce isteğe bağlıdır ama bu
  depoda beklenir.

```text
KVLCM_EKLENTI 1
KIMLIK com.ornek.film             # ters alan adı: küçük harf, rakam, _ ve .
AD "Film efektleri" "Film effects"
ACIKLAMA "Türkçe açıklama" "English description"
SURUM 1.0.0
MOTOR_API 1
KADEME cekirdek                   # icerik | cekirdek | betik
ARKA_UC cuda                      # cekirdek kademesinde gerekli
YAYINCI "Örnek"
OZET <sha256>                     # isteğe bağlı paket özeti
IKON ikonlar/film.png             # isteğe bağlı eklenti ikonu
LISANS MIT                        # isteğe bağlı SPDX lisans kimliği
```

| Alan | Zorunlu | Açıklama |
| --- | --- | --- |
| `KVLCM_EKLENTI 1` | Evet | İlk satır, biçim sürümü |
| `KIMLIK` | Evet | Eklentinin kalıcı kimliği; yayımlandıktan sonra değişmez |
| `AD` | Evet | Arayüzde görünen ad |
| `ACIKLAMA` | Hayır | Eklenti listesinde görünen açıklama |
| `SURUM` | Evet | `1`, `1.2` ya da `1.2.3` |
| `MOTOR_API` | Evet | Eklentinin yazıldığı motor API sürümü (şimdilik `1`) |
| `KADEME` | Evet | `icerik`, `cekirdek` ya da `betik` |
| `ARKA_UC` | cekirdek'te | `cuda` |
| `BETIK` | betik'te | Paket içi betik dosyası (`.kvlcm-betik`) |
| `LISANS` | Hayır | SPDX kimliği (`MIT`, `Apache-2.0` …); eklenti listesinde görünür, yoksa "belirtilmemiş" |
| `YAYINCI` | Hayır | Yazarın ya da kuruluşun adı |
| `OZET` | Hayır | Paket özeti; tutmazsa eklenti yüklenmez |
| `IKON` | Hayır | Paket içi göreli yol |

İkonun beyaz ve şeffaf arka planlı bir PNG olması gerekir (64 px önerilir), çünkü Sırça ikonu
temanın rengiyle boyar. İkon verilmezse kademeye göre varsayılan ikon kullanılır.

Paket içindeki tüm yollar göreli olmalıdır: mutlak yol ve `..` kabul edilmez.

### Uygulama özelliği (OZELLIK)

```text
OZELLIK sunum
```

Uygulamada hazır duran bir araç grubunu görünür yapar; her kademede kullanılabilir. Bu sürümde tek
ad `sunum`'dur: tam ekran gösterim, müzik ve sayfa sesleri, sayfa geçişleri, Sunum ayarları.
`eklentiler/kivilcim.sunum` yalnızca bu satırdan oluşur. Bilinmeyen ad ya da aynı adın iki kez
yazılması eklentiyi "hatalı" yapar.

Eklenti kapatılınca ya da kaldırılınca araçlar gizlenir, belgelerdeki sunum verisi silinmez.
Sunum komutlarını kullanan bir betik eklentisi `OZELLIK sunum` yazarak kullanıcının ayrıca Sunum
eklentisini kurmasını gereksiz kılabilir.

## Ayar ve CUDA çekirdeği (KADEME cekirdek)

Her `AYAR` bloğu Özellikler paneline yeni bir ayar ekler:

```text
AYAR film_greni "Film greni" "Film grain"
  ACIKLAMA "Özellikler panelinde görünen açıklama" "Description"
  KAYNAK kernels/film.cu           # paket içi göreli yol
  GIRIS filmGreni                  # extern "C" __global__ çekirdeğin adı
  IKON ikonlar/gren.png            # isteğe bağlı; yoksa eklentinin ikonu
  PARAMETRE miktar "Miktar" "Amount" 0 0 1 "%.2f"   # anahtar, ad, nötr, en az, en çok, biçim
SON
```

- Ayarın tam kimliği `<eklenti kimliği>/<ayar>` biçimindedir, ör. `com.ornek.film/film_greni`.
- Proje dosyaları ayarları bu kimlik ve parametre anahtarlarıyla saklar. Yayımlandıktan sonra
  ayar kimliğini ve parametre anahtarlarını değiştirmeyin.
- En çok 16 parametre olabilir.
- Biçim dizgesi tek bir `%f` içermelidir.
- Tüm parametreler nötr değerdeyken ayar atlanır: çekirdek hiç çalışmaz.
- Kaydırıcılar parametre tanımlarından otomatik üretilir; eklenti arayüz kodu yazmaz.

### Çekirdek sözleşmesi

Derleyici `kivilcim_eklenti.cuh` başlığını kaynağın başına kendisi ekler; `#include` yazmayın.

```cpp
struct KvImage  { float* data; const float* source; int width, height, channels; };
struct KvParams { float values[16]; int count; };

extern "C" __global__ void filmGreni(KvImage image, KvParams params) {
    int x, y;
    if (!kvPixel(image, x, y)) return;          // bu iş parçacığının pikseli
    float3 c = kvLoad(image, x, y);             // kaynaktan oku (kenarda sınırlanır)
    float m = params.values[0];                 // PARAMETRE sırasıyla
    kvStore(image, x, y, make_float3(c.x + m, c.y + m, c.z + m));
}
```

Görüntü:

- Biçim float RGB'dir.
- Satır 0 alt kenardır.
- Değerler 0-1 aralığındadır ama sınırlanmaz.

Komşu pikselleri `source`'tan (ya da `kvLoad` ile) okuyun, sonucu `data`'ya yazın. `data`'dan
komşu okumayın: başka iş parçacıkları aynı anda yazıyor olabilir.

Hazır yardımcılar:

| Yardımcı | İş |
| --- | --- |
| `kvPixel(image, x, y)` | Bu iş parçacığının pikselini verir; görüntü dışındaysa `false` |
| `kvLoad(image, x, y)` | `source`'tan okur, kenarda sınırlar |
| `kvStore(image, x, y, c)` | `data`'ya yazar |
| `kvLuma(c)` | Parlaklık (Rec. 709) |
| `kvHash(x, y, tohum)` | Konuma bağlı sözde rastgele sayı (0-1) |

Kaynak ilk kullanımda NVRTC ile derlenir. Derleme hatası NVRTC günlüğüyle bildirilir.

### Sayfa geçişi (GECIS)

Çekirdek eklentisi sunumlar için sayfa geçişi de getirebilir. Geçiş, sayfa şeridinde iki sayfa
arasındaki simgeden seçilir; seçici Sunum eklentisi (`kivilcim.sunum`) kuruluyken görünür.
Programla gelen `kivilcim.gecisler` paketi de aynı sözleşmeyle yazılmıştır.

```text
GECIS perde "Perde" "Curtain"
  ACIKLAMA "Yeni sayfa ortadan açılır." "The new page opens from the center."
  KAYNAK kernels/perde.cu
  GIRIS perde                      # extern "C" __global__ çekirdeğin adı
  SURE 0.9                         # önerilen süre, saniye (0.1-10)
  PPTX split                       # isteğe bağlı PowerPoint karşılığı
  PARAMETRE yumusaklik "Yumuşaklık" "Softness" 0.05 0 0.3 "%.2f"
SON
```

| Satır | Zorunlu | Açıklama |
| --- | --- | --- |
| `KAYNAK`, `GIRIS` | Evet | `AYAR`'daki gibi |
| `SURE` | Hayır | Önerilen süre, 0.1-10 saniye; verilmezse 0.7 |
| `YONLU` | Hayır | Kullanıcı yön seçebilir (sol, sağ, yukarı, aşağı) |
| `PPTX` | Hayır | PPTX dosyasına yazılacak geçiş: `fade`, `fadeBlack`, `push`, `wipe`, `cover`, `pull`, `dissolve`, `circle`, `zoom`, `blinds`, `checker`, `split`, `wedge`, `wheel`. Verilmezse `fade` yazılır |
| `PARAMETRE` | Hayır | `AYAR`'daki gibi; nötr değer burada varsayılan değerdir |
| `ACIKLAMA`, `IKON` | Hayır | `AYAR`'daki gibi |

```cpp
extern "C" __global__ void perde(KvTransition t, KvParams params) {
    int x, y; float u, v;
    if (!kvPixel(t, x, y, u, v)) return;
    const float soft = fmaxf(params.values[0], 0.001f);
    const float edge = t.progress * (1.0f + soft);
    const float distance = fabsf(u - 0.5f) * 2.0f;                 // ortada 0, kenarlarda 1
    const float old = kvSmooth(edge - soft, edge, distance);
    kvStore(t, x, y, kvMix(kvTo(t, u, v), kvFrom(t, u, v), old));
}
```

- `t.progress` 0'dan 1'e gider. 0'da eski sayfa, 1'de yeni sayfa aynen görünmelidir.
- `t.seconds` geçişin başından beri geçen süre, `t.direction` yöndür (0 sol, 1 sağ, 2 yukarı, 3 aşağı).
- `u` soldan sağa, `v` aşağıdan yukarı 0-1 arasıdır.

| Yardımcı | İş |
| --- | --- |
| `kvPixel(t, x, y, u, v)` | Bu iş parçacığının pikseli ve normalize konumu; kare dışındaysa `false` |
| `kvFrom(t, u, v)`, `kvTo(t, u, v)` | Eski ve yeni sayfanın rengi; sayfanın dışı siyahtır |
| `kvStore(t, x, y, c)` | Kareye yazar |
| `kvDirection(t)` | Hareket yönünün birim vektörü |
| `kvMix(a, b, s)`, `kvSmooth(a, b, x)`, `kvClamp01(x)` | Karıştırma, yumuşak eşik, 0-1 sınırlama |

Başsız motor geçişi 11 kare PNG olarak yazar, uç kareleri denetler:

```powershell
$env:KIVILCIM_EKLENTILER = "<depo>\eklentiler"
KivilcimHeadless --gecis-dene eski.png yeni.png kareler com.ornek.film/perde
```

## İçerik paketi (KADEME icerik)

```text
ICERIK on_ayar sicak icerik/sicak.kvlcm-onayar "Sıcak ton" "Warm tone"
```

İçerik türleri: `on_ayar`, `lut`, `betik`, `materyal`, `firca`. Bu sürümde arayüze bağlı olan tek
tür `on_ayar`'dır (Filtreler › Ön ayarlar). Diğer türler kabul edilir ama henüz arayüzde görünmez.

Ön ayar dosyasının biçimi:

```text
KVLCM_ONAYAR 1
AD "Sıcak ton" "Warm tone"
AYAR ayar.renk_dengesi sicaklik=25 ton=4
AYAR com.ornek.film/film_greni miktar=0.3
```

Kurulu olmayan bir eklentinin ayarı ön ayarda atlanır.

Yerleşik ayarlar ve parametre anahtarları:

| Kimlik | Parametreler |
| --- | --- |
| `ayar.parlaklik_kontrast` | `parlaklik`, `kontrast` |
| `ayar.renk_dengesi` | `sicaklik`, `ton` |
| `ayar.ton_doygunluk` | `aci`, `doygunluk`, `aciklik` |
| `ayar.pozlama_gama` | `pozlama`, `gama` |
| `ayar.golge_isik` | `golge`, `isik` |
| `ayar.bulaniklik_netlik` | `bulaniklik`, `netlik` |

Güncel listeyi `KivilcimHeadless --eklentiler` verir.

## Betik eklentisi (KADEME betik)

Betik eklentisi arayüze öğe ekler ve açık belgeyle çalışır: sayfa ekler, adlandırır, taşır, dışa
aktarır. Eklenti arayüz kodu yazmaz: öğeler manifestte tanımlanır, tıklanınca betikteki bir işlem
çağrılır. Betik, Kıvılcım'ın kendi betik dilindedir.

`sablonlar/com.ornek.betik` (Bölüm yardımcısı) bütün katkı noktalarını ve iki olayı kullanır.

### Manifest ve katkı noktaları

```text
KADEME betik
BETIK betik/ana.kvlcm-betik       # betik kademesinde zorunlu
LISANS Apache-2.0                 # isteğe bağlı
```

Her katkı satırının ikinci sözcüğü öğenin eklenti içindeki kimliğidir (küçük harf, rakam, `_`).
Tam kimlik `<eklenti kimliği>/<yerel kimlik>` biçimindedir.

| Satır | Nerede görünür | İşlemin parametreleri |
| --- | --- | --- |
| `MENU <yerel> <menü> "Ad" "Name" <işlem>` | Menünün sonunda. Menü: `dosya`, `duzen`, `katmanlar`, `filtreler`, `araclar` | Yok |
| `ALT_BAR <yerel> <ikon> "İpucu" "Tooltip" <işlem>` | Alt barda düğme | Yok |
| `PANEL <yerel> "Başlık" "Title"` … `SON` | Sağ araç kutusunda düğme; denetimler Özellikler panelinde | Denetime göre (aşağıda) |
| `SAYFA_ARASI <yerel> <ikon> "Ad" "Name" <işlem>` | Sayfa şeridinde iki küçük resim arasındaki düğmenin penceresinde | 2: önceki ve sonraki sayfa |
| `DISA_AKTAR <yerel> <uzantı> "Ad" "Name" <işlem>` | Dışa aktarma penceresinde "Eklentiler" satırında biçim | 1: hedef dosya yolu |

İkon, paket içi bir `.png` (beyaz, şeffaf zemin) ya da yerleşik bir ikon adıdır: `Star`, `Info`,
`Add`, `Link`, `Play`, `Settings`, `Export`, `Grid` … Tam liste ana depoda
`kivilcim-ui/include/AssetsManager/IconManager.h` içindeki `enum class Icon`'dur. Bilinmeyen ad ve
`PANEL` düğmesi betik eklentisi simgesiyle çizilir.

Panel denetimleri; isteğe bağlı parçalar `anahtar=değer` biçimindedir:

```text
PANEL ayarlar "Bölüm yardımcısı" "Section helper"
  KAYDIRICI hatirlat "Hatırlatma" "Reminder" 10 0 30 bicim=%.0f islem=hatirlatDegisti  # varsayılan, en az, en çok
  ANAHTAR git "Eklenen sayfaya geç" "Go to the new page" 1                              # varsayılan 0 | 1
  METIN onek "Bölüm adı" "Section name" "varsayilan=Bölüm" islem=onekDegisti
  DUGME ekle "Bölüm ekle" "Add section" islem=bolumEkle                                  # islem zorunlu
SON
```

- Denetimin değeri eklenti ayarlarında anahtar adıyla saklanır ve uygulama kapanınca korunur.
  Betik `ayarOku("hatirlat")` ile okur.
- `islem=` verilmişse değer değişince işlem yeni değerle çağrılır: kaydırıcıda fare bırakılınca,
  metinde düzenleme bitince, anahtarda hemen. `DUGME` işlemi parametresiz çağırır.
- Kaydırıcı değeri `bicim`'deki ondalık sayısına yuvarlanır (`%.2f` → 2 basamak).
- Boşluk ya da Türkçe harf içeren parçayı tırnaklayın: `"varsayilan=Bölüm adı"`.

Yüklenirken manifestteki her işlemin betikte tanımlı olduğu ve parametre sayısının tuttuğu
denetlenir. Tutmazsa eklenti "hatalı" olur ve öğeleri görünmez.

### Betik dili

```text
eklenenBolum = 0                          # üst düzey satırlar yüklenince bir kez çalışır

islem bolumEkle() {
    eklenenBolum = eklenenBolum + 1       # aynı adlı üst düzey değişkeni günceller
    yeni = belge.sayfaEkle()
    yeni.adlandir(ayarOku("onek") + " " + eklenenBolum)
    eger ayarOku("git") == 1 {
        belge.git(yeni.numara())
    } degilse {
        bildir(yeni.ad() + " eklendi")
    }
}

olay sayfaEklendi(sayfa) {
    yaz("eklendi: " + sayfa.ad())         # yaz: günlüğe
}
```

- Değişken: `ad = değer`. Türler: sayı, yazı, `belge`, `sayfa`. `belge` hazır bir değişkendir.
- İşlem `islem ad(p1, p2) { … }`, olay `olay ad(…) { … }` biçimindedir; ikisi de yalnızca üst
  düzeyde tanımlanır.
- Koşul: `eger koşul { … } degilse eger koşul { … } degilse { … }`.
- İşleçler: `+ - * / %` (yazıda `+` birleştirir), `== != < > <= >=`, `ve veya degil`.
  `dogru` 1, `yanlis` 0'dır.
- `#` yorum başlatır. İngilizce anahtar kelimeler de geçerlidir: `if`, `else`, `function`, `on`,
  `and`, `or`, `not`, `true`, `false`.
- İşlemin içinde ilk kez atanan değişken yereldir. Aynı adlı üst düzey değişken varsa ona atanır.
- Resim komutları (`oku`, `kaydet`, `ayar` …) eklenti betiklerinde kullanılamaz.

Belge ve eklenti komutları:

| Komut | Döndürür | İş |
| --- | --- | --- |
| `belge.sayfaSayisi()` | sayı | Sayfa sayısı |
| `belge.etkinSayfa()` | sayfa | Ekranda açık sayfa |
| `belge.sayfa(n)` | sayfa | n. sayfa (1'den başlar) |
| `belge.sayfaEkle([gorsel])` | sayfa | Sona boş sayfa ya da görselden sayfa ekler; yalnızca sunum belgesinde |
| `belge.git(n)` | | n. sayfaya geçer |
| `belge.disaAktar(yol, [bicim])` | | `pdf`, `pptx`, `odp` tüm sayfaları; görsel biçimler (`png`, `jpg` …) etkin sayfayı yazar. Biçim verilmezse uzantıdan |
| `sayfa.ad()`, `sayfa.numara()` | yazı, sayı | Sayfanın adı ve numarası |
| `sayfa.adlandir(ad)`, `sayfa.tasi(n)` | sayfa | Yeniden adlandırır, n. sıraya taşır |
| `ayarOku(anahtar)`, `ayarYaz(anahtar, değer)` | | Eklenti ayarı (sayı ya da yazı) |
| `bildir(ileti)` | | Ekranın altında bildirim; önüne eklentinin adı eklenir |
| `dosyaSec(baslik, [uzantilar])` | yazı | Kullanıcıya dosya seçtirir (`"png,jpg"`); iptalde boş |
| `kayitYeriSec(baslik, [uzanti])` | yazı | Kaydedilecek yeri seçtirir; iptalde boş |
| `yaz(değer)` | | Günlüğe yazar |

Olaylar:

| Olay | Ne zaman |
| --- | --- |
| `olay acildi()` | Belge açılınca; eklenti yüklendiğinde belge zaten açıksa hemen |
| `olay sayfaDegisti(sayfa)` | Kullanıcı başka sayfaya geçince |
| `olay sayfaEklendi(sayfa)` | Kullanıcı sayfa ekleyince |
| `olay kaydedildi()` | Belge kaydedilince |
| `olay ayarDegisti(anahtar)` | Kullanıcı panelden bir ayarı değiştirince |
| `olay gosterimBasladi()`, `olay gosterimBitti()` | Tam ekran gösterim başlayınca, bitince |

Eklentinin kendi yaptığı değişiklik kendisine olay olarak dönmez. `gosterimBasladi` ve `gosterimBitti`
gösterimi eklenti başlatmış ya da bitirmiş olsa da gelir.

### Sunum komutları

Bu komutlar Sunum eklentisi (ya da `OZELLIK sunum` yazan başka bir eklenti) kuruluyken ve açık
belge sunumken çalışır; değilse çağrı hata verir.

```text
islem sunumuHazirla() {
    belge.muzik("ses/fon.mp3", 0.4)                 # paketteki dosya projeye kopyalanır
    belge.otomatikIlerle(8)
    belge.sayfa(1).gecis("kivilcim.gecisler/siyahtan_solma")
    belge.gosterimBaslat()
}

olay gosterimBitti() {
    bildir("Gösterim bitti")
}
```

| Komut | Döndürür | İş |
| --- | --- | --- |
| `belge.gosterimBaslat([n])` | | Tam ekran gösterimi n. sayfadan (verilmezse baştan) başlatır |
| `belge.gosterimBitir()` | | Süren gösterimi bitirir |
| `belge.gosterimde()` | sayı | Gösterim sürüyorsa 1, değilse 0 (eklentisiz de çalışır) |
| `belge.muzik(dosya, [duzey])` | | Arka plan müziği (wav, mp3, flac); düzey 0-1, varsayılan 0.6 |
| `belge.otomatikIlerle(saniye)` | | Sayfa başına süre, 1-600; 0: elle ilerler |
| `belge.slaytBoyutu(genislik, yukseklik)` | | Yeni boş sayfaların ve PPTX slaytlarının boyutu, 16-8192 piksel |
| `sayfa.gecis(kimlik, [saniye], [yon])` | sayfa | Sayfaya girerken oynayan geçiş. Süre 0.2-5; verilmezse geçişin önerdiği. Yön `sol`, `sag`, `yukari`, `asagi` |
| `sayfa.gecisKimligi()` | yazı | Sayfanın geçişi; yoksa boş (eklentisiz de çalışır) |
| `sayfa.ses(dosya, [duzey])` | sayfa | Gösterimde sayfa açılınca çalan ses; düzey varsayılan 1 |

`muzik`, `gecis` ve `ses` boş yazıyla (`""`) çağrılınca seçimi kaldırır. Ses dosyası paketin içinden
ya da kullanıcının `dosyaSec` ile seçtiği yerden gelir. `kivilcim.gecisler` paketinin geçişleri:
`solma`, `siyahtan_solma`, `itme`, `silme`, `ortme`, `yakinlasma`, `piksellesme`, `yanma`,
`sivi_cam`, `halka`, `cizgiler`, `parazit`, `isik_patlamasi`.

### Güvenlik ve sınırlar

- Ağ erişimi yoktur.
- Okuma: paket içi göreli yollar (`gorsel/kapak.png`) ve kullanıcının `dosyaSec` ya da
  `kayitYeriSec` ile seçtiği dosyalar.
- Yazma: kullanıcının `kayitYeriSec` ile seçtiği yer ve `DISA_AKTAR` işlemine verilen hedef yol
  (yalnızca o çağrı süresince). Eklenti kendi klasörüne yazamaz; kalıcı veri için `ayarYaz`
  kullanın.
- Her eklenti kendi iş parçacığında çalışır, arayüz onu beklemez. Belge değişiklikleri sıraya
  girer ve ana iş parçacığında uygulanır.
- 5 saniyede bitmeyen çağrı durdurulur; kullanıcının dosya penceresinde geçen süre sayılmaz.
  Durdurulamayan eklenti 15 saniye sonra "hatalı" işaretlenir.
- Çalışma hatası satır numarasıyla ekranın altında bildirilir.

Eklenti ayarları `%APPDATA%/Sirca/eklentiler/eklenti_ayarlari/<kimlik>.kvlcm` dosyasında durur.

## Deneme

Eklentiyi kurmadan, depodaki klasörden denemek için `KIVILCIM_EKLENTILER`'i bu deponun
`eklentiler/` klasörüne yönlendirin.

1. Manifesti doğrulayın:

   ```text
   KivilcimHeadless --eklenti-ozet eklentiler/<kimlik>
   ```

2. Yüklendiğini ve ayarlarını görün:

   ```powershell
   $env:KIVILCIM_EKLENTILER = "<depo>\eklentiler"; KivilcimHeadless --eklentiler
   ```

3. Çekirdeği bir betikle çalıştırın. `dene.kvlcm-betik`:

   ```text
   foto = oku("girdi.png")
   foto.ayar("com.ornek.sablon/keskinlik", 1.5)   # değerler PARAMETRE sırasıyla
   foto.kaydet("cikti.png")
   ```

   ```powershell
   $env:KIVILCIM_EKLENTILER = "<depo>\eklentiler"; KivilcimHeadless dene.kvlcm-betik
   ```

   Günlükte `derlendi` satırı çekirdeğin derlendiğini gösterir.

4. Arayüzde deneyin: Sırça'yı aynı ortam değişkeniyle açın. Ayarlar Filtreler › Eklentiler
   altında, ön ayarlar Filtreler › Ön ayarlar altında görünür; ayarın kaydırıcıları Özellikler
   panelindedir.

5. Betik eklentisi: başsız motor betiği çalıştırmaz, ama `--eklentiler` katkıları listeler ve
   manifesti doğrular. Betiği arayüzde, bir belge açarak deneyin. Betik belge açılınca derlenir;
   hata varsa ekranın altında ve günlükte görünür ve eklenti Eklentiler sekmesinde "hatalı" olur.

`KIVILCIM_EKLENTILER` gösterdiği klasöre eklenti durumunu ve ayarlarını da yazar
(`eklenti_durumu.kvlcm`, `eklenti_ayarlari/`). Depodaki `.gitignore` bunları dışlar.

Kurma, kapatma ve kaldırma arayüzde Eklentiler sekmesinden ya da başsız motordan yapılır:

```text
KivilcimHeadless --eklenti-kur <klasör|zip>
KivilcimHeadless --eklenti-kaldir <kimlik>
KivilcimHeadless --eklenti-kapat <kimlik>
KivilcimHeadless --eklenti-ac <kimlik>
```

## Paket özeti ve satır sonları

`KivilcimHeadless --eklenti-ozet <klasör>` manifesti doğrular ve `OZET` satırını ekrana yazar;
satırı manifeste siz eklersiniz.

- Özet, manifest dışındaki tüm dosyaların baytlarından hesaplanır.
- Özet tutmazsa eklenti yüklenmez.
- Satır sonu dönüşümü de dosyanın baytlarını değiştirir. Bu yüzden depodaki `.gitattributes`,
  `eklentiler/` altında git'in satır sonlarına dokunmasını kapatır. Bu ayarı değiştirmeyin.
- Özeti paket son haline geldikten sonra, en son adım olarak hesaplayın.

`OZET` bu depoda zorunludur: katalog yalnızca özeti tutan paketleri yayımlar.

## Depoya gönderme

1. Depoyu fork'layın (ya da yazma izniniz varsa bir dal açın).
2. Eklentinizi `eklentiler/<kimlik>/` altına koyun. Klasör adı `KIMLIK` ile aynı olmalı.
3. Kontrol listesi:
   - [ ] `--eklenti-ozet` hatasız geçiyor; manifestte `OZET` var ve tutuyor.
   - [ ] `--eklentiler` listesinde "Etkin" görünüyor.
   - [ ] Her çekirdek en az bir kez betikle çalıştırıldı ve derlendi.
   - [ ] Betik eklentisinin her katkısı arayüzde en az bir kez denendi; günlükte hata yok.
   - [ ] Ad ve açıklamalar Türkçe ve İngilizce.
   - [ ] Pakette yalnızca gereken dosyalar var: derlenmiş ikili, `.exe`, `.dll` yok.
   - [ ] Başkasının kodu ya da görseli varsa lisansı uygun ve klasörde belirtilmiş
         ([TELIF.md](TELIF.md)).
4. Pull request açın. Açıklamaya ne yaptığını, denendiği ekran kartını ve varsa önce / sonra
   görsellerini yazın.

Bir pull request'te tek eklenti olsun. Mevcut bir eklentiyi güncellerken `SURUM`'u artırın.

## Keşfet ve yayımlama

Sırça'nın Eklentiler ekranındaki **Keşfet** sekmesi, bu deponun en son GitHub Release'indeki
`katalog.kvlcm` dosyasını okur. Uygulama ağa yalnızca kullanıcı Keşfet'i açınca ve "Yenile"ye
basınca çıkar; yalnızca `https` kullanılır.

Kullanıcı "Kur"a basınca:

1. Zip indirilir ve katalogdaki `ARSIV_OZET` ile karşılaştırılır.
2. Paket açılır; kimlik, sürüm ve `OZET` katalogla karşılaştırılır.
3. Her zamanki kurma onayı görünür ("Paket özeti: Doğrulandı").

Katalogdaki sürüm kurulu olandan yeniyse düğme "Güncelle" olur; yeni sürüm yeniden başlatınca
yüklenir.

**Yayımlama** (depo yöneticileri):

```powershell
KivilcimHeadless --katalog-uret eklentiler yayin
```

Komut `eklentiler/` altındaki her paketi doğrular, `<kimlik>-<sürüm>.zip` olarak `yayin/` klasörüne
yazar ve `katalog.kvlcm` üretir. Zip'ler deterministiktir: aynı paket her seferinde aynı baytları
verir. `yayin/` içindeki dosyaların hepsini yeni bir GitHub Release'e yükleyin. Keşfet her zaman en
son Release'i okur; bu yüzden her Release bütün eklentilerin zip'lerini içermelidir. `yayin/`
`.gitignore` ile dışlanır.

**Deneme:** `KIVILCIM_KATALOG` ortam değişkeni katalog adresini ya da yerel bir dosyayı gösterir.

```powershell
KivilcimHeadless --katalog-uret eklentiler C:\yayin
$env:KIVILCIM_KATALOG = "C:\yayin\katalog.kvlcm"
KivilcimHeadless --katalog-oku              # Keşfet'in göreceği liste
KivilcimHeadless --katalog-kur <kimlik>     # Keşfet'teki "Kur" gibi
```

## Sürümler ve uyumluluk

- `SURUM` anlamsal sürümlemeye uyar: hata düzeltme üçüncü sayıyı, yeni ayar ikinci sayıyı, uyumsuz
  değişiklik birinci sayıyı artırır.
- Yayımlandıktan sonra eklenti kimliği, ayar kimlikleri ve parametre anahtarları değişmez. Eski
  projeler ayarları bu adlarla saklar.
- Bir parametreyi kaldırmak yerine yerinde bırakıp nötr değerde kullanın. Yeni parametreyi sona
  ekleyin: `values[]` sırası parametre sırasıdır.
- `MOTOR_API` motorun desteklediği aralıkta değilse eklenti yüklenmez. Motor API'si geriye uyumsuz
  değişirse bu rehber güncellenir.

Kurulu olmayan bir eklentinin ayarını kullanan proje yine açılır. Ayar katmanlar panelinde
kırmızı ikonla görünür, görüntüye etkisi olmaz, değerleri silinmez. Eklenti kurulunca yeniden
etkinleşir.

## Lisans

Deponun kendisi (rehber, şablonlar, araçlar) [Apache-2.0](LICENSE) lisanslıdır.

Her eklenti kendi lisansını seçebilir: eklenti klasörüne bir `LICENSE` dosyası koyun. Klasörde
lisans dosyası yoksa eklenti Apache-2.0 ile gönderilmiş sayılır. Ana uygulama MPL-2.0'dır; MPL
dosya bazlı olduğu için ayrı dosyalardaki eklentiler kendi lisanslarını taşıyabilir.

Manifestteki `LISANS` alanı lisansı Eklentiler sekmesinde gösterir; `LICENSE` dosyasıyla tutarlı
olsun.

Başkasına ait içerik, hak ihlali bildirimi ve kaldırma: [TELIF.md](TELIF.md).

## Yakında

Bu bölümdekiler henüz yok; plan değişebilir.

- **Konuşmacı notları:** sunumda sayfa notları, ikinci monitörde sunucu ekranı ve notların PPTX'e
  yazılması.
