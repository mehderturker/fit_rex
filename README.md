# Fit-Rex · Akıllı Antrenman ve Kalori Takip Uygulaması

**Fit-Rex**, düzenli spor yapan bireylerin antrenman hacmi (set, ağırlık, tekrar/süre, kişisel notlar) ile günlük kalori ve makro dengesini tek bir sezgisel mobil arayüzde birleştiren hepsi-bir-arada fitness asistanıdır.

> İzmir Bakırçay Üniversitesi · Bilgisayar Mühendisliği · BİL 4009 Projesi

---

## Temel Özellikler

- **Ana Sayfa (Dashboard):** Haftalık antrenman devamlılık takvimi, dinamik günlük kalori ilerleme çubuğu ve tek dokunuşla antrenmana erişim.
- **Aktif Antrenman Yönetimi:**
  - Yeni antrenman başlatma veya **Kaydedilen Antrenmanlar** arasından program seçme.
  - Her sette **önceki performans referansı**, `kg` / `tkr` (veya süre bazlı hareketlerde `sn`) girişi ve set bazlı kişisel notlar.
  - Sola kaydırarak tekli set silme, otomatik **90 sn dinlenme sayacı**, canlı **SS:DD:SN** antrenman sayacı ve Strength Level standartlarına göre kademeli yüksek ağırlık uyarıları.
  - Ekran küçültüldüğünde veya sekme değiştirildiğinde altta beliren canlı **mini devam çubuğu** (`Bitir ✓` kısayolu dahil).
- **Hareket Kütüphanesi (Standart & Gelişmiş Mod):**
  - 7 ana bölge (**Göğüs, Sırt, Omuz, Ön Kol, Arka Kol, Bacak, Karın**) altında **170+ İngilizce hareket**.
  - **Gelişmiş** görünümde anatomik alt bölgeler (Üst/Orta/Alt Göğüs, Kanat/Orta/Alt Sırt, Uzun/Yan/Medial Triceps vb.).
  - Bölge seçerek kalıcı **Özel Hareket** ekleme ve sola kaydırarak silme.
- **Antrenman Geçmişi:**
  - Aynı günde birden fazla antrenmanı destekleyen aylık takvim ve **Tüm Antrenmanlar** görünümü.
  - Kompakt özet kartları (**Hareket · Volume · Süre**), geçmiş antrenmanları düzenleme, şablon olarak kaydetme ve onaylı silme.
- **Kalori ve Makro Takibi:**
  - Dairesel kalori halkası ve **Protein / Karbonhidrat / Yağ** takibi.
  - Türk mutfağına uygun tek tıkla öğün şablonları ve özel yemek/makro girişi.
  - Tamamlanan antrenmanlara göre günlük kalori ve protein hedefinin dinamik olarak güncellenmesi.

---

## Teknoloji Yığını

- **Mevcut MVP (Cihaz İçi / Sunucusuz):** Flutter (Dart), `shared_preferences` ile yerel kalıcı depolama.
- **Planlanan Sunucu Mimarisi (Faz 2):** Python (FastAPI), PostgreSQL, KVKK uyumlu şifreli veri iletişimi.

---

## Kurulum ve Çalıştırma

```bash
# Bağımlılıkları yükle
flutter pub get

# Testleri çalıştır
flutter test

# Windows masaüstünde çalıştır
flutter run -d windows

# Android cihaz / emülatörde çalıştır
flutter run
```

---

## Proje Ekibi

- **Türker Mehder** — Mobil (Flutter), UI/UX & Ürün Geliştirme
- **Selçuk Uğurlu** — Backend Mimarisi & Pazarlama
