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
8. [Testing](#testing)
9. [Package digest and line endings](#package-digest-and-line-endings)
10. [Submitting](#submitting)
11. [Versions and compatibility](#versions-and-compatibility)
12. [License](#license)
13. [Coming later](#coming-later)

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
REHBER.md / GUIDE.md            this guide
```

## Quick start

1. Copy a template into `eklentiler/`.
   - A new adjustment with CUDA: `sablonlar/com.ornek.sablon`
   - Presets only: `sablonlar/com.ornek.onayarlar`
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
| `cekirdek` (kernel) | a new adjustment backed by a CUDA kernel (needs `ARKA_UC cuda`) | Only on the GPU, on the given image |
| `yerel` (native) | DLL | Not supported in this version |

This repository accepts only the `icerik` and `cekirdek` tiers for now.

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
KADEME cekirdek                   # icerik | cekirdek
ARKA_UC cuda                      # required for the cekirdek tier
YAYINCI "Example"
OZET <sha256>                     # optional package digest
IKON icons/film.png               # optional plugin icon
```

| Keyword | Required | Meaning |
| --- | --- | --- |
| `KVLCM_EKLENTI 1` | Yes | First line, format version |
| `KIMLIK` | Yes | Permanent plugin id; never changes after publishing |
| `AD` | Yes | Display name |
| `ACIKLAMA` | No | Description shown in the plugin list |
| `SURUM` | Yes | Version: `1`, `1.2` or `1.2.3` |
| `MOTOR_API` | Yes | Engine API version the plugin targets (currently `1`) |
| `KADEME` | Yes | Tier: `icerik` or `cekirdek` |
| `ARKA_UC` | for cekirdek | Backend: `cuda` |
| `YAYINCI` | No | Author or organization |
| `OZET` | No | Package digest; the plugin is not loaded if it does not match |
| `IKON` | No | Icon path inside the package |

The icon must be a white PNG on a transparent background (64 px recommended), because Sırça tints
it with the theme color. Without an icon a default icon for the tier is used.

All paths inside the package must be relative: absolute paths and `..` are rejected.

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

Install, disable and remove from the Plugins tab in the UI or from the headless engine:

```text
KivilcimHeadless --eklenti-kur <folder|zip>    # install
KivilcimHeadless --eklenti-kaldir <id>         # remove
KivilcimHeadless --eklenti-kapat <id>          # disable
KivilcimHeadless --eklenti-ac <id>             # enable
```

## Package digest and line endings

`KivilcimHeadless --eklenti-ozet <folder>` validates the manifest and prints the `OZET` line.

- The digest covers the bytes of every file except the manifest.
- A plugin whose digest does not match is not loaded.
- Line ending conversion also changes file bytes. The repository's `.gitattributes` therefore stops
  git from touching line endings under `eklentiler/`. Do not change that setting.
- Compute the digest last, once the package is final.

`OZET` is not required in this repository; once the catalog arrives (see "Coming later") the
catalog will hold package digests.

## Submitting

1. Fork the repository (or open a branch if you have write access).
2. Put your plugin in `eklentiler/<id>/`. The folder name must equal `KIMLIK`.
3. Checklist:
   - [ ] `--eklenti-ozet` passes without errors.
   - [ ] It shows as enabled ("Etkin") in `--eklentiler`.
   - [ ] Every kernel was run at least once from a script and compiled.
   - [ ] Names and descriptions are in Turkish and English.
   - [ ] The package contains only what it needs: no compiled binaries, `.exe` or `.dll`.
   - [ ] Third-party code or images have a compatible license, stated in the folder.
4. Open a pull request. Describe what it does, the GPU you tested on, and add before / after
   images if you have them.

One plugin per pull request. Increase `SURUM` when updating an existing plugin.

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

## Coming later

Nothing in this section exists yet; plans may change.

- **Catalog and Discover tab:** "Installed | Discover" on Sırça's Plugins screen. The app downloads
  plugins from a catalog in this repository and installs them after checking their digest.
  Packages are published as zip files on GitHub Releases.
- **UI contribution points and script API:** plugins will be able to contribute to the menu,
  bottom bar, panels (slider, toggle, text, button), between pages, and export. A new `betik`
  (script) tier will be added, and a `LISANS` (SPDX) manifest field.
- **`kivilcim.sunum`:** presentation mode (fullscreen, arrow keys), page transitions, speaker
  notes, PPTX export with transitions and notes, slide size presets. It will be written with the
  UI contribution points and published in this repository.
