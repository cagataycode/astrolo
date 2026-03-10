# 🪐 Astroloji Uygulaması - Product Requirements Document (PRD)

Doküman Versiyonu: 1.0  
Son Güncelleme: 2026
Durum: Taslak  
Ürün Sahibi: Cagatay

---

## 📋 İçindekiler

1. Ürün Özeti
2. Hedef Kitle
3. Problem Tanımı
4. Çözüm
5. Ürün Vizyonu
6. Özellik Gereksinimleri
7. Kullanıcı Hikayeleri
8. Teknik Gereksinimler
9. Tasarım Gereksinimleri
10. Başarı Metrikleri
11. Zaman Çizelgesi
12. Riskler ve Bağımlılıklar
13. Açık Sorular

---

## 1. Ürün Özeti

| Alan | Tanım |
|------|-------|
| Ürün Adı | [TBD - İsim belirlenecek] |
| Platform | iOS (iPhone) |
| Kategori | Astroloji / Kişisel Gelişim / Wellness |
| Monetizasyon | Freemium (sadece IAP, abonelik yok) |
| Farklılaştırıcı | Çoklu astroloji ekolü perspektifi, kişiselleşmiş içgörü |

### Ürün Tanımı (Elevator Pitch)

> "Astroloji uygulaması, meraklı yeni başlayanlar ve kendini keşfetmek isteyenler için tasarlanmış, farklı astroloji ekollerinin yorumlarını bir araya getiren, kişiselleştirilmiş içgörüler sunan bir iOS uygulamasıdır. Tek bir 'doğru' yorum yerine, kullanıcı kendi rezonansını bulur."

---

## 2. Hedef Kitle

### Primary Persona: "Meraklı Maya"

| Özellik | Tanım |
|---------|-------|
| Yaş | 22-35 |
| Kullanım | Astrolojiye ilgi duyuyor, temel kavramları biliyor |
| Motivasyon | Kendini anlama, günlük rehberlik, içgörü |
| Frustrasyon | Karmaşık terminoloji, tek tip yorumlar, pahalı astrologlar |
| Teknoloji | iOS kullanıcı, tasarım odaklı uygulamaları seviyor |

### Secondary Persona: "Keşif Arayan Kemal"

| Özellik | Tanım |
|---------|-------|
| Yaş | 28-45 |
| Kullanım | Kişisel gelişim yolculuğunda, spiritüel ilgi |
| Motivasyon | Hayat amacını bulma, karmik dersleri anlama |
| Frustrasyon | Yüzeysel burç yorumları, derinlik eksikliği |
| Teknoloji | iOS kullanıcı, premium uygulamalara açık |

---

## 3. Problem Tanımı

### Kullanıcı Problemleri

| # | Problem | Etki |
|---|---------|------|
| P1 | Astroloji yorumları çok genel ve kişiselleştirilmemiş | Kullanıcı "bu bana uymuyor" diyor |
| P2 | Tek bir astroloji ekolü sunuluyor | Farklı perspektifler kayıp |
| P3 | Astroloji terminolojisi anlaşılmaz | Yeni başlayanlar dışlanıyor |
| P4 | Profesyonel astrolog danışmanlığı pahalı | Erişilebilir değil |
| P5 | Uygulamalar karmaşık ve görsel olarak çekici değil | Kullanıcı deneyimi zayıf |

### Pazar Fırsatı

- 📈 Astroloji uygulamaları pazarı 2025'te $2.5B+ büyüklükte
- 🎯 Co-Star, The Pattern, Sanctuary gibi başarılı örnekler var
- ⭐ Farklılaştırıcı: Çoklu ekol perspektifi henüz doygun değil

---

## 4. Çözüm

### Ürün Değer Önermesi

| Değer | Açıklama |
|-------|----------|
| Çoklu Perspektif | Aynı transit için Batı, Evrim, Vedic ekollerinden yorumlar |
| Kişiselleştirme | Doğum haritasına göre gerçek transitler, genel burç yorumu değil |
| Erişilebilir Dil | Terminolojiyi açıklayan, günlük konuşma dili |
| Görsel Çekicilik | Liquid Glass UI ile modern, mistik deneyim |

