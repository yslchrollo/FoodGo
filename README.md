# FoodGo: A Mobile-Based School Food Ordering System

A Flutter mobile application that enables students and school personnel to order food from participating campus canteen vendors with classroom delivery or express pickup — paying by cash on delivery.

## Project Overview

FoodGo is a complete food ordering system built for a school campus environment with three user roles:

| Role | Description |
|------|-------------|
| **Customer (Student/Staff)** | Browse vendors, order food, track delivery status |
| **Vendor (Canteen Operator)** | Manage menu products, receive & fulfill orders |
| **Administrator** | Monitor users, vendors, products, and all orders |

## Technologies Used

- **Flutter & Dart (`^3.14.0`)** — Cross-platform mobile UI framework (`material_ui: ^1.1.0`, `cupertino_icons: ^1.0.8`)
- **Firebase Core (`^5.2.0`)** — Firebase initialization wrapper (`lib/services/firebase_service.dart`)
- **Firebase Authentication (`^7.1.0`)** — Email/password login, student registration, and email verification
- **Firebase Cloud Firestore (`^7.2.0`)** — Cloud NoSQL database with real-time `.snapshots()` listeners for `users`, `vendors`, `products`, and `orders`
- **Firebase Storage (`^14.1.0`) & Image Picker (`^1.2.4`)** — Gallery image upload to Firebase Storage, custom image URLs, and bundled asset fallback via `ImageSelector` and `FoodImage`
- **Provider (`^6.1.5+1`)** — Centralized state management (`AppState` via `ChangeNotifierProvider`)
- **Intl (`^0.20.3`)** — Date and time formatting for order tracking and history

## How to Run

### Prerequisites

1. Flutter SDK 3.50+ installed and in PATH
2. Android Studio with an Android emulator (API 23+)
3. (Optional) Firebase project — the app runs in **local demo mode** without Firebase

### Quick Start

```bash
# 1. Get dependencies
flutter pub get

# 2. Launch your Android emulator
flutter emulators --launch Medium_Phone_API_37.0

# 3. Run the app
flutter run
```

Register a student account using a `@gmail.com` or university email (`.edu` / `.edu.ph`) and Student/Employee ID, or sign in with an administrator-registered vendor or admin account.

## Firebase Setup

Android Firebase is configured via `android/app/google-services.json` (project `fir-crud-rodrigo`, `applicationId: com.rodrigo.task10_firebase_crud`) and the `com.google.gms.google-services` Gradle plugin.

To use your own Firebase project:

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable **Email/Password** authentication
3. Create a **Cloud Firestore** database and **Firebase Storage** bucket
4. Register an Android app matching `applicationId` in `android/app/build.gradle.kts`
5. Download `google-services.json` and place it in `android/app/`
6. Deploy the Firestore security rules from `firestore.rules`

When Firebase is configured, the app automatically uses Firestore and Firebase Storage for all data operations. On platforms without Firebase configuration, the app falls back to local in-memory sample data.

## Project Structure

```
lib/
├── main.dart                     # App entry point
├── core/
│   ├── constants/
│   │   └── school_locations.dart # Delivery locations & food categories
│   └── theme/
│       └── app_theme.dart        # App-wide colors, typography, components
├── models/
│   ├── user_model.dart           # AppUser with role-based enum
│   ├── vendor_model.dart         # Vendor / canteen stall
│   ├── product_model.dart        # FoodProduct
│   ├── cart_item_model.dart      # CartItem
│   └── order_model.dart          # FoodOrder with OrderStatus enum
├── providers/
│   └── app_state.dart            # Central state: auth, cart, orders, CRUD
├── services/
│   ├── firebase_service.dart     # Firebase initialization wrapper
│   └── seed_data.dart            # Sample vendors, products, orders
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── customer/
│   │   ├── customer_shell.dart           # Bottom nav container
│   │   ├── customer_home_screen.dart     # Home with vendors & products
│   │   ├── food_categories_screen.dart   # Category grid
│   │   ├── food_menu_screen.dart         # Searchable product listing
│   │   ├── vendor_details_screen.dart    # Vendor info + menu
│   │   ├── product_details_screen.dart   # Product detail + add to cart
│   │   ├── cart_screen.dart              # Shopping cart
│   │   ├── checkout_screen.dart          # Contact, location, summary
│   │   ├── delivery_location_screen.dart # School location picker
│   │   ├── order_confirmation_screen.dart
│   │   ├── order_tracking_screen.dart    # Step-by-step status tracker
│   │   ├── order_history_screen.dart
│   │   └── customer_profile_screen.dart
│   ├── vendor/
│   │   ├── vendor_shell.dart
│   │   ├── vendor_dashboard_screen.dart
│   │   ├── vendor_products_screen.dart
│   │   ├── add_edit_product_screen.dart
│   │   ├── vendor_orders_screen.dart
│   │   ├── vendor_order_details_screen.dart
│   │   └── vendor_profile_screen.dart
│   └── admin/
│       ├── admin_shell.dart
│       ├── admin_dashboard_screen.dart
│       ├── admin_users_screen.dart
│       ├── admin_vendors_screen.dart
│       ├── admin_products_screen.dart
│       └── admin_orders_screen.dart
└── widgets/
    ├── food_image.dart           # Asset/network image with placeholder
    ├── product_card.dart         # Reusable food product card
    └── status_badge.dart         # Order status & availability badges
```

