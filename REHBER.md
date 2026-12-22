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
8. [Deneme](#deneme)
9. [Paket özeti ve satır sonları](#paket-özeti-ve-satır-sonları)
10. [Depoya gönderme](#depoya-gönderme)
11. [Sürümler ve uyumluluk](#sürümler-ve-uyumluluk)
12. [Lisans](#lisans)
13. [Yakında](#yakında)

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
REHBER.md / GUIDE.md        bu rehber
```

## Hızlı başlangıç

1. Uygun şablonu `eklentiler/` altına kopyalayın.
   - CUDA ile yeni bir ayar: `sablonlar/com.ornek.sablon`
   - Yalnızca ön ayar: `sablonlar/com.ornek.onayarlar`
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
| `cekirdek` | CUDA çekirdeğiyle yeni ayar (`ARKA_UC cuda` gerekir) | Yalnızca ekran kartında, verilen görüntü üzerinde |
| `yerel` | DLL | Bu sürümde desteklenmiyor |

Bu depo şimdilik yalnızca `icerik` ve `cekirdek` kademelerini kabul eder.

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
KADEME cekirdek                   # icerik | cekirdek
ARKA_UC cuda                      # cekirdek kademesinde gerekli
YAYINCI "Örnek"
OZET <sha256>                     # isteğe bağlı paket özeti
IKON ikonlar/film.png             # isteğe bağlı eklenti ikonu
```

| Alan | Zorunlu | Açıklama |
| --- | --- | --- |
| `KVLCM_EKLENTI 1` | Evet | İlk satır, biçim sürümü |
| `KIMLIK` | Evet | Eklentinin kalıcı kimliği; yayımlandıktan sonra değişmez |
| `AD` | Evet | Arayüzde görünen ad |
| `ACIKLAMA` | Hayır | Eklenti listesinde görünen açıklama |
| `SURUM` | Evet | `1`, `1.2` ya da `1.2.3` |
| `MOTOR_API` | Evet | Eklentinin yazıldığı motor API sürümü (şimdilik `1`) |
| `KADEME` | Evet | `icerik` ya da `cekirdek` |
| `ARKA_UC` | cekirdek'te | `cuda` |
| `YAYINCI` | Hayır | Yazarın ya da kuruluşun adı |
| `OZET` | Hayır | Paket özeti; tutmazsa eklenti yüklenmez |
| `IKON` | Hayır | Paket içi göreli yol |

İkonun beyaz ve şeffaf arka planlı bir PNG olması gerekir (64 px önerilir), çünkü Sırça ikonu
temanın rengiyle boyar. İkon verilmezse kademeye göre varsayılan ikon kullanılır.

Paket içindeki tüm yollar göreli olmalıdır: mutlak yol ve `..` kabul edilmez.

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

Kurma, kapatma ve kaldırma arayüzde Eklentiler sekmesinden ya da başsız motordan yapılır:

```text
KivilcimHeadless --eklenti-kur <klasör|zip>
KivilcimHeadless --eklenti-kaldir <kimlik>
KivilcimHeadless --eklenti-kapat <kimlik>
KivilcimHeadless --eklenti-ac <kimlik>
```

## Paket özeti ve satır sonları

`KivilcimHeadless --eklenti-ozet <klasör>` manifesti doğrular ve `OZET` satırını yazar.

- Özet, manifest dışındaki tüm dosyaların baytlarından hesaplanır.
- Özet tutmazsa eklenti yüklenmez.
- Satır sonu dönüşümü de dosyanın baytlarını değiştirir. Bu yüzden depodaki `.gitattributes`,
  `eklentiler/` altında git'in satır sonlarına dokunmasını kapatır. Bu ayarı değiştirmeyin.
- Özeti paket son haline geldikten sonra, en son adım olarak hesaplayın.

`OZET` bu depoda zorunlu değildir; katalog (aşağıda "Yakında") geldiğinde paket özetini katalog
tutacak.

## Depoya gönderme

1. Depoyu fork'layın (ya da yazma izniniz varsa bir dal açın).
2. Eklentinizi `eklentiler/<kimlik>/` altına koyun. Klasör adı `KIMLIK` ile aynı olmalı.
3. Kontrol listesi:
   - [ ] `--eklenti-ozet` hatasız geçiyor.
   - [ ] `--eklentiler` listesinde "Etkin" görünüyor.
   - [ ] Her çekirdek en az bir kez betikle çalıştırıldı ve derlendi.
   - [ ] Ad ve açıklamalar Türkçe ve İngilizce.
   - [ ] Pakette yalnızca gereken dosyalar var: derlenmiş ikili, `.exe`, `.dll` yok.
   - [ ] Başkasının kodu ya da görseli varsa lisansı uygun ve klasörde belirtilmiş.
4. Pull request açın. Açıklamaya ne yaptığını, denendiği ekran kartını ve varsa önce / sonra
   görsellerini yazın.

Bir pull request'te tek eklenti olsun. Mevcut bir eklentiyi güncellerken `SURUM`'u artırın.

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

## Yakında

Bu bölümdekiler henüz yok; plan değişebilir.

- **Katalog ve Keşfet sekmesi:** Sırça'nın Eklentiler ekranında "Kurulu | Keşfet". Uygulama bu
  depodaki katalogdan eklentileri indirip özetle doğrulayarak kurar. Paketler GitHub Releases'te
  zip olarak yayımlanır.
- **Arayüz katkı noktaları ve betik API'si:** eklentiler menü, alt bar, panel (kaydırıcı, anahtar,
  metin, düğme), sayfa arası ve dışa aktarma noktalarına katkı yapabilecek. Yeni bir `betik`
  kademesi gelecek. Manifeste `LISANS` (SPDX) alanı eklenecek.
- **`kivilcim.sunum`:** sunum modu (tam ekran, ok tuşları), sayfa geçişleri, konuşmacı notları,
  geçişli ve notlu PPTX dışa aktarma, slayt boyutu ön ayarları. Arayüz katkı noktalarıyla yazılıp
  bu depoda yayımlanacak.
