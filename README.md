# 🍔 Burger House — Flutter + SQLite

Burger House is a sample mobile food ordering app built with Flutter that stores its data in a local SQLite database.

The app brings together a customer flow for browsing products, managing a cart, choosing delivery, and placing orders, along with an admin panel for managing products and orders.

> This project was built for learning and portfolio purposes. It does not integrate with a real payment service or a remote server.

## ✨ Features

### 👤 Customer Features

- Burger, fries, drink, and sauce categories
- Product browsing by category
- Product details screen
- Quantity selection when adding items to the cart
- Increase or decrease item quantities in the cart
- Remove individual items or clear the cart
- Automatic order total calculation
- Delivery to an address or **Pickup**
- Card on delivery, cash on delivery, and demo online card options
- Form validation
- Order storage in the SQLite database
- Order history
- Order details

### 🛠️ Admin Panel

- Sign in with an admin account stored in SQLite
- Dashboard showing:
    - Number of active products
    - Total number of orders
    - Number of active orders
    - Total revenue
- Add new products
- Edit existing products
- Activate or deactivate products
- Filter products by category
- Filter orders by status
- View order details
- Update order status

Order statuses:

- Received
- Preparing
- Out for delivery
- Delivered
- Canceled

## 🧰 Tech Stack

- **Flutter**
- **Dart**
- **SQLite**
- **sqflite**
- **path**
- **Material Design**

The project uses the following Dart SDK version range:

```text
>=3.5.0 <4.0.0
```

Core dependencies:

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  sqflite: ^2.4.2
  path: ^1.9.1
```

## 🗄️ Database

The app automatically creates the SQLite database `burger_house.db` on first launch.

Database tables:

| Table | Description |
|---|---|
| `products` | Product name, description, category, price, and active status |
| `orders` | Customer, delivery, payment, total amount, and order status |
| `order_items` | Individual product line items in an order |
| `admins` | Demo admin account details |

The app creates each order in a transaction. The order header is stored in `orders` and its line items in `order_items`.

## 🔐 Demo Admin Sign-In

```text
Username: admin
Password: 1234
```

> The admin credentials are stored in local SQLite for demonstration purposes only. A production application should use password hashing and secure authentication.

## 💳 Payments

The `Online Kart` (Online Card) option provides form validation for demonstration purposes only.

The app does not store card numbers, expiration dates, or CVVs in SQLite or send them to a real payment provider. **Use sample test data only. Do not enter real card or personal contact information.**

## 📁 Project Structure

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

## 🚀 Setup and Running

Clone the repository:

```bash
git clone https://github.com/yusa447/burger_house.git
```

Open the project directory:

```bash
cd burger_house
```

Check your Flutter SDK and Android SDK installations:

```bash
flutter doctor
```

Install the Flutter packages:

```bash
flutter pub get
```

Check the available devices:

```bash
flutter devices
```

Select an Android emulator or a physical Android device and run the app:

```bash
flutter run
```

### Android Studio

1. Open the project in Android Studio.
2. Select an **Android Emulator** or a physical Android device from the top menu.
3. Run `lib/main.dart`.

> The project targets Android. Select an Android emulator instead of **Windows (desktop)** in the device picker.

## 🧪 Testing

The project includes a sample unit test for the `Product` model's SQLite map conversion.

Run the tests:

```bash
flutter test
```

## 🧠 Application Flow

```text
Home
   │
   ├── Product Categories
   │      └── Product Details
   │             └── Add to Cart
   │
   ├── Cart
   │      └── Delivery and Payment
   │             └── Place Order
   │                    └── SQLite
   │
   ├── Order History
   │
   └── Admin Sign-In
          └── Admin Dashboard
                 ├── Product Management
                 └── Order Management
```

## 📌 Notes

- The app stores data in an on-device SQLite database.
- It uses no Firebase, external backend, or remote database.
- The app automatically creates sample products on launch.
- State management uses the `ChangeNotifier`-based `AppState` / `AppScope` structure.
- The app uses a predominantly dark Material interface.

## 👨‍💻 Development Goals

This project demonstrates hands-on experience with:

- Building Flutter screens
- Organizing widgets
- Managing state
- Validating forms
- Performing SQLite CRUD operations
- Using transactions
- Building a mobile ordering flow
- Developing an admin panel with local demo sign-in

**Project period:** September 16–30, 2026.