## Implemented Features

### Customer Interface
- ✅ Login & Registration with role validation
- ✅ Home screen with vendor carousel, category chips, product grid
- ✅ Food categories with item counts
- ✅ Searchable food menu with category filters
- ✅ Vendor details with full menu listing
- ✅ Product details with quantity selector
- ✅ Shopping cart with quantity adjustment and removal
- ✅ Checkout with contact info, school delivery location, and order summary
- ✅ School delivery location picker (classrooms, buildings, pickup areas)
- ✅ Cash on Delivery / Pickup as payment method
- ✅ Order confirmation screen
- ✅ Order tracking with four-step progress (Pending → Preparing → Out for Delivery → Delivered)
- ✅ Order history
- ✅ Customer profile

### Vendor Interface
- ✅ Vendor dashboard with metrics (pending orders, sales, product count)
- ✅ Open/Close stall toggle
- ✅ Food product management (add, edit, delete)
- ✅ Availability toggle per product
- ✅ Incoming orders list with status filter
- ✅ Order details with customer contact and delivery location
- ✅ Update order status (Pending → Preparing → Out for Delivery → Delivered)

### Administrator Interface
- ✅ Admin dashboard with system-wide metrics
- ✅ User management with activate/deactivate
- ✅ Vendor management with open/close control
- ✅ Food product monitoring
- ✅ Order monitoring with status filter

## Order Statuses

| Status | Description |
|--------|-------------|
| **Pending** | Order received, awaiting vendor confirmation |
| **Preparing** | Vendor is cooking / assembling the order |
| **Out for Delivery** | On the way to the selected school location |
| **Delivered** | Order delivered, cash payment received |

## Payment Method

Cash on Delivery / Pickup only (no online payment gateway — per project scope).

## Project Limitations

As documented in the project scope:
- No GPS tracking
- No online payment gateway
- No complicated delivery tracking system
- Delivery locations are predefined school areas (classrooms, buildings, pickup counters)
- Sample vendors and products are used for demonstration purposes

## Screenshots

Screenshots of the running application are saved in the `screenshots/` directory, organized by role:

### Customer Portal
| Login | Registration | Home | Checkout | Order Tracking |
|---|---|---|---|---|
| ![Login](screenshots/customer/01_login_page.png) | ![Register](screenshots/customer/02_registration_page.png) | ![Home](screenshots/customer/03_home_page.png) | ![Checkout](screenshots/customer/07_checkout.png) | ![Tracking](screenshots/customer/09_order_tracking.png) |

### Vendor & Administrator Portals
| Vendor Dashboard | Vendor Products | Vendor Order Details | Admin Dashboard | Admin Vendors |
|---|---|---|---|---|
| ![Vendor Dashboard](screenshots/vendor/01_vendor_dashboard.png) | ![Vendor Products](screenshots/vendor/02_product_management.png) | ![Order Details](screenshots/vendor/05_order_details.png) | ![Admin Dashboard](screenshots/admin/01_admin_dashboard.png) | ![Admin Vendors](screenshots/admin/03_vendor_management.png) |

```
screenshots/
├── customer/   # Login, Home, Menu, Cart, Checkout, Order Tracking, etc.
├── vendor/     # Dashboard, Products, Add Product, Orders, Order Details
└── admin/      # Dashboard, Users, Vendors, Products, Orders
```

## Documentation

Complete academic project documentation (Chapters 1 and 2) is available in `docs/`:
- `docs/Revised_Chapter_1.docx`
- `docs/Revised_Chapter_2.docx`
- `docs/Complete_Final_Project_Documentation.docx`
- `docs/Complete_Final_Project_Documentation.pdf`

## Author

Red Xavier D. Rodrigo — CCE106/L Final Project (The University of Mindanao)
