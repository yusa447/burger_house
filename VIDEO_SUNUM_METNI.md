# 5 Dakikalık Video Sunum Akışı

## 0:00 - 0:30 Tanıtım

- Ad soyad
- Öğrenci numarası
- Ders: EFC304 Mobil Uygulama Tasarımı ve Geliştirme
- Öğretim elemanının adı
- Proje konusu: Flutter ve SQLite ile Burger House sipariş sistemi

## 0:30 - 2:20 Uygulamanın Çalışır Hâli

1. Ana sayfada hamburger, patates, içecek ve sos sekmelerini gösterin.
2. Bir ürünün detayına girin, adet seçip sepete ekleyin.
3. Sepette miktarı artırıp azaltın.
4. Siparişi onaylayın; iletişim, teslimat ve ödeme bilgilerini doldurun.
5. Boş veya hatalı alan bırakarak hata kontrolünü gösterin.
6. Ödemeyi tamamlayıp sipariş numarasını gösterin.

## 2:20 - 3:30 Admin Paneli

1. Admin paneline `admin / 1234` ile giriş yapın.
2. Dashboard istatistiklerini gösterin.
3. Ürün yönetiminde ürün ekleme/düzenleme ve aktif-pasif işlemini gösterin.
4. Sipariş yönetiminde yeni siparişin durumunu “Hazırlanıyor” veya “Teslim Edildi” yapın.

## 3:30 - 5:00 Kod ve Proje Düzeni

- `lib/models`: veri modelleri
- `lib/database/database_helper.dart`: SQLite tabloları, başlangıç verileri ve CRUD kodları
- `lib/state`: sepet durum yönetimi
- `lib/screens`: müşteri ekranları
- `lib/screens/admin`: admin ekranları
- `lib/widgets`: tekrar kullanılan widget'lar
- Sipariş kaydının transaction ile `orders` ve `order_items` tablolarına yazıldığını açıklayın.
- Kart bilgilerinin güvenlik amacıyla veritabanına kaydedilmediğini belirtin.
