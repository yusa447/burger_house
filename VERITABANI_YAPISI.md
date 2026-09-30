# SQLite Veritabanı Yapısı

## products

| Alan | Tip | Açıklama |
|---|---|---|
| id | INTEGER PK | Otomatik ürün numarası |
| name | TEXT | Ürün adı |
| description | TEXT | Ürün açıklaması |
| category | TEXT | burger, patates, icecek veya sos |
| price | REAL | Ürün fiyatı |
| is_active | INTEGER | 1 aktif, 0 pasif |

## orders

| Alan | Tip | Açıklama |
|---|---|---|
| id | INTEGER PK | Otomatik sipariş numarası |
| customer_name | TEXT | Müşteri adı |
| phone | TEXT | Telefon |
| address | TEXT | Adres / şube bilgisi |
| delivery_type | TEXT | Adrese Teslim veya Gel-Al |
| payment_method | TEXT | Seçilen ödeme yöntemi |
| total | REAL | Sipariş toplamı |
| status | TEXT | Sipariş durumu |
| created_at | TEXT | ISO tarih-saat |

## order_items

| Alan | Tip | Açıklama |
|---|---|---|
| id | INTEGER PK | Satır numarası |
| order_id | INTEGER FK | Sipariş numarası |
| product_id | INTEGER | Ürün numarası |
| product_name | TEXT | Sipariş anındaki ürün adı |
| unit_price | REAL | Sipariş anındaki birim fiyat |
| quantity | INTEGER | Adet |
| subtotal | REAL | Satır toplamı |

## admins

| Alan | Tip | Açıklama |
|---|---|---|
| id | INTEGER PK | Admin numarası |
| username | TEXT | Kullanıcı adı |
| password | TEXT | Demo şifresi |