### Temel Kullanım Senaryoları

| Senaryo | Açıklama |
|---------|----------|
| Günlük Check-in | Kullanıcı sabah uygulamayı açar, bugünkü enerjilerini görür |
| Transit Anlama | Belirli bir açıyı merak eder, farklı ekollerden yorum alır |
| Geçmişi Anlama | "O dönemde neden böyle hissetmiştim?" diye zaman tünelinde gezinir |
| Kişisel Rezonans | Hangi ekol yorumu bana uydu? Uygulama bunu öğrenir |

---

## 5. Ürün Vizyonu

### Uzun Vadeli Vizyon (3 yıl)

> "Dünyanın en kapsamlı çoklu-ekol astroloji platformu olmak. Kullanıcılar sadece yorum almakla kalmaz, kendi astroloji yolculuklarını inşa eder."

### Kuzey Yıldızı Metriği

"İçgörü Anı" Sayısı - Kullanıcının "Aha, bu yüzden böyleymişim!" dediği anlar

| Metrik | Hedef (Yıl 1) |
|--------|---------------|
| DAU/MAU | %40+ |
| Günlük Session | 2+ |
| Retention (D30) | %35+ |
| App Store Rating | 4.5+ |

---

## 6. Özellik Gereksinimleri

### 6.1 MVP Özellikleri (Phase 1 - 2-3 Hafta)

| ID | Özellik | Öncelik | Açıklama | Kabul Kriterleri |
|----|---------|---------|----------|------------------|
| F1 | Kullanıcı Kaydı & Doğum Bilgisi | P0 | Ad, doğum tarihi, saat, lokasyon girişi | - Validasyon çalışır<br>- Lokasyon otomatik/geçerli<br>- SwiftData'da kaydedilir |
| F2 | Natal Harita Hesaplama | P0 | Swiss Ephemeris ile gezegen konumları | - 10 gezegen hesaplanır<br>- 12 ev sistemi<br>- Test edilmiş doğruluk |
| F3 | Günlük Transit Gösterimi | P0 | Bugün aktif 3 önemli transit | - Doğru hesaplanır<br>- Görsel gösterim<br>- İsim + açıklama |
| F4 | AI Yorum (2 Ekol) | P0 | OpenAI API ile Batı + Evrim yorumu | - API çağrı çalışır<br>- 2 farklı yorum<br>- Türkçe çıktı |
| F5 | Liquid Glass UI Temel | P0 | GlassCard, GlassButton, EnergyOrb | - 3 component hazır<br>- Animasyonlar çalışır<br>- iOS 15+ uyumlu |
| F6 | Cache Sistemi | P1 | 24 saat AI yorum cache | - Offline çalışır<br>- 24 saat sonra yenilenir<br>- Manuel yenileme opsiyonu |

### 6.2 Phase 2 Özellikleri (v1.5 - 4-6 Hafta)

| ID | Özellik | Öncelik | Açıklama |
|----|---------|---------|----------|
| F7 | Zaman Tüneli | P1 | Geçmiş 1 yıl transitlerini geriye sar |
| F8 | "Benim Ekolüm" | P1 | Kullanıcı tercihlerini öğren, öner |
| F9 | Açı Sözlüğü | P2 | Tap-to-learn açı referansları |
| F10 | Bildirimler | P1 | Günlük enerji hatırlatması |

### 6.3 Phase 3 Özellikleri (v2.0 - 8-12 Hafta)

| ID | Özellik | Öncelik | Açıklama |
|----|---------|---------|----------|
| F11 | Tarihsel Figürler | P2 | "Bu açıyı kim yaşadı?" özelliği |
| F12 | Sineri Haritası | P2 | İlişki uyumu analizi (2 harita) |
| F13 | Ekol Mağazası | P3 | Geleneksel, Uranian ekol satın alma |
| F14 | Yedekleme | P2 | iCloud sync, cihaz değiştirme |

