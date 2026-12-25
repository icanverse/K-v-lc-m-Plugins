# Sunum

Sırça'nın sunum araçlarını açar:

- Tam ekran gösterim: F5 baştan, Shift+F5 bu sayfadan.
- Arka plan müziği ve sayfa sesleri (WAV, MP3, FLAC).
- Sunum ayarları: slayt boyutu, otomatik ilerleme, döngü.
- Sayfa geçişleri: şeritte iki sayfa arasındaki simge. PPTX dosyasına da yazılır.
- Betik eklentileri için sunum komutları (`belge.gosterimBaslat()`, `sayfa.gecis(...)` …).

Eklenti kaldırılırsa belgelerdeki müzik, ses ve geçiş seçimleri silinmez; yeniden kurulunca geri gelir.
Sayfa şeridi, sunuma çevirme ve PPTX dışa aktarma bu eklenti olmadan da çalışır.

# Presentation

Turns on the presentation tools in Sırça:

- Full-screen show: F5 from the first page, Shift+F5 from the current one.
- Background music and page sounds (WAV, MP3, FLAC).
- Presentation settings: slide size, auto advance, loop.
- Page transitions: the icon between two pages in the strip. They are written to PPTX files too.
- Presentation commands for script plugins (`document.startShow()`, `page.transition(...)` …).

If the plugin is removed, the music, sounds and transitions in your documents are kept and come back when
it is installed again. The page strip, converting to a presentation and PPTX export work without it.
