// com.ornek.sablon: çekirdek eklentisi şablonu / kernel plugin template.
// kivilcim_eklenti.cuh derleyici tarafından otomatik eklenir (include yazmayın):
// kivilcim_eklenti.cuh is prepended by the compiler (do not include it):
//   KvImage { float* data; const float* source; int width, height, channels; }
//   KvParams { float values[16]; int count; }
//   kvPixel, kvLoad, kvStore, kvLuma, kvHash

// values[0] miktar / amount (0-1)
extern "C" __global__ void tersCevir(KvImage image, KvParams params) {
    int x, y;
    if (!kvPixel(image, x, y)) return;
    const float amount = params.values[0];
    const float3 c = kvLoad(image, x, y);
    const float3 inverted = make_float3(1.0f - c.x, 1.0f - c.y, 1.0f - c.z);
    kvStore(image, x, y, make_float3(c.x + (inverted.x - c.x) * amount,
                                     c.y + (inverted.y - c.y) * amount,
                                     c.z + (inverted.z - c.z) * amount));
}

// values[0] miktar / amount (0-2). Komşular source'tan okunur (kvLoad kenarda sınırlar).
// Neighbors are read from source (kvLoad clamps at the edges).
extern "C" __global__ void keskinlik(KvImage image, KvParams params) {
    int x, y;
    if (!kvPixel(image, x, y)) return;
    const float amount = params.values[0];
    const float3 c = kvLoad(image, x, y);
    const float3 l = kvLoad(image, x - 1, y);
    const float3 r = kvLoad(image, x + 1, y);
    const float3 d = kvLoad(image, x, y - 1);
    const float3 u = kvLoad(image, x, y + 1);
    const float3 blur = make_float3((l.x + r.x + d.x + u.x) * 0.25f,
                                    (l.y + r.y + d.y + u.y) * 0.25f,
                                    (l.z + r.z + d.z + u.z) * 0.25f);
    kvStore(image, x, y, make_float3(c.x + (c.x - blur.x) * amount,
                                     c.y + (c.y - blur.y) * amount,
                                     c.z + (c.z - blur.z) * amount));
}