---

## 7. Kullanıcı Hikayeleri

### Epic 1: Onboarding

| ID | Hikaye | Kabul Testi |
|----|--------|-------------|
| US1 | Kullanıcı olarak doğum bilgilerimi girebilmek istiyorum, böylece kişisel haritam oluşturulabilir. | Form validasyonu, lokasyon seçimi, kaydetme |
| US2 | Kullanıcı olarak OpenAI API key'imi girebilmek istiyorum, böylece AI yorumları alabilirim. | Key validasyonu, Keychain'de güvenli saklama |

### Epic 2: Günlük Deneyim

| ID | Hikaye | Kabul Testi |
|----|--------|-------------|
| US3 | Kullanıcı olarak bugünkü aktif enerjilerimi görmek istiyorum, böylece güne hazırlıklı başlarım. | 3 transit gösterimi, AI yorumları |
| US4 | Kullanıcı olarak farklı ekol yorumlarını karşılaştırmak istiyorum, böylece bana en çok rezonans edeni bulurum. | 2 ekol yan yana, "bana uydu" butonu |
| US5 | Kullanıcı olarak internet olmadan da cached yorumlarımı görmek istiyorum. | Offline mod çalışır |

### Epic 3: Keşif

| ID | Hikaye | Kabul Testi |
|----|--------|-------------|
| US6 | Kullanıcı olarak geçmiş transitlerimi görmek istiyorum, böylece "o dönem neden böyleydi" soruma yanıt bulurum. | Zaman tüneli slider, geçmiş yorumlar |
| US7 | Kullanıcı olarak bir açının ne anlama geldiğini öğrenmek istiyorum. | Tap-to-learn açılır pencere |

---

## 8. Teknik Gereksinimler

### 8.1 Platform & Stack

| Katman | Gereksinim |
|--------|------------|
| OS | iOS 17.0+ |
| Dil | Swift 5.9+ |
| UI Framework | SwiftUI |
| Database | SwiftData |
| AI | OpenAI API |
| Astroloji Engine | Swiss Ephemeris (SPM) |

### 8.2 Performans Gereksinimleri

| Metrik | Hedef |
|--------|-------|
| Uygulama Açılışı | < 2 saniye |
| İlk Yorum Alma | < 10 saniye (API dahil) |
| Cache Hit | < 1 saniye |
| Crash-Free Session | %99+ |
| App Size | < 50 MB |

### 8.3 Güvenlik Gereksinimleri

| Gereksinim | Açıklama |
|------------|----------|
| API Key Storage | iOS Keychain ile şifreli saklama |
| Kullanıcı Verisi | SwiftData encrypted (opsiyonel) |
| Network | HTTPS zorunlu, certificate pinning |
| Privacy | App Tracking Transparency, veri paylaşımı yok |

### 8.4 API Gereksinimleri (OpenAI)

| Endpoint | Method | Açıklama |
|----------|--------|----------|
| /v1/chat/completions | POST | AI yorum alma |
| Model | gpt-4o-mini (önerilen) | Maliyet optimizasyonu |
| Rate Limit | Kullanıcı başına 10 çağrı/gün | Maliyet kontrolü |
| Timeout | 30 saniye | UX koruması |

### 8.5 Offline Strateji

| Veri Tipi | Strateji |
|-----------|----------|
| Doğum Bilgileri | Lokal (SwiftData) |
| Natal Harita | Lokal (hesaplanmış) |
| Transitler | Lokal (hesaplanmış) |
| AI Yorumları | Lokal kaydedilecek |
| Ekol Tercihleri | Lokal |

---

## 9. Tasarım Gereksinimleri

### 9.1 Tasarım Dili: Liquid Glass

| Özellik | Tanım |
|---------|-------|
| Stil | Şeffaf katmanlar, blur efektleri, soft gradientler |
| Renkler | Mor, mavi, pembe tonları (mistik/modern) |
| Tipografi | SF Pro Display, clean ve okunabilir |
| Animasyon | Smooth, akıcı, enerji hissi veren |

