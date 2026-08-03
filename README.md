# Loop Foundry

<div dir="rtl">

یک بازی اتوماسیون کارخانه با معماری چند لایه و موتور شبیه‌سازی قطعی

[![Flutter](https://img.shields.io/badge/Flutter-3.0.0+-blue.svg)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0.0+-blue.svg)](https://dart.dev)
[![Flame](https://img.shields.io/badge/Flame-1.18.0-green.svg)](https://flame-engine.org)
[![Riverpod](https://img.shields.io/badge/Riverpod-2.5.1-orange.svg)](https://riverpod.dev)

## 🎮 معرفی

Loop Foundry یک بازی اتوماسیون کارخانه است که با استفاده از Flutter و Flame توسعه یافته است. در این بازی، شما باید با طراحی و بهینه‌سازی خطوط تولید، سفارشات مشتریان را تکمیل کنید و کارخانه خود را گسترش دهید.

### ویژگی‌های کلیدی

- **موتور شبیه‌سازی قطعی**: امکان پیش‌بینی و تکرارپذیری کامل شبیه‌سازی
- **رندرینگ صنعتی**: سبک بصری صنعتی با استفاده از موتور بازی Flame
- **مدیریت وضعیت مدرن**: استفاده از Riverpod برای مدیریت وضعیت
- **سیستم Prestige**: بازنشانی کارخانه برای کسب امتیازات تحقیقاتی و باز کردن قابلیت‌های جدید
- **تشخیص گلوگاه**: شناسایی خودکار مشکلات تولید و ارائه پیشنهادات بهینه‌سازی
- **ذخیره‌سازی نسخه‌بندی شده**: سیستم ذخیره/بارگذاری با پشتیبانی از مهاجرت داده‌ها
- **تولید رویه‌ای سفارشات**: ایجاد سفارشات پویا بر اساس پیشرفت بازیکن

## 📦 ساختار پروژه

```
/workspace
├── packages/
│   ├── foundry_sim/          # موتور شبیه‌سازی قطعی
│   │   ├── lib/
│   │   │   ├── src/
│   │   │   │   ├── core/            # انواع اصلی، شبکه، موتور شبیه‌سازی
│   │   │   │   ├── items/           # مدیریت آیتم‌ها
│   │   │   │   ├── machines/        # پردازش ماشین‌آلات
│   │   │   │   ├── economy/         # سیستم اقتصادی
│   │   │   │   └── blueprint/       # سیستم نقشه‌های کارخانه
│   │   │   ├── systems/
│   │   │   │   ├── prestige_system.dart    # سیستم بازنشانی
│   │   │   │   └── bottleneck_detector.dart # تشخیص گلوگاه
│   │   │   ├── data/
│   │   │   │   ├── content_loader.dart     # بارگذاری محتوای بازی
│   │   │   │   └── save_system.dart        # سیستم ذخیره/بارگذاری
│   │   │   └── foundry_sim.dart
│   │   ├── bin/
│   │   │   └── demo.dart                   # دموی متنی
│   │   ├── test/
│   │   │   └── simulation_test.dart
│   │   └── pubspec.yaml
│   │
│   ├── foundry_render/         # موتور رندرینگ Flame
│   │   ├── lib/
│   │   │   ├── src/
│   │   │   │   ├── components/
│   │   │   │   │   ├── grid_renderer.dart      # رندر شبکه
│   │   │   │   │   ├── machine_renderer.dart   # رندر ماشین‌آلات
│   │   │   │   │   ├── item_renderer.dart      # رندر آیتم‌ها
│   │   │   │   │   ├── camera_controller.dart  # کنترل دوربین
│   │   │   │   │   └── debug_overlay.dart      # لایه دیباگ
│   │   │   │   ├── styles/
│   │   │   │   │   └── industrial_style.dart   # سبک صنعتی
│   │   │   │   └── foundry_game.dart           # کلاس اصلی بازی
│   │   │   └── foundry_render.dart
│   │   └── pubspec.yaml
│   │
│   └── foundry_app/            # برنامه Flutter
│       ├── lib/
│       │   ├── core/
│       │   │   ├── theme/             # تم برنامه
│       │   │   ├── storage/           # ذخیره‌سازی محلی
│       │   │   └── constants/         # ثابت‌ها
│       │   ├── features/
│       │   │   ├── game/              # صفحات بازی
│       │   │   ├── economy/           # سیستم اقتصادی
│       │   │   ├── settings/          # تنظیمات
│       │   │   └── dev_tools/         # ابزارهای توسعه
│       │   ├── foundry_app.dart
│       │   └── main.dart
│       └── pubspec.yaml
│
├── assets/
│   └── data/
│       ├── machines.json              # تعریف ماشین‌آلات
│       └── orders.json                # الگوهای سفارش
│
└── README.md
```

## 🏗️ معماری

### لایه شبیه‌سازی (foundry_sim)

موتور شبیه‌سازی قطعی که منطق اصلی بازی را مدیریت می‌کند:

#### هسته اصلی (`src/core/`)
- **`types.dart`**: انواع پایه شامل `FixedPoint` برای محاسبات قطعی، `Direction`، `ItemType`، `ItemColor`
- **`grid.dart`**: سیستم شبکه‌بندی کارخانه با پشتیبانی از قرار دادن ماشین‌آلات
- **`simulation_engine.dart`**: موتور اصلی شبیه‌سازی با حلقه بازی ثابت
- **`item_pool.dart`**: مدیریت آیتم‌های فعال در کارخانه
- **`economy/economy.dart`**: سیستم اقتصادی، سفارشات و ارز
- **`blueprint/blueprint.dart`**: سیستم ذخیره و بارگذاری طرح‌های کارخانه

#### سیستم‌ها (`systems/`)
- **`prestige_system.dart`**: 
  - سیستم بازنشانی با کسب Research Points
  - ۸ Perk مختلف شامل Speed Boost, Capacity Boost, Auto Balancer
  - محاسبه امتیاز بر اساس کارایی و پیشرفت
  - bonuses دائمی برای بازی‌های بعدی

- **`bottleneck_detector.dart`**:
  - شناسایی ۶ نوع گلوگاه مختلف
  - ۴ سطح شدت (Low, Medium, High, Critical)
  - ارائه پیشنهادات بهینه‌سازی
  - محاسبه کاهش کارایی

#### داده‌ها (`data/`)
- **`content_loader.dart`**: بارگذاری ماشین‌آلات و سفارشات از JSON
- **`save_system.dart`**: 
  - فرمت ذخیره نسخه‌بندی شده (Version 1)
  - سیستم مهاجرت خودکار
  - Checksum برای اعتبارسنجی
  - پشتیبانی از Prestige Data

### لایه رندرینگ (foundry_render)

موتور رندرینگ مبتنی بر Flame:

#### کامپوننت‌ها (`components/`)
- **`grid_renderer.dart`**: رندر شبکه کارخانه با سبک صنعتی
- **`machine_renderer.dart`**: رندر ماشین‌آلات با انیمیشن
- **`item_renderer.dart`**: رندر آیتم‌ها با اشکال و رنگ‌های مختلف
- **`camera_controller.dart`**: کنترل دوربین با Pan و Zoom
- **`debug_overlay.dart`**: نمایش FPS، تعداد تیک‌ها، hash وضعیت

#### سبک‌ها (`styles/`)
- **`industrial_style.dart`**: تعریف رنگ‌ها، اندازه‌ها و المان‌های بصری صنعتی

#### بازی اصلی
- **`foundry_game.dart`**: کلاس اصلی بازی با مدیریت حلقه بازی، ورودی‌ها و رندرینگ

### لایه کاربرد (foundry_app)

برنامه Flutter با مدیریت وضعیت Riverpod:

#### هسته (`core/`)
- **`theme/app_theme.dart`**: تم‌های روشن و تاریک
- **`storage/local_storage.dart`**: ذخیره‌سازی محلی با Hive و SharedPreferences
- **`constants/app_constants.dart`**: ثابت‌های برنامه

#### ویژگی‌ها (`features/`)
- **`game/`**: صفحات اصلی بازی، منوهای ساخت، HUD
- **`economy/`**: مدیریت ارز، خرید ارتقاها
- **`settings/`**: تنظیمات بازی
- **`dev_tools/`**: ابزارهای توسعه و دیباگ

## 🚀 نصب و راه‌اندازی

### پیش‌نیازها

```bash
Flutter SDK >= 3.0.0
Dart SDK >= 3.0.0
```

### ۱. کلون کردن پروژه

```bash
git clone <repository-url>
cd LoopFoundry
```

### ۲. نصب وابستگی‌ها

```bash
# نصب وابستگی‌های foundry_sim
cd packages/foundry_sim
dart pub get

# نصب وابستگی‌های foundry_render
cd ../foundry_render
flutter pub get

# نصب وابستگی‌های foundry_app
cd ../foundry_app
flutter pub get
```

### ۳. تولید کدهای Riverpod (در صورت نیاز)

```bash
cd packages/foundry_app
flutter pub run build_runner build --delete-conflicting-outputs
```

### ۴. اجرای برنامه

```bash
cd packages/foundry_app
flutter run
```

### ۵. اجرای دموی متنی

```bash
cd packages/foundry_sim
dart run bin/demo.dart
```

### ۶. اجرای تست‌ها

```bash
cd packages/foundry_sim
dart test
```

## 🎯 ماشین‌آلات

| ماشین | نماد | توضیحات |
|-------|------|---------|
| Extractor | `E` | استخراج مواد اولیه |
| Conveyor | `> < ^ v` | انتقال آیتم‌ها |
| Cutter | `C` | برش مواد به اشکال |
| Painter | `P` | رنگ‌آمیزی آیتم‌ها |
| Merger | `M` | ترکیب دو آیتم |
| Delivery | `D` | تحویل سفارشات |

## 🔧 سیستم‌های پیشرفته

### Fixed Point Arithmetic

برای اطمینان از قطعی بودن شبیه‌سازی، تمام محاسبات با استفاده از حساب نقطه ثابت Q16.16 انجام می‌شود:

```dart
class FixedPoint {
  static const int _fractionalBits = 16;
  final int value;
  
  factory FixedPoint.fromDouble(double d) => 
      FixedPoint._((d * _one).round());
  
  FixedPoint operator *(FixedPoint other) =>
      FixedPoint._((value * other.value) >> _fractionalBits);
}
```

### State Hashing

برای تأیید determinism، هر وضعیت شبیه‌سازی دارای یک hash منحصر به فرد است:

```dart
final hash = StateHasher.hash(state);
// همان ورودی = همان hash همیشه
```

### Blueprint Encoding

طرح‌های کارخانه را می‌توان به رشته‌های کوتاه encode کرد:

```dart
final blueprint = Blueprint.fromGrid('MyFactory', grid);
final encoded = blueprint.encode(); // رشته Base64
final decoded = Blueprint.decode(encoded);
```

## 📊 آمار و عملکرد

- **Ticks per Second**: 20 TPS
- **Maximum Items per Tile**: 4
- **Maximum Conveyor Capacity**: 8
- **Save Format Version**: 1

## 🧪 تست

پروژه شامل تست‌های جامع برای اطمینان از:
- قطعی بودن شبیه‌سازی
- صحت عملیات Save/Load
- عملکرد صحیح ماشین‌آلات
- اعتبارسنجی Blueprintها

```bash
cd packages/foundry_sim
dart test
```

## 🛠️ توسعه

### افزودن ماشین جدید

۱. اضافه کردن به `MachineType` در `types.dart`
۲. پیاده‌سازی منطق در `machine_processor.dart`
۳. اضافه کردن رندر در `machine_renderer.dart`
۴. تعریف در `machines.json`

### افزودن Perk جدید

۱. اضافه کردن ID در `PrestigePerks`
۲. تعریف `PrestigePerkData` با cost و effect
۳. پیاده‌سازی منطق در `purchasePerk`

## 📝 مجوز

این پروژه تحت مجوز شخصی توسعه یافته است.

## 🤝 مشارکت

برای مشارکت در پروژه:

۱. Issue مربوطه را ایجاد کنید
۲. Fork پروژه
۳. Branch جدید بسازید (`feature/amazing-feature`)
۴. تغییرات را commit کنید (`git commit -m 'Add amazing feature'`)
۵. Push به branch (`git push origin feature/amazing-feature`)
۶. Pull Request باز کنید

## 📞 تماس و پشتیبانی

برای سوالات و پیشنهادات، لطفاً از بخش Issues گیت‌هاب استفاده کنید.

---

<div align="center">

**ساخته شده با ❤️ و Flutter**

[Flutter](https://flutter.dev) • [Flame Engine](https://flame-engine.org) • [Riverpod](https://riverpod.dev)

</div>

</div>
