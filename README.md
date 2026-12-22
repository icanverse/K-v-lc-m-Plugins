# Kıvılcım eklentileri / Kıvılcım plugins

[Kıvılcım / Sırça](https://github.com/icanverse/CudaVisionEngine) görüntü düzenleyicisinin eklenti deposu.
Plugin repository for the [Kıvılcım / Sırça](https://github.com/icanverse/CudaVisionEngine) image editor.

- **Rehber (Türkçe):** [REHBER.md](REHBER.md): eklenti yazma, deneme ve bu depoya gönderme.
- **Guide (English):** [GUIDE.md](GUIDE.md): writing, testing and submitting plugins.

| Klasör / Folder | İçerik / Contents |
| --- | --- |
| [`eklentiler/`](eklentiler/) | Yayımlanan eklentiler / Published plugins |
| [`sablonlar/com.ornek.sablon/`](sablonlar/com.ornek.sablon/) | CUDA çekirdek eklentisi şablonu / CUDA kernel plugin template |
| [`sablonlar/com.ornek.onayarlar/`](sablonlar/com.ornek.onayarlar/) | Ön ayar paketi şablonu / Preset pack template |
| [`sablonlar/com.ornek.betik/`](sablonlar/com.ornek.betik/) | Betik eklentisi şablonu: menü, panel, belge işlemleri / Script plugin template: menu, panel, document actions |

Eklentiler motor API 1'i hedefler. Sırça'nın Eklentiler ekranındaki "Keşfet" sekmesi bu deponun son
Release'indeki katalogu okur. İlk Release henüz yayımlanmadı; o zamana kadar eklentiler klasörden ya da
zip'ten kurulur.

Plugins target engine API 1. The "Keşfet" (Discover) tab on Sırça's Plugins screen reads the catalog from
this repository's latest Release. The first Release is not published yet; until then, plugins are
installed from a folder or a zip file.

## Lisans / License

Depo / Repository: [Apache-2.0](LICENSE). Her eklenti kendi klasöründeki `LICENSE` ile başka bir lisans
seçebilir. / Each plugin may choose another license with a `LICENSE` file in its folder.
