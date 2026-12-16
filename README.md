# Lila'nın Keşif Bahçesi — Kod Vitrini

3–6 yaş arası çocuklar için geliştirilen bir Flutter mobil oyununun kaynak kodu.
Oyunun amacı çocuğu ekrana bağlamak değil; rehberli dijital deneyimlerle onu
gerçek dünyayı keşfetmeye yöneltmektir. Çocuğun yol arkadaşı Lila'dır: öğretmen
değil, arkadaştır; kısa cümlelerle konuşur, çocuğu bekler, acele ettirmez.

> **Not:** Bu depo yalnızca bir **vitrindir**. Oyunun görselleri, videoları,
> sesleri ve karakter çizimleri burada yer almaz. Bu yüzden kod derlenip
> çalıştırıldığında ekranlar boş ya da eksik açılır. Kod incelemek içindir.

## Teknolojiler

- Flutter (Stable), Dart, Material 3
- Riverpod (durum yönetimi), GoRouter (yönlendirme)
- Clean Architecture, özellik bazlı (feature-first) klasör yapısı, Repository deseni

## Klasör yapısı

```
lib/
  app/        Uygulama kabuğu, yönlendirme, tema
  core/       Ayarlar, seslendirme kimlikleri, yardımcılar
  shared/     Ortak widget'lar ve anlatıcı
  features/
    awakening_sky/   Açılış filmi ve uyanış sahnesi
    world_map/       Ada haritası
    story_world/     Oyun adaları (piknik, top parkı, cami avlusu…)
    nature_world/    Doğa etkinlikleri
    parent_area/     Ebeveyn alanı ve bildirimler
test/          Widget ve birim testleri
```

Her özellik kendi içinde `presentation/`, `domain/` ve `data/` katmanlarına ayrılır.

## Telif

Kod ve oyun tasarımı © Şule Nur Öztürk. Tüm hakları saklıdır.