### 9.2 Temel Component'ler

| Component | Kullanım |
|-----------|----------|
| GlassCard | İçerik konteyner, transit kartları |
| GlassButton | CTA butonları, aksiyonlar |
| EnergyOrb | Enerji göstergesi, görsel highlight |
| GlassNav | Tab bar, navigation |

### 9.3 Ekran Listesi (MVP)

| Ekran | Açıklama |
|-------|----------|
| Onboarding | İlk açılış, değer önermesi |
| BirthDataInput | Doğum bilgisi formu |
| APIKeyInput | OpenAI key girişi |
| Home | Bugünkü enerjilerim (ana ekran) |
| TransitDetail | Detaylı transit + ekol yorumları |
| Settings | Profil, API key, tercihler |

---

## 10. Başarı Metrikleri

### 10.1 KPI'lar (Key Performance Indicators)

| Kategori | Metrik | Hedef (3 Ay) | Hedef (12 Ay) |
|----------|--------|--------------|---------------|
| Edinme | İndirme Sayısı | 1,000 | 10,000 |
| Aktivasyon | Onboarding Tamamlama | %70+ | %80+ |
| Engagement | DAU/MAU | %35+ | %45+ |
| Retention | D1 Retention | %50+ | %60+ |
| Retention | D7 Retention | %40+ | %50+ |
| Retention | D30 Retention | %25+ | %35+ |
| Monetizasyon | API Key Girişi | %60+ | %75+ |
| Kalite | App Store Rating | 4.3+ | 4.5+ |

### 10.2 "İçgörü Anı" Takibi

plaintext

İçgörü Anı = Kullanıcı "Bana Uydu" butonuna bastığında
Goal: Kullanıcı başına haftada 5+ içgörü anı



### 10.3 Teknik Metrikler

| Metrik | Hedef |
|--------|-------|
| Crash-Free Session | %99+ |
| API Success Rate | %98+ |
| Cache Hit Rate | %60+ |
| Ortalama Session Süresi | 3+ dakika |

---

## 11. Zaman Çizelgesi

### Phase 1: MVP (Hafta 1-3)

| Hafta | Sprint Goal | Deliverables |
|-------|-------------|--------------|
| W1 | Proje Kurulumu + Onboarding | Xcode proje, SwiftData modeller, BirthDataInput ekranı |
| W2 | Astroloji Engine + AI | Swiss Ephemeris, OpenAI client, prompt template'leri |
| W3 | UI + Entegrasyon | Liquid Glass components, Home ekranı, TestFlight |

MVP Launch: Hafta 3 sonu (TestFlight, 5 beta kullanıcı)

### Phase 2: v1.5 (Hafta 4-8)

| Hafta | Sprint Goal | Deliverables |
|-------|-------------|--------------|
| W4-5 | Zaman Tüneli + Cache | Geçmiş transitler, cache iyileştirme |
| W6 | Ekol Öğrenme | "Benim Ekolüm" algoritması |
| W7 | Açı Sözlüğü + Bildirimler | Referans ekranı, push notification |
| W8 | Test + App Store Hazırlık | Bug fix, ASO, screenshot |

v1.5 Launch: Hafta 8 sonu (App Store public)

### Phase 3: v2.0 (Hafta 9-16)

| Hafta | Sprint Goal | Deliverables |
|-------|-------------|--------------|
| W9-11 | Tarihsel Figürler | Veritabanı, eşleştirme algoritması |
| W12-14 | Sineri Haritası | 2 harita karşılaştırma, UI |
| W15-16 | Yedekleme + Polish | iCloud sync, final test |

v2.0 Launch: Hafta 16 sonu

---

## 12. Riskler ve Bağımlılıklar

### 12.1 Riskler

