# Rinas Fashion - Phase 1 Flutter Frontend

A Phase 1 university assignment Flutter frontend for a Fashion Store mobile e-commerce application.

## Included

- Splash screen
- Full artwork onboarding screens matching the provided PDF/banner design
- Login screen
- Register screen
- Home screen with categories, banner and featured products
- Product listing with category filter
- Product details screen
- Cart screen with quantity update/remove
- Checkout UI
- Order success screen
- Profile screen using the provided profile photo
- Search screen
- Wishlist screen
- Responsive support for mobile and larger web/tablet screens
- Local dummy data only, no Firebase/backend for Phase 1

## Important Fixes in This Version

- Onboarding logo/image cut-off fixed using full-screen artwork with `BoxFit.contain`
- Uploaded onboarding banner artwork integrated as local assets
- Profile image replaced with the provided user photo
- Pink background style added for auth screens
- Overflow-prone layouts improved with `ListView`, `Wrap`, `LayoutBuilder`, and responsive max width
- Product cards and cart images adjusted to reduce image cropping/cut-off
- Web/tablet navigation improved using `NavigationRail`

## How to Run

```bash
flutter pub get
flutter run
```

For web:

```bash
flutter run -d chrome
```

## Flutter Compatibility

- Flutter SDK 3.19+ recommended
- Dart SDK >= 3.3.0

## Folder Structure

```text
lib/
  core/
  data/
  models/
  providers/
  screens/
  widgets/
assets/
  images/
    banners/
    logo/
    onboarding/
    products/
    profile/
    ui/
```

## Notes

This project is frontend-only for Phase 1. All products, cart data, wishlist data and user data are local dummy data.
