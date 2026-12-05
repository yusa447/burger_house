# 🍔 Burger House — Flutter + SQLite

Burger House, Flutter ile geliştirilmiş ve verilerini yerel SQLite veritabanında saklayan örnek bir mobil yemek sipariş uygulamasıdır.

Uygulama; müşteri tarafında ürün listeleme, sepet, teslimat ve sipariş oluşturma akışını; admin tarafında ise ürün ve sipariş yönetimini tek proje içinde sunar.

> Bu proje eğitim ve portföy amacıyla geliştirilmiştir. Gerçek bir ödeme servisi veya uzak sunucu entegrasyonu içermez.

## ✨ Özellikler

### 👤 Müşteri Tarafı

- Hamburger, patates, içecek ve sos kategorileri
- Kategori bazlı ürün listeleme
- Ürün detay ekranı
- Ürün adedi seçerek sepete ekleme
- Sepette ürün miktarı artırma / azaltma
- Sepetten ürün silme ve sepeti temizleme
- Toplam sipariş tutarının otomatik hesaplanması
- Adrese teslim veya **Gel-Al** seçeneği
- Kapıda kart, kapıda nakit ve demo online kart seçenekleri
- Form doğrulamaları
- Siparişin SQLite veritabanına kaydedilmesi
- Sipariş geçmişinin görüntülenmesi
- Sipariş detaylarının görüntülenmesi

### 🛠️ Admin Paneli

- SQLite üzerinde tutulan admin hesabıyla giriş
- Dashboard üzerinden:
    - Aktif ürün sayısı
    - Toplam sipariş sayısı
    - Aktif sipariş sayısı
    - Toplam ciro
- Yeni ürün ekleme
- Mevcut ürünü düzenleme
- Ürünü aktif / pasif yapma
- Ürünleri kategoriye göre filtreleme
- Siparişleri duruma göre filtreleme
- Sipariş detaylarını görüntüleme
- Sipariş durumunu güncelleme

Sipariş durumları:

- Alındı
- Hazırlanıyor
- Yola Çıktı
- Teslim Edildi
- İptal Edildi

## 🧰 Kullanılan Teknolojiler

- **Flutter**
- **Dart**
- **SQLite**
- **sqflite**
- **path**
- **Material Design**

Proje Dart SDK için aşağıdaki sürüm aralığını kullanır:

```text
>=3.5.0 <4.0.0
```

Temel bağımlılıklar:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  sqflite: ^2.4.2
  path: ^1.9.1
```

## 🗄️ Veritabanı

Uygulama ilk çalıştırıldığında `burger_house.db` isimli SQLite veritabanı otomatik olarak oluşturulur.

Kullanılan tablolar:

| Tablo | Açıklama |
|---|---|
| `products` | Ürün adı, açıklama, kategori, fiyat ve aktiflik bilgisi |
| `orders` | Müşteri, teslimat, ödeme, toplam tutar ve sipariş durumu |
| `order_items` | Sipariş içerisindeki ürün satırları |
| `admins` | Demo admin kullanıcı bilgileri |

Sipariş oluşturma işlemi transaction içerisinde gerçekleştirilir. Sipariş üst bilgisi `orders`, ürün satırları ise `order_items` tablosuna kaydedilir.

## 🔐 Demo Admin Girişi

```text
Kullanıcı adı: admin
Şifre: 1234
```

> Admin bilgileri yalnızca demo amacıyla yerel SQLite veritabanında tutulmaktadır. Gerçek bir uygulamada parola hashleme ve güvenli kimlik doğrulama kullanılmalıdır.

## 💳 Ödeme Hakkında

`Online Kart` seçeneği yalnızca demo amaçlı form doğrulaması içerir.

Kart numarası, son kullanma tarihi ve CVV bilgileri SQLite veritabanına kaydedilmez ve gerçek bir ödeme sağlayıcısına gönderilmez. **Gerçek kart veya kişisel iletişim bilgileri girmeyin; yalnızca örnek test verileri kullanın.**

## 📁 Proje Yapısı

```text
lib/
├── core/
│   ├── app_theme.dart
│   ├── category_ui.dart
│   └── formatters.dart
│
├── database/
│   └── database_helper.dart
│
├── models/
│   ├── cart_item.dart
│   ├── order_summary.dart
│   └── product.dart
│
├── screens/
│   ├── admin/
│   │   ├── admin_dashboard_screen.dart
│   │   ├── admin_login_screen.dart
│   │   ├── admin_orders_screen.dart
│   │   └── admin_products_screen.dart
│   ├── cart_screen.dart
│   ├── home_screen.dart
│   ├── order_history_screen.dart
│   ├── order_success_screen.dart
│   ├── payment_screen.dart
│   └── product_detail_screen.dart
│
├── state/
│   ├── app_scope.dart
│   └── app_state.dart
│
├── widgets/
│   ├── cart_icon_button.dart
│   ├── order_detail_sheet.dart
│   ├── order_status_badge.dart
│   └── product_card.dart
│
└── main.dart
```

## 🚀 Kurulum ve Çalıştırma

Projeyi bilgisayarınıza klonlayın:

```bash
git clone https://github.com/yusa447/burger_house.git
```

Proje klasörüne girin:

```bash
cd burger_house
```

Önce Flutter SDK ve Android SDK kurulumunu kontrol edin:

```bash
flutter doctor
```

Flutter paketlerini yükleyin:

```bash
flutter pub get
```

Bağlı cihazları kontrol edin:

```bash
flutter devices
```

Ardından Android emülatörünü veya fiziksel Android cihazınızı seçerek uygulamayı çalıştırın:

```bash
flutter run
```

### Android Studio

1. Projeyi Android Studio ile açın.
2. Üst menüden bir **Android Emulator** veya fiziksel Android cihaz seçin.
3. `lib/main.dart` dosyasını çalıştırın.

> Proje Android odaklıdır. Cihaz seçiminde **Windows (desktop)** yerine Android Emulator seçilmelidir.

## 🧪 Test

Projede `Product` modelinin SQLite map dönüşümünü kontrol eden örnek bir unit test bulunmaktadır.

Testleri çalıştırmak için:

```bash
flutter test
```

## 🧠 Uygulama Akışı

```text
Ana Sayfa
   │
   ├── Ürün Kategorileri
   │      └── Ürün Detayı
   │             └── Sepete Ekle
   │
   ├── Sepet
   │      └── Teslimat ve Ödeme
   │             └── Sipariş Oluştur
   │                    └── SQLite
   │
   ├── Sipariş Geçmişi
   │
   └── Admin Girişi
          └── Admin Dashboard
                 ├── Ürün Yönetimi
                 └── Sipariş Yönetimi
```

## 📌 Notlar

- Veriler cihaz üzerindeki SQLite veritabanında tutulur.
- Firebase, harici backend veya uzak veritabanı kullanılmaz.
- Uygulama açıldığında örnek ürünler otomatik olarak oluşturulur.
- State yönetimi proje içinde `ChangeNotifier` tabanlı `AppState` / `AppScope` yapısıyla gerçekleştirilir.
- Proje koyu tema ağırlıklı bir Material arayüz kullanır.

## 👨‍💻 Geliştirme Amacı

Bu proje;

- Flutter ekran geliştirme,
- widget yapısı,
- state yönetimi,
- form validasyonu,
- SQLite CRUD işlemleri,
- transaction kullanımı,
- mobil sipariş akışı,
- admin paneli geliştirme ve yerel demo yönetici girişi

konularını uygulamalı olarak göstermek amacıyla hazırlanmıştır.

**Proje dönemi:** 16–30 Eylül 2026.
