# Loop Foundry

یک بازی اتوماسیون کارخانه با معماری چند لایه و موتور شبیه‌سازی قطعی

## 🎮 معرفی

Loop Foundry یک بازی اتوماسیون کارخانه است که با استفاده از Flutter و Flame توسعه یافته است. این پروژه دارای معماری ماژولار با سه بسته اصلی است:

- **foundry_sim**: موتور شبیه‌سازی قطعی برای منطق بازی
- **foundry_render**: موتور رندرینگ مبتنی بر Flame
- **foundry_app**: لایه کاربرد Flutter با مدیریت وضعیت Riverpod

## 📦 ساختار پروژه

```
/workspace
├── packages/
│   ├── foundry_sim/      # موتور شبیه‌سازی
│   ├── foundry_render/   # موتور رندرینگ
│   └── foundry_app/      # برنامه Flutter
├── assets/
│   └── data/            # داده‌های بازی (machines.json, orders.json)
└── README.md
```

## 🚀 ویژگی‌ها

- **موتور شبیه‌سازی قطعی**: امکان پیش‌بینی و تکرارپذیری شبیه‌سازی
- **رندرینگ صنعتی**: سبک بصری صنعتی با استفاده از Flame
- **مدیریت وضعیت مدرن**: استفاده از Riverpod برای مدیریت وضعیت
- **ذخیره‌سازی محلی**: پشتیبانی از Hive و SharedPreferences
- **ابزارهای توسعه‌دهنده**: دیباگ تولز و آنالیتیکس

## 🛠️ پیش‌نیازها

- Flutter SDK >= 3.0.0
- Dart SDK >= 3.0.0

## 📥 نصب و راه‌اندازی

### 1. کلون کردن پروژه

```bash
git clone <repository-url>
cd LoopFoundry
```

### 2. نصب وابستگی‌ها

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

### 3. تولید کدهای Riverpod (در صورت نیاز)

```bash
cd packages/foundry_app
flutter pub run build_runner build
```

### 4. اجرای برنامه

```bash
cd packages/foundry_app
flutter run
```

## 🏗️ معماری

### foundry_sim
موتور شبیه‌سازی شامل:
- `grid`: سیستم شبکه‌بندی کارخانه
- `simulation_engine`: موتور اصلی شبیه‌سازی
- `items/item_pool`: مدیریت آیتم‌ها
- `economy/economy`: سیستم اقتصادی

### foundry_render
موتور رندرینگ شامل:
- `components/grid_renderer`: رندر شبکه
- `components/item_renderer`: رندر آیتم‌ها
- `components/camera_controller`: کنترل دوربین
- `components/machine_renderer`: رندر ماشین‌آلات
- `styles/industrial_style`: سبک صنعتی

### foundry_app
برنامه Flutter شامل:
- `features/game`: صفحات و ویجت‌های بازی
- `features/economy`: سیستم اقتصادی و ارز
- `features/settings`: تنظیمات
- `features/dev_tools`: ابزارهای توسعه
- `core/theme`: تم برنامه
- `core/storage`: ذخیره‌سازی و آنالیتیکس
- `core/constants`: ثابت‌های برنامه

## 📝 مجوز

این پروژه تحت مجوز شخصی توسعه یافته است.

## 🤝 مشارکت

برای مشارکت در پروژه، لطفاً ابتدا issue مربوطه را ایجاد کنید و سپس PR ارسال نمایید.
