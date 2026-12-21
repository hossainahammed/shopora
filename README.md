# Shopora — Mini Shop Flutter App

A modern, responsive Flutter e-commerce application built with **Feature-First + Clean Architecture**, **GetX**, **http**, and **SharedPreferences**, powered by the public [DummyJSON Products API](https://dummyjson.com/docs/products).

---

## Environment & Versions

- **Flutter:** `3.38.7` (channel `stable`)
- **Dart:** `3.10.7`
- **Target Platform:** Android (iOS & Web compatible)

---

## Live Demo & Release APK

- **Video Walkthrough:** [Watch App Demo on Google Drive](https://drive.google.com/file/d/1svPnp6GkQ1FSxDx-qtSXjVQAEtWcj0Gl/view?usp=sharing)
- **Android Release APK:** [Download `app-release.apk`](https://drive.google.com/file/d/1lvFEFZsFGnr_9mGp6h50KJo4jv11QSmn/view?usp=sharing)
- **Public Repository:** [github.com/hossainahammed/shopora](https://github.com/hossainahammed/shopora)

---

## Features Implemented

### Core Requirements
- **Product Catalog (Home):** 2-column responsive product grid displaying thumbnail, title, `$` USD price, discount percentage, and rating. Loads **10 items at a time** (`limit=10&skip=0`) with automatic infinite-scroll pagination near the bottom and pull-to-refresh.
- **Featured Promo Carousel & Latest Arrivals:** Editorial showcase sections dynamically populated from the loaded product list.
- **Debounced Search:** Real-time search bar with a **400 ms debounce** calling `GET /products/search?q={text}`.
- **Category Filter:** Horizontal scrollable circular category bar loaded from `GET /products/categories` with an `"All"` option and a `"See all"` top sheet; selecting a category filters via `GET /products/category/{slug}`.
- **Product Details:** Swipeable `PageView` image gallery with dot indicators and page counter, title, brand, rating, `availabilityStatus` & stock badge, full description, **discounted price** calculated from `discountPercentage` with the original price struck through, **Shipping & Warranty** highlights (`shippingInformation`, `warrantyInformation`, `returnPolicy`), and **Customer Reviews** (`reviewerName`, star rating, date, `comment`). Refreshes fresh product data via `GET /products/{id}`.
- **Shopping Cart & Favourites:** `"Add to Cart"` on Product Details, live reactive cart item count badge on the AppBar and bottom navbar, `+` / `−` quantity controls, remove action, favourite save button, line totals, and grand total.
- **Cart & Favourites Persistence:** Serialized in `shared_preferences` so cart items and saved favourites survive app restarts.
- **Checkout Summary & Order Success:** Displays itemized order summary, subtotal, fixed **`$5.00` delivery charge**, and grand total. Tapping `"Place Order"` records the order in Profile history, clears the cart (and local storage), and navigates to an animated confirmation screen.
- **Complete UI States:** Shimmer loading skeletons, empty states, server/network error states with **Retry**, and dedicated **No-Internet** state detection + pull-to-refresh.

### Bonus & Polish
- **Persisted Light & Dark Theme Toggle:** Luxury Warm Ivory & Espresso Day Mode and Obsidian & Emerald Night Mode persisted via `shared_preferences`.
- **Hero Animation:** Smooth `Hero` transition from the product grid card thumbnail into the Product Details image gallery.
- **Cached Network Images & Shimmer Placeholders:** `cached_network_image` paired with theme-aware `shimmer` loading skeletons.
- **Animated Splash Screen & Dedicated App Icon:** Centered animated Shopora splash screen and custom luxury app icon installed across Android launcher densities.
- **Top-Positioned Notifications & Popups:** All snackbars, dialogs, and modal sheets slide cleanly from the top so they never collide with the curved floating bottom navigation bar.
- **Color-Coded Debug API Logger:** Debug-only ANSI terminal logger (cyan requests, green `2xx` responses with timing & JSON preview, red error/rejected responses).
- **Automated Tests:** 10 unit tests (model parsing, pricing, cart totals, `$5` delivery logic, `SharedPreferences` persistence, currency formatter, debouncer) + 4 widget tests (14 total).

---

## State Management Choice: GetX

**Why GetX was chosen:**
1. **Clean reactive UI with minimal boilerplate:** `Rx` observables (`RxList`, `RxBool`, `RxnString`) paired with scoped `Obx(...)` widgets rebuild only the exact UI subtree that changes (e.g. cart badge, theme icon, favorite heart, or product list).
2. **Built-in Dependency Injection (`Bindings`):** Keeps Clean Architecture layers cleanly decoupled — repositories and data sources are injected via `InitialBinding` and `ProductDetailBinding`, making it effortless to swap real implementations with fakes in unit/widget tests.
3. **Lightweight Route Management:** Named routes (`AppRoutes` / `AppPages`) with route-scoped controller lifecycles (`ProductDetailBinding`) ensure controllers, `ScrollController`, `PageController`, and `Debouncer` timers are automatically disposed.

---

## Folder Structure (Feature-First + Clean Architecture)

```text
lib/
├── main.dart
├── app.dart
├── app/
│   ├── bindings/
│   │   └── initial_binding.dart
│   ├── routes/
│   │   ├── app_pages.dart
│   │   └── app_routes.dart
│   ├── shell/
│   │   ├── main_shell_controller.dart
│   │   └── main_shell_screen.dart
│   └── theme/
│       ├── app_colors.dart
│       ├── app_theme.dart
│       └── theme_controller.dart
├── core/
│   ├── constants/
│   │   ├── api_constants.dart
│   │   └── app_constants.dart
│   ├── error/
│   │   └── exceptions.dart
│   ├── network/
│   │   ├── api_client.dart
│   │   └── api_logger.dart
│   ├── storage/
│   │   └── local_storage_service.dart
│   ├── utils/
│   │   ├── app_notifier.dart
│   │   ├── currency_formatter.dart
│   │   └── debouncer.dart
│   └── widgets/
│       ├── animated_tap_scale.dart
│       ├── app_cached_image.dart
│       ├── app_state_views.dart
│       ├── bottom_nav_bar.dart
│       ├── shimmer_placeholders.dart
│       └── theme_toggle_button.dart
└── features/
    ├── splash/
    │   └── presentation/screens/splash_screen.dart
    ├── products/
    │   ├── data/
    │   │   ├── datasources/product_remote_datasource.dart
    │   │   ├── models/{product_model,category_model,paginated_products_model}.dart
    │   │   └── repositories/product_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/{product,category,paginated_products}.dart
    │   │   └── repositories/product_repository.dart
    │   └── presentation/
    │       ├── bindings/product_detail_binding.dart
    │       ├── controllers/{product_list_controller,product_detail_controller}.dart
    │       ├── screens/{product_list_screen,product_detail_screen}.dart
    │       └── widgets/{cart_badge_button,category_chips_bar,featured_promo_card,latest_arrivals_section,product_card,product_image_gallery,product_search_bar}.dart
    ├── cart/
    │   ├── data/
    │   │   ├── datasources/cart_local_datasource.dart
    │   │   ├── models/cart_item_model.dart
    │   │   └── repositories/cart_repository_impl.dart
    │   ├── domain/
    │   │   ├── entities/cart_item.dart
    │   │   └── repositories/cart_repository.dart
    │   └── presentation/
    │       ├── controllers/cart_controller.dart
    │       ├── screens/cart_screen.dart
    │       └── widgets/{cart_item_tile,cart_summary_bar}.dart
    ├── checkout/
    │   └── presentation/
    │       ├── screens/{checkout_screen,order_success_screen}.dart
    │       └── widgets/order_summary_card.dart
    ├── favorites/
    │   └── presentation/controllers/favorites_controller.dart
    └── profile/
        └── presentation/
            ├── controllers/profile_controller.dart
            └── screens/profile_screen.dart
```

---

## API Endpoints Integrated

| Endpoint | Purpose |
|---|---|
| `GET https://dummyjson.com/products?limit=10&skip=0` | Paginated product catalog |
| `GET https://dummyjson.com/products/search?q={text}` | 400 ms debounced product search |
| `GET https://dummyjson.com/products/categories` | All product categories |
| `GET https://dummyjson.com/products/category/{slug}` | Products filtered by category |
| `GET https://dummyjson.com/products/{id}` | Live product details |

---

## How to Run

No extra configuration or API keys are required:

```bash
git clone https://github.com/hossainahammed/shopora.git
cd shopora
flutter pub get
flutter run
```

### Run Analysis & Tests

```bash
flutter analyze
flutter test
```

### Build Release APK

```bash
flutter build apk --release
```

Output APK path: `build/app/outputs/flutter-apk/app-release.apk`

---

## Video Walkthrough & Screenshots (Day Mode & Night Mode)

> **Video Walkthrough:** [Watch the Full App Walkthrough on Google Drive](https://drive.google.com/file/d/1svPnp6GkQ1FSxDx-qtSXjVQAEtWcj0Gl/view?usp=sharing)  
> **Release APK:** [Download `app-release.apk`](https://drive.google.com/file/d/1lvFEFZsFGnr_9mGp6h50KJo4jv11QSmn/view?usp=sharing)

### 1. Home Screen — Categories, Promo Banner & Latest Arrivals

| Day Mode (Warm Ivory & Espresso) | Night Mode (Obsidian & Emerald) |
| :---: | :---: |
| <img src="docs/screenshots/home_light.png" alt="Home Screen Day Mode" width="260" /> | <img src="docs/screenshots/home_dark.png" alt="Home Screen Night Mode" width="260" /> |

### 2. Product Catalog — 2-Column Grid with Quick Add & Favourites

| Day Mode | Night Mode |
| :---: | :---: |
| <img src="docs/screenshots/catalog_light.png" alt="Product Grid Day Mode" width="260" /> | <img src="docs/screenshots/catalog_dark.png" alt="Product Grid Night Mode" width="260" /> |

### 3. Product Details — Swipeable Gallery, Discount, Shipping, Warranty & Reviews

| Day Mode | Night Mode |
| :---: | :---: |
| <img src="docs/screenshots/details_light.png" alt="Product Details Day Mode" width="260" /> | <img src="docs/screenshots/details_dark.png" alt="Product Details Night Mode" width="260" /> |
| <img src="docs/screenshots/details_reviews_light.png" alt="Product Details Reviews Day Mode" width="260" /> | <img src="docs/screenshots/details_reviews_dark.png" alt="Product Details Reviews Night Mode" width="260" /> |

### 4. Shopping Cart — Quantity Controls, Favourites & Totals

| Day Mode | Night Mode |
| :---: | :---: |
| <img src="docs/screenshots/cart_light.png" alt="Shopping Cart Day Mode" width="260" /> | <img src="docs/screenshots/cart_dark.png" alt="Shopping Cart Night Mode" width="260" /> |

### 5. Checkout Summary — Subtotal, Fixed $5.00 Delivery & Place Order

| Day Mode | Night Mode |
| :---: | :---: |
| <img src="docs/screenshots/checkout_light.png" alt="Checkout Summary Day Mode" width="260" /> | <img src="docs/screenshots/checkout_dark.png" alt="Checkout Summary Night Mode" width="260" /> |

### 6. Profile — Settings, Saved Favourites, Order History & Theme Toggle

| Day Mode | Night Mode |
| :---: | :---: |
| <img src="docs/screenshots/profile_light.png" alt="Profile Screen Day Mode" width="260" /> | <img src="docs/screenshots/profile_dark.png" alt="Profile Screen Night Mode" width="260" /> |