| Risk | Olasılık | Etki | Mitigasyon |
|------|----------|------|------------|
| R1: OpenAI API maliyeti yüksek | Orta | Yüksek | GPT-4o-mini kullan, cache, batch request |
| R2: Swiss Ephemeris entegrasyonu zor | Orta | Orta | Alternatif library araştır (AstroKit) |
| R3: App Store onayı astroloji için zor | Düşük | Orta | Wellness/Entertainment kategori, tıbbi iddia yok |
| R4: Kullanıcılar API key girmekten çekinir | Orta | Yüksek | Güvenlik dokümantasyonu, BYOK avantajı anlat |
| R5: Liquid Glass performansı düşük | Orta | Orta | Eski cihazlarda fallback, optimizasyon |
| R6: Astroloji hesaplamaları hatalı | Düşük | Yüksek | Test suite, astrolog danışmanlık |

### 12.2 Bağımlılıklar

| Bağımlılık | Tip | Durum |
|------------|-----|-------|
| OpenAI API | External | Aktif, API key gerekli |
| Swiss Ephemeris | External Library | SPM mevcut |
| iOS 15+ | Platform | Hedef kitle %85+ uyumlu |
| Apple Developer Account | Platform | Gerekli (App Store için) |

---

## 13. Açık Sorular

| ID | Soru | Karar Verilmesi Gereken | Sahibi |
|----|------|------------------------|--------|
| Q1 | Uygulama adı ne olacak? | Branding | Ürün Sahibi |
| Q2 | Monetizasyon modeli (freemium detayları)? | İş modeli | Ürün Sahibi |
| Q3 | Hangi astroloji ekolleri MVP'de? | Batı + Evrim önerildi | Ürün Sahibi |
| Q4 | Android versiyonu planı? | Flutter mı, native mi? | Teknik Lead |
| Q5 | Astrolog danışmanlığı alınacak mı? | Doğruluk için | Ürün Sahibi |
| Q6 | Kullanıcı API key yerine abonelik mi? | BYOK vs subscription | İş modeli |

---

## 📎 Ekler

### Ek A: Prompt Template Örnekleri

Batı Astrolojisi Prompt:
plaintext

Sen modern Batı astrolojisi uzmanısın. Psikolojik astroloji yaklaşımını kullan.
Kullanıcıya astroloji terminolojisini açıklayarak anlat.
Carl Jung, Liz Greene, Donna Cunningham referans al.

Kullanıcı: [doğum bilgileri]
Transit: [gezegen, açı, ev]

Yorum formatı:
1. Bu enerji ne hissettirir? (2-3 cümle)
2. Bugün buna nasıl yaklaşabilirsin? (pratik öneri)
3. Fırsat veya uyarı (tek cümle)

Ton: Sıcak, içgörü dolu, yargılayıcı değil, güçlendirici



### Ek B: SwiftData Model Şeması

plaintext

User
├── id: UUID
├── name: String
├── createdAt: Date
├── settings: UserSettings
├── birthData: BirthData (1:1)
└── cachedTransits: [CachedTransit] (1:N)

BirthData
├── date: Date
├── time: DateComponents
├── latitude: Double
├── longitude: Double
├── city: String
└── timezone: String

CachedTransit
├── id: UUID
├── date: Date
├── planet: String
├── aspect: String
├── house: Int
├── interpretation: String
├── ekol: String
└── expiresAt: Date



### Ek C: Renk Paleti

| Renk | Hex | Kullanım |
|------|-----|----------|
| Liquid Purple | #7B61FF | Primary accent |
| Liquid Blue | #4FB5F7 | Secondary accent |
| Liquid Pink | #FF6B9D | Highlight |
| Liquid Gold | #FFD93D | Special events |
| Glass White | rgba(255,255,255,0.15) | Card background |
| Dark Background | #0D0D1A | Ana arka plan |

---

## ✅ Onaylar

| Rol | İsim | Tarih | İmza |
|-----|------|-------|------|
| Ürün Sahibi | | | |
| Teknik Lead | | | |
| Tasarım Lead | | | |

---

Bu doküman canlıdır ve sprint'ler boyunca güncellenecektir.
