# Kıvılcım plugins: author and contributor guide (engine API 1)

*Türkçe: [REHBER.md](REHBER.md)*

This repository collects plugins for the [Kıvılcım / Sırça](https://github.com/icanverse/CudaVisionEngine)
image editor. The guide covers two things: how to write and test a plugin, and how to submit it
to this repository.

Manifest keywords are Turkish words written without Turkish characters (`KIMLIK` = id,
`AD` = name, `ACIKLAMA` = description, `SURUM` = version, `KADEME` = tier, `AYAR` = adjustment,
`SON` = end). They are listed with their meaning below.

## Contents

1. [What a plugin is](#what-a-plugin-is)
2. [Repository layout](#repository-layout)
3. [Quick start](#quick-start)
4. [Tiers](#tiers)
5. [Manifest](#manifest)
6. [Adjustments and CUDA kernels (KADEME cekirdek)](#adjustments-and-cuda-kernels-kademe-cekirdek)
7. [Content packs (KADEME icerik)](#content-packs-kademe-icerik)
8. [Script plugins (KADEME betik)](#script-plugins-kademe-betik)
9. [Testing](#testing)
10. [Package digest and line endings](#package-digest-and-line-endings)
11. [Submitting](#submitting)
12. [Discover and publishing](#discover-and-publishing)
13. [Versions and compatibility](#versions-and-compatibility)
14. [License](#license)
15. [Coming later](#coming-later)

## What a plugin is

A plugin is a folder containing an `eklenti.kvlcm-eklenti` manifest. Sırça loads plugins from two
places at startup:

- Shipped with the program: `<program>/resources/eklentiler/<folder>/`
- Installed by the user: `%APPDATA%/Sirca/eklentiler/<folder>/` (Linux: `~/.config/sirca/eklentiler/`)

The `KIVILCIM_EKLENTILER` environment variable replaces the user folder. Use it while developing
to test a plugin without installing it.

A broken plugin does not crash the application. It is marked as faulty and the reason is logged.

## Repository layout

```text
eklentiler/<id>/                published plugins; the folder name equals the manifest KIMLIK
sablonlar/com.ornek.sablon/     kernel plugin template (two CUDA adjustments)
sablonlar/com.ornek.onayarlar/  content pack template (two presets)
sablonlar/com.ornek.betik/      script plugin template (menu, bottom bar, panel, between pages, export)
REHBER.md / GUIDE.md            this guide
```

## Quick start

1. Copy a template into `eklentiler/`.
   - A new adjustment with CUDA: `sablonlar/com.ornek.sablon`
   - Presets only: `sablonlar/com.ornek.onayarlar`
   - A menu item, a panel or a document action: `sablonlar/com.ornek.betik`
2. Rename the folder and the manifest `KIMLIK` to your own id, e.g. `io.github.user.effect`.
   Ids use reverse domain form: lowercase letters, digits, `_` and `.`, at least two parts.
   The `kivilcim.` prefix is reserved for Kıvılcım's own plugins.
3. Fill in `AD`, `ACIKLAMA` and `YAYINCI` (publisher).
4. Test it as described in [Testing](#testing).
5. Submit it as described in [Submitting](#submitting).

## Tiers

| KADEME | Provides | Runs code |
| --- | --- | --- |
| `icerik` (content) | presets, LUTs, scripts, materials, brush tips | No |
| `cekirdek` (kernel) | a new adjustment or page transition backed by a CUDA kernel (needs `ARKA_UC cuda`) | Only on the GPU, on the given image |
| `betik` (script) | UI items (menu, bottom bar, panel, between pages, export) and document actions | Yes, in Kıvılcım's script language and sandboxed: no network; only the open document, its own folder and files the user picked |
| `yerel` (native) | DLL | Not supported in this version |

This repository accepts the `icerik`, `cekirdek` and `betik` tiers.

## Manifest

The manifest uses the line-based .kvlcm format:

- The first word of each line is the keyword.
- Values containing spaces go in "double quotes".
- Anything after `#` is a comment.
- Names and descriptions take Turkish text first, then English. English is optional in general
  but expected in this repository.

```text
KVLCM_EKLENTI 1
KIMLIK com.example.film           # reverse domain: lowercase, digits, _ and .
AD "Film efektleri" "Film effects"
ACIKLAMA "Türkçe açıklama" "English description"
SURUM 1.0.0
MOTOR_API 1
KADEME cekirdek                   # icerik | cekirdek | betik
ARKA_UC cuda                      # required for the cekirdek tier
YAYINCI "Example"
OZET <sha256>                     # optional package digest
IKON icons/film.png               # optional plugin icon
LISANS MIT                        # optional SPDX license id
```

| Keyword | Required | Meaning |
| --- | --- | --- |
| `KVLCM_EKLENTI 1` | Yes | First line, format version |
| `KIMLIK` | Yes | Permanent plugin id; never changes after publishing |
| `AD` | Yes | Display name |
| `ACIKLAMA` | No | Description shown in the plugin list |
| `SURUM` | Yes | Version: `1`, `1.2` or `1.2.3` |
| `MOTOR_API` | Yes | Engine API version the plugin targets (currently `1`) |
| `KADEME` | Yes | Tier: `icerik`, `cekirdek` or `betik` |
| `ARKA_UC` | for cekirdek | Backend: `cuda` |
| `BETIK` | for betik | Script file inside the package (`.kvlcm-betik`) |
| `LISANS` | No | SPDX license id (`MIT`, `Apache-2.0` …); shown in the plugin list, "not specified" if missing |
| `YAYINCI` | No | Author or organization |
| `OZET` | No | Package digest; the plugin is not loaded if it does not match |
| `IKON` | No | Icon path inside the package |

The icon must be a white PNG on a transparent background (64 px recommended), because Sırça tints
it with the theme color. Without an icon a default icon for the tier is used.

All paths inside the package must be relative: absolute paths and `..` are rejected.

### Application features (OZELLIK)

```text
OZELLIK sunum
```

Makes a group of tools built into the app visible; allowed in every tier. The only name in this
version is `sunum` (presentation): full-screen show, music and page sounds, page transitions,
presentation settings. `eklentiler/kivilcim.sunum` consists of just this line. An unknown name, or
the same name twice, marks the plugin as failed ("hatalı").

When the plugin is disabled or removed the tools are hidden; presentation data in documents is
kept. A script plugin that uses the presentation commands can declare `OZELLIK sunum` itself, so
users do not have to install the Presentation plugin separately.

## Adjustments and CUDA kernels (KADEME cekirdek)

Each `AYAR` block adds an adjustment to the Properties panel:

```text
AYAR film_greni "Film greni" "Film grain"
  ACIKLAMA "Açıklama" "Description shown in the Properties panel"
  KAYNAK kernels/film.cu           # source file, relative to the package
  GIRIS filmGreni                  # entry: name of the extern "C" __global__ kernel
  IKON icons/grain.png             # optional; defaults to the plugin icon
  PARAMETRE amount "Miktar" "Amount" 0 0 1 "%.2f"   # key, names, neutral, min, max, format
SON
```

- The full adjustment id is `<plugin id>/<adjustment>`, e.g. `com.example.film/film_greni`.
- Project files store adjustments by this id and by the parameter keys. Do not change the
  adjustment id or parameter keys after publishing.
- At most 16 parameters.
- The format string must contain exactly one `%f`.
- When every parameter is at its neutral value the adjustment is skipped: the kernel does not run.
- Sliders are generated from the parameter definitions; the plugin writes no UI code.

### Kernel contract

The compiler prepends the `kivilcim_eklenti.cuh` header itself; do not `#include` it.

```cpp
struct KvImage  { float* data; const float* source; int width, height, channels; };
struct KvParams { float values[16]; int count; };

extern "C" __global__ void filmGrain(KvImage image, KvParams params) {
    int x, y;
    if (!kvPixel(image, x, y)) return;          // this thread's pixel
    float3 c = kvLoad(image, x, y);             // read from source (clamped at edges)
    float m = params.values[0];                 // in PARAMETRE order
    kvStore(image, x, y, make_float3(c.x + m, c.y + m, c.z + m));
}
```

The image:

- Format is float RGB.
- Row 0 is the bottom edge.
- Values are in 0-1 but not clamped.

Read neighbors from `source` (or with `kvLoad`) and write the result to `data`. Do not read
neighbors from `data`: other threads may be writing to it.

Helpers:

| Helper | Does |
| --- | --- |
| `kvPixel(image, x, y)` | Gives this thread's pixel; `false` outside the image |
| `kvLoad(image, x, y)` | Reads from `source`, clamped at the edges |
| `kvStore(image, x, y, c)` | Writes to `data` |
| `kvLuma(c)` | Luminance (Rec. 709) |
| `kvHash(x, y, seed)` | Position-based pseudo-random number (0-1) |

The source is compiled with NVRTC on first use. Compile errors are reported with the NVRTC log.

### Page transitions (GECIS)

A kernel plugin can also add page transitions for presentations. The user picks one from the icon
between two pages in the page strip; the picker is visible while the Presentation plugin
(`kivilcim.sunum`) is installed. The bundled `kivilcim.gecisler` package uses the same contract.

```text
GECIS perde "Perde" "Curtain"
  ACIKLAMA "Yeni sayfa ortadan açılır." "The new page opens from the center."
  KAYNAK kernels/perde.cu
  GIRIS perde                      # name of the extern "C" __global__ kernel
  SURE 0.9                         # suggested length in seconds (0.1-10)
  PPTX split                       # optional PowerPoint counterpart
  PARAMETRE yumusaklik "Yumuşaklık" "Softness" 0.05 0 0.3 "%.2f"
SON
```

| Line | Required | Meaning |
| --- | --- | --- |
| `KAYNAK`, `GIRIS` | Yes | Source and entry, as in `AYAR` |
| `SURE` | No | Suggested length, 0.1-10 seconds; 0.7 if omitted |
| `YONLU` | No | The user can choose a direction (left, right, up, down) |
| `PPTX` | No | Transition written to PPTX files: `fade`, `fadeBlack`, `push`, `wipe`, `cover`, `pull`, `dissolve`, `circle`, `zoom`, `blinds`, `checker`, `split`, `wedge`, `wheel`. `fade` is written if omitted |
| `PARAMETRE` | No | As in `AYAR`; here the neutral value is the default value |
| `ACIKLAMA`, `IKON` | No | Description and icon, as in `AYAR` |

```cpp
extern "C" __global__ void perde(KvTransition t, KvParams params) {
    int x, y; float u, v;
    if (!kvPixel(t, x, y, u, v)) return;
    const float soft = fmaxf(params.values[0], 0.001f);
    const float edge = t.progress * (1.0f + soft);
    const float distance = fabsf(u - 0.5f) * 2.0f;                 // 0 at the center, 1 at the edges
    const float old = kvSmooth(edge - soft, edge, distance);
    kvStore(t, x, y, kvMix(kvTo(t, u, v), kvFrom(t, u, v), old));
}
```

- `t.progress` goes from 0 to 1. At 0 the old page and at 1 the new page must appear unchanged.
- `t.seconds` is the time since the transition started, `t.direction` the direction (0 left,
  1 right, 2 up, 3 down).
- `u` runs left to right and `v` bottom to top, both 0-1.

| Helper | Does |
| --- | --- |
| `kvPixel(t, x, y, u, v)` | This thread's pixel and normalized position; `false` outside the frame |
| `kvFrom(t, u, v)`, `kvTo(t, u, v)` | Color of the old and new page; black outside the page |
| `kvStore(t, x, y, c)` | Writes to the frame |
| `kvDirection(t)` | Unit vector of the movement |
| `kvMix(a, b, s)`, `kvSmooth(a, b, x)`, `kvClamp01(x)` | Blend, smooth threshold, clamp to 0-1 |

The headless engine writes the transition as 11 PNG frames and checks the first and last one:

```powershell
$env:KIVILCIM_EKLENTILER = "<repo>\eklentiler"
KivilcimHeadless --gecis-dene old.png new.png frames com.example.film/perde
```

## Content packs (KADEME icerik)

```text
ICERIK on_ayar warm content/warm.kvlcm-onayar "Sıcak ton" "Warm tone"
```

Content kinds: `on_ayar` (preset), `lut`, `betik` (script), `materyal` (material), `firca` (brush).
In this version only `on_ayar` is wired to the UI (Filters › Presets). Other kinds are accepted but
not shown yet.

Preset file format:

```text
KVLCM_ONAYAR 1
AD "Sıcak ton" "Warm tone"
AYAR ayar.renk_dengesi sicaklik=25 ton=4
AYAR com.example.film/film_greni miktar=0.3
```

Adjustments from plugins that are not installed are skipped.

Built-in adjustments and their parameter keys:

| Id | Parameters |
| --- | --- |
| `ayar.parlaklik_kontrast` (brightness / contrast) | `parlaklik`, `kontrast` |
| `ayar.renk_dengesi` (temperature / tint) | `sicaklik`, `ton` |
| `ayar.ton_doygunluk` (hue / saturation) | `aci`, `doygunluk`, `aciklik` |
| `ayar.pozlama_gama` (exposure / gamma) | `pozlama`, `gama` |
| `ayar.golge_isik` (shadows / highlights) | `golge`, `isik` |
| `ayar.bulaniklik_netlik` (blur / clarity) | `bulaniklik`, `netlik` |

`KivilcimHeadless --eklentiler` prints the current list.

## Script plugins (KADEME betik)

A script plugin adds items to the UI and works with the open document: it adds, renames, moves and
exports pages. The plugin writes no UI code: items are declared in the manifest, and a click calls
a function in the script. Scripts are written in Kıvılcım's own script language.

`sablonlar/com.ornek.betik` (Section helper) uses every contribution point and two events.

### Manifest and contribution points

```text
KADEME betik
BETIK betik/ana.kvlcm-betik       # required for the betik tier
LISANS Apache-2.0                 # optional
```

The second word of each contribution line is the item's local id (lowercase letters, digits,
`_`). The full id is `<plugin id>/<local id>`.

| Line | Where it appears | Function parameters |
| --- | --- | --- |
| `MENU <local> <menu> "Ad" "Name" <function>` | At the end of a menu. Menu: `dosya` (File), `duzen` (Edit), `katmanlar` (Layers), `filtreler` (Filters), `araclar` (Tools) | None |
| `ALT_BAR <local> <icon> "İpucu" "Tooltip" <function>` | A button in the bottom bar | None |
| `PANEL <local> "Başlık" "Title"` … `SON` | A button in the right toolbox; the controls appear in the Properties panel | Depends on the control (below) |
| `SAYFA_ARASI <local> <icon> "Ad" "Name" <function>` | In the popup of the button between two thumbnails in the page strip | 2: previous and next page |
| `DISA_AKTAR <local> <extension> "Ad" "Name" <function>` | A format in the "Eklentiler" (Plugins) row of the export dialog | 1: target file path |

An icon is a `.png` inside the package (white on a transparent background) or a built-in icon
name: `Star`, `Info`, `Add`, `Link`, `Play`, `Settings`, `Export`, `Grid` … The full list is
`enum class Icon` in `kivilcim-ui/include/AssetsManager/IconManager.h` in the main repository. An
unknown name, and the `PANEL` button, are drawn with the script plugin icon.

Panel controls; optional parts use the form `key=value`:

```text
PANEL ayarlar "Bölüm yardımcısı" "Section helper"
  KAYDIRICI hatirlat "Hatırlatma" "Reminder" 10 0 30 bicim=%.0f islem=hatirlatDegisti  # default, min, max
  ANAHTAR git "Eklenen sayfaya geç" "Go to the new page" 1                              # default 0 | 1
  METIN onek "Bölüm adı" "Section name" "varsayilan=Bölüm" islem=onekDegisti
  DUGME ekle "Bölüm ekle" "Add section" islem=bolumEkle                                  # islem required
SON
```

`KAYDIRICI` is a slider, `ANAHTAR` a toggle, `METIN` a text field and `DUGME` a button. `bicim`
is the number format, `islem` the function, `varsayilan` the default text.

- A control's value is stored in the plugin settings under its key and survives restarts. The
  script reads it with `ayarOku("hatirlat")`.
- With `islem=`, the function is called with the new value when it changes: for a slider when the
  mouse is released, for a text field when editing ends, for a toggle immediately. `DUGME` calls
  its function without parameters.
- A slider value is rounded to the decimals in `bicim` (`%.2f` → 2 digits).
- Quote a part that contains spaces or Turkish letters: `"varsayilan=Bölüm adı"`.

On load, every function named in the manifest must exist in the script with the matching number
of parameters. Otherwise the plugin is marked as failed ("hatalı") and its items are hidden.

### The script language

```text
eklenenBolum = 0                          # top-level lines run once on load

islem bolumEkle() {
    eklenenBolum = eklenenBolum + 1       # updates the top-level variable of the same name
    yeni = belge.sayfaEkle()
    yeni.adlandir(ayarOku("onek") + " " + eklenenBolum)
    eger ayarOku("git") == 1 {
        belge.git(yeni.numara())
    } degilse {
        bildir(yeni.ad() + " eklendi")
    }
}

olay sayfaEklendi(sayfa) {
    yaz("eklendi: " + sayfa.ad())         # yaz: to the log
}
```

- Variables: `name = value`. Types: number, text, `belge` (document), `sayfa` (page). `belge` is a
  predefined variable.
- A function is `islem name(p1, p2) { … }`, an event `olay name(…) { … }`; both only at the top
  level.
- Conditions: `eger condition { … } degilse eger condition { … } degilse { … }` (if / else if /
  else).
- Operators: `+ - * / %` (`+` joins text), `== != < > <= >=`, `ve veya degil` (and, or, not).
  `dogru` (true) is 1, `yanlis` (false) is 0.
- `#` starts a comment. English keywords work too: `if`, `else`, `function`, `on`, `and`, `or`,
  `not`, `true`, `false`. Every command also has an English name (`addPage`, `notify` …).
- A variable first assigned inside a function is local. If a top-level variable of the same name
  exists, it is assigned instead.
- Image commands (`oku`, `kaydet`, `ayar` …) are not available in plugin scripts.

Document and plugin commands:

| Command | Returns | Does |
| --- | --- | --- |
| `belge.sayfaSayisi()` | number | Page count |
| `belge.etkinSayfa()` | page | The page on screen |
| `belge.sayfa(n)` | page | Page n (starting at 1) |
| `belge.sayfaEkle([gorsel])` | page | Adds a blank page, or one from an image, at the end; presentation documents only |
| `belge.git(n)` | | Switches to page n |
| `belge.disaAktar(yol, [bicim])` | | `pdf`, `pptx`, `odp` write all pages; image formats (`png`, `jpg` …) the active page. Format from the extension if omitted |
| `sayfa.ad()`, `sayfa.numara()` | text, number | The page's name and number |
| `sayfa.adlandir(ad)`, `sayfa.tasi(n)` | page | Renames; moves to position n |
| `ayarOku(anahtar)`, `ayarYaz(anahtar, değer)` | | Plugin setting (number or text) |
| `bildir(ileti)` | | Notification at the bottom of the screen, prefixed with the plugin name |
| `dosyaSec(baslik, [uzantilar])` | text | Lets the user pick a file (`"png,jpg"`); empty if cancelled |
| `kayitYeriSec(baslik, [uzanti])` | text | Lets the user pick where to save; empty if cancelled |
| `yaz(değer)` | | Writes to the log |

Events:

| Event | When |
| --- | --- |
| `olay acildi()` | A document opens; immediately if one is already open when the plugin loads |
| `olay sayfaDegisti(sayfa)` | The user switches to another page |
| `olay sayfaEklendi(sayfa)` | The user adds a page |
| `olay kaydedildi()` | The document is saved |
| `olay ayarDegisti(anahtar)` | The user changes a setting in the panel |
| `olay gosterimBasladi()`, `olay gosterimBitti()` | The full-screen show starts, ends |

A plugin's own changes are not sent back to it as events. `gosterimBasladi` and `gosterimBitti` arrive
even when the plugin itself started or ended the show.

### Presentation commands

These commands work while the Presentation plugin (or another plugin that declares
`OZELLIK sunum`) is installed and the open document is a presentation; otherwise the call fails
with an error.

```text
islem sunumuHazirla() {
    belge.muzik("ses/fon.mp3", 0.4)                 # the package file is copied into the project
    belge.otomatikIlerle(8)
    belge.sayfa(1).gecis("kivilcim.gecisler/siyahtan_solma")
    belge.gosterimBaslat()
}

olay gosterimBitti() {
    bildir("Gösterim bitti")
}
```

| Command | English name | Returns | Does |
| --- | --- | --- | --- |
| `belge.gosterimBaslat([n])` | `startShow` | | Starts the full-screen show from page n (the first if omitted) |
| `belge.gosterimBitir()` | `stopShow` | | Ends the running show |
| `belge.gosterimde()` | `isShowing` | number | 1 while the show is running, otherwise 0 (works without the plugin) |
| `belge.muzik(dosya, [duzey])` | `music` | | Background music (wav, mp3, flac); volume 0-1, default 0.6 |
| `belge.otomatikIlerle(saniye)` | `autoAdvance` | | Seconds per page, 1-600; 0: advance by hand |
| `belge.slaytBoyutu(genislik, yukseklik)` | `slideSize` | | Size of new blank pages and PPTX slides, 16-8192 pixels |
| `sayfa.gecis(kimlik, [saniye], [yon])` | `transition` | page | Transition played when entering the page. Length 0.2-5; the transition's suggestion if omitted. Direction `sol` (left), `sag` (right), `yukari` (up), `asagi` (down) |
| `sayfa.gecisKimligi()` | `transitionId` | text | The page's transition; empty if none (works without the plugin) |
| `sayfa.ses(dosya, [duzey])` | `sound` | page | Sound played when the page opens in the show; default volume 1 |

Calling `muzik`, `gecis` or `ses` with empty text (`""`) removes the choice. Sound files come from
inside the package or from a place the user picked with `dosyaSec`. Transitions in
`kivilcim.gecisler`: `solma`, `siyahtan_solma`, `itme`, `silme`, `ortme`, `yakinlasma`,
`piksellesme`, `yanma`, `sivi_cam`, `halka`, `cizgiler`, `parazit`, `isik_patlamasi`.

### Security and limits

- No network access.
- Reading: relative paths inside the package (`gorsel/kapak.png`) and files the user picked with
  `dosyaSec` or `kayitYeriSec`.
- Writing: the place the user picked with `kayitYeriSec`, and the target path given to a
  `DISA_AKTAR` function (only during that call). A plugin cannot write to its own folder; use
  `ayarYaz` for persistent data.
- Each plugin runs on its own thread; the UI never waits for it. Document changes are queued and
  applied on the main thread.
- A call that does not finish within 5 seconds is stopped; time spent in the user's file dialog
  does not count. A plugin that cannot be stopped is marked as failed after 15 seconds.
- Runtime errors are reported at the bottom of the screen with the line number.

Plugin settings are stored in `%APPDATA%/Sirca/eklentiler/eklenti_ayarlari/<id>.kvlcm`.

## Testing

To test a plugin straight from this repository without installing it, point `KIVILCIM_EKLENTILER`
at the repository's `eklentiler/` folder.

1. Validate the manifest:

   ```text
   KivilcimHeadless --eklenti-ozet eklentiler/<id>
   ```

2. Check that it loads and list its adjustments:

   ```powershell
   $env:KIVILCIM_EKLENTILER = "<repo>\eklentiler"; KivilcimHeadless --eklentiler
   ```

3. Run the kernel from a script. `test.kvlcm-betik`:

   ```text
   foto = oku("input.png")
   foto.ayar("com.ornek.sablon/keskinlik", 1.5)   # values in PARAMETRE order
   foto.kaydet("output.png")
   ```

   ```powershell
   $env:KIVILCIM_EKLENTILER = "<repo>\eklentiler"; KivilcimHeadless test.kvlcm-betik
   ```

   A `derlendi` (compiled) line in the log shows that the kernel compiled.

4. Test in the UI: start Sırça with the same environment variable. Adjustments appear under
   Filters › Plugins, presets under Filters › Presets; an adjustment's sliders are in the
   Properties panel.

5. Script plugins: the headless engine does not run plugin scripts, but `--eklentiler` lists the
   contributions and validates the manifest. Test the script in the UI by opening a document. The
   script is compiled when a document opens; errors show at the bottom of the screen and in the
   log, and the plugin is marked as failed ("hatalı") in the Plugins tab.

`KIVILCIM_EKLENTILER` also makes Sırça write plugin state and settings into that folder
(`eklenti_durumu.kvlcm`, `eklenti_ayarlari/`). The repository's `.gitignore` excludes them.

Install, disable and remove from the Plugins tab in the UI or from the headless engine:

```text
KivilcimHeadless --eklenti-kur <folder|zip>    # install
KivilcimHeadless --eklenti-kaldir <id>         # remove
KivilcimHeadless --eklenti-kapat <id>          # disable
KivilcimHeadless --eklenti-ac <id>             # enable
```

## Package digest and line endings

`KivilcimHeadless --eklenti-ozet <folder>` validates the manifest and prints the `OZET` line; you
add that line to the manifest.

- The digest covers the bytes of every file except the manifest.
- A plugin whose digest does not match is not loaded.
- Line ending conversion also changes file bytes. The repository's `.gitattributes` therefore stops
  git from touching line endings under `eklentiler/`. Do not change that setting.
- Compute the digest last, once the package is final.

`OZET` is required in this repository: the catalog only publishes packages whose digest matches.

## Submitting

1. Fork the repository (or open a branch if you have write access).
2. Put your plugin in `eklentiler/<id>/`. The folder name must equal `KIMLIK`.
3. Checklist:
   - [ ] `--eklenti-ozet` passes without errors; the manifest has a matching `OZET`.
   - [ ] It shows as enabled ("Etkin") in `--eklentiler`.
   - [ ] Every kernel was run at least once from a script and compiled.
   - [ ] Every contribution of a script plugin was tried in the UI at least once; no errors in the log.
   - [ ] Names and descriptions are in Turkish and English.
   - [ ] The package contains only what it needs: no compiled binaries, `.exe` or `.dll`.
   - [ ] Third-party code or images have a compatible license, stated in the folder
         ([TELIF.md](TELIF.md#english)).
4. Open a pull request. Describe what it does, the GPU you tested on, and add before / after
   images if you have them.

One plugin per pull request. Increase `SURUM` when updating an existing plugin.

## Discover and publishing

The **Discover** tab on Sırça's Plugins screen reads `katalog.kvlcm` from this repository's latest
GitHub Release. The app goes online only when the user opens Discover or presses "Yenile"
(Refresh), and only over `https`.

When the user presses "Kur" (Install):

1. The zip is downloaded and checked against `ARSIV_OZET` in the catalog.
2. The package is extracted; its id, version and `OZET` are checked against the catalog.
3. The usual install confirmation appears ("Paket özeti: Doğrulandı", digest verified).

If the catalog version is newer than the installed one, the button reads "Güncelle" (Update); the
new version loads after a restart.

**Publishing** (repository maintainers):

```powershell
KivilcimHeadless --katalog-uret eklentiler yayin
```

The command validates every package under `eklentiler/`, writes each as `<id>-<version>.zip` into
`yayin/` and generates `katalog.kvlcm`. The zips are deterministic: the same package always gives
the same bytes. Upload everything in `yayin/` to a new GitHub Release. Discover always reads the
latest Release, so every Release must contain the zips of all plugins. `yayin/` is excluded by
`.gitignore`.

**Testing:** the `KIVILCIM_KATALOG` environment variable points to a catalog URL or a local file.

```powershell
KivilcimHeadless --katalog-uret eklentiler C:\yayin
$env:KIVILCIM_KATALOG = "C:\yayin\katalog.kvlcm"
KivilcimHeadless --katalog-oku              # the list Discover will show
KivilcimHeadless --katalog-kur <id>         # like "Kur" in Discover
```

## Versions and compatibility

- `SURUM` follows semantic versioning: fixes bump the third number, new adjustments the second,
  incompatible changes the first.
- The plugin id, adjustment ids and parameter keys never change after publishing. Old projects
  store adjustments by these names.
- Instead of removing a parameter, keep it and leave it at its neutral value. Add new parameters
  at the end: the order of `values[]` is the parameter order.
- A plugin whose `MOTOR_API` is outside the range the engine supports is not loaded. This guide is
  updated when the engine API changes incompatibly.

A project that uses an adjustment from a plugin that is not installed still opens. The adjustment
shows with a red icon in the Layers panel, has no effect on the image, and keeps its values. It
becomes active again once the plugin is installed.

## License

The repository itself (guide, templates, tools) is licensed under [Apache-2.0](LICENSE).

Each plugin may choose its own license: put a `LICENSE` file in the plugin folder. A plugin folder
without a license file is considered submitted under Apache-2.0. The main application is MPL-2.0;
since MPL is file-based, plugins in separate files can carry their own licenses.

The manifest's `LISANS` field shows the license in the Plugins tab; keep it consistent with the
`LICENSE` file.

Third-party content, infringement reports and removal: [TELIF.md](TELIF.md#english).

## Coming later

Nothing in this section exists yet; plans may change.

- **Speaker notes:** page notes for presentations, a presenter screen on the second monitor, and
  notes in PPTX files.
