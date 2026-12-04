# Design System — SAN3A (صنعة)

> **Phase 2 Integration Notice:** This file was authored prior to the unified Phase 2 merge. In the current codebase (`D:\San3a\san3a`), shared widgets live under `lib/core/widgets/` (not `lib/shared/widgets/`), `BookingStatusChip` is in `lib/core/widgets/app_app_bar.dart` while `StatusChip` is in `lib/features/details/widgets/detail_widgets.dart`, and `pubspec.yaml` uses Material typography without `google_fonts`. See `docs/PHASE_2_DOCUMENTATION.md` for the current structure.

## 1. نظرة عامة

الـ Design System هو مجموعة قواعد وملفات كود بتضمن إن شكل التطبيق موحّد في كل الشاشات، وإن أي تعديل في اللون أو الخط أو الحجم بيتم في **مكان واحد** وينعكس على التطبيق كله.

**المبادئ:**

- **مصدر واحد للحقيقة:** ممنوع كتابة `Color(0xFF...)` أو `fontSize` أو أرقام مسافات داخل الشاشات. كله بييجي من `AppColors` / `AppSpacing` / `Theme`.
- **Material 3** مع `ColorScheme` صريح بدل `fromSeed`، عشان الألوان تطابق Figma بالظبط.
- **ثيمين:** `AppTheme.dark` (الهوية الأساسية، أخضر داكن) و`AppTheme.light`.
- **دعم RTL:** كل الـ widgets بتستخدم `EdgeInsetsDirectional` و`PositionedDirectional` عشان تشتغل صح بالعربي والإنجليزي.
- **الخط:** Cairo (من حزمة `google_fonts`) لأنه بيدعم العربي واللاتيني.

---

## 2. هيكل الملفات

```
lib/
├── core/theme/
│   ├── app_colors.dart       # الألوان
│   ├── app_constants.dart    # Spacing / Radius / Sizes / Durations
│   ├── app_typography.dart   # TextTheme
│   └── app_theme.dart        # ThemeData (light / dark) + extension
└── shared/widgets/
    ├── app_button.dart       # AppButton
    ├── app_text_field.dart   # AppTextField
    ├── app_cards.dart        # AppCard, ServiceCategoryCard, ProviderCard
    ├── app_app_bar.dart      # AppAppBar, StatusChip
    └── widgets.dart          # ملف تصدير واحد (barrel)
```

---

## 3. التفعيل (Setup)

**pubspec.yaml**

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  google_fonts: ^6.2.1
```

**main.dart**

```dart
MaterialApp(
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
  themeMode: ThemeMode.dark,
);
```

**الاستخدام داخل أي شاشة**

```dart
import 'package:san3a/shared/widgets/widgets.dart';
import 'package:san3a/core/theme/app_theme.dart'; // context.colors / context.textTheme
```

---

## 4. الألوان — `AppColors` و`ColorScheme`

| المجموعة | الاسم | القيمة | الاستخدام |
|---|---|---|---|
| Brand | `primary` | `#22A97F` | الأزرار الرئيسية، العناصر النشطة |
| Brand | `primaryDark` | `#0F6B4F` | `primaryContainer` |
| Brand | `primaryLight` | `#5FD3AA` | تدرجات وتمييز |
| Brand | `secondary` | `#F59E0B` | CTA ثانوي، تقييم |
| Dark | `backgroundDark` | `#0D231C` | خلفية الشاشات |
| Dark | `surfaceDark` | `#153A30` | الكروت وحقول الإدخال |
| Dark | `surfaceVariantDark` | `#1D4A3D` | عناصر مرتفعة، Chips |
| Dark | `borderDark` | `#2A5648` | الحدود (`outline`) |
| Dark | `textPrimaryDark` / `textSecondaryDark` | `#EAF5F0` / `#9DB8AE` | النصوص |
| Light | `backgroundLight`, `surfaceLight`, `borderLight`, `textPrimaryLight`, `textSecondaryLight` | — | نفس الأدوار للثيم الفاتح |
| Semantic | `success` / `warning` / `error` / `info` | — | رسائل وحالات |
| Semantic | `star` | `#FFC107` | نجوم التقييم |
| Status | `statusPending`, `statusAccepted`, `statusInProgress`, `statusCompleted`, `statusCancelled` | — | حالات الحجز |

> القيم دي مبدئية ومستخلصة من هوية الأخضر الداكن في Figma. لو في Hex مختلف في ملف التصميم، عدّل `app_colors.dart` بس.

**طريقة الاستخدام الصح:**

```dart
// ✅ صح
Container(color: context.colors.surface);
Icon(Icons.star, color: AppColors.star);

// ❌ غلط
Container(color: Color(0xFF153A30));
```

**ربط `ColorScheme`:**

| خاصية في `ColorScheme` | تتربط بـ |
|---|---|
| `primary` / `onPrimary` | `AppColors.primary` / `onPrimary` |
| `secondary` / `onSecondary` | `AppColors.secondary` / `onSecondary` |
| `surface` / `onSurface` | `surfaceDark|Light` / `textPrimaryDark|Light` |
| `surfaceContainerHighest` | `surfaceVariantDark|Light` |
| `onSurfaceVariant` | `textSecondaryDark|Light` |
| `outline` | `borderDark|Light` |
| `error` | `AppColors.error` |

---

## 5. الخطوط — `TextTheme`

الخط: **Cairo**. الألوان بتتحدد حسب الثيم (primary للعناوين، secondary للنصوص المساعدة).

| Style | الحجم | الوزن | الاستخدام |
|---|---|---|---|
| `displayLarge` | 40 | 800 | شاشات الترحيب |
| `displayMedium` | 32 | 800 | عناوين كبيرة |
| `headlineLarge` | 28 | 700 | عنوان الشاشة |
| `headlineMedium` | 24 | 700 | عنوان قسم كبير |
| `headlineSmall` | 20 | 700 | عنوان قسم |
| `titleLarge` | 18 | 700 | عنوان AppBar |
| `titleMedium` | 16 | 600 | اسم الفني، عنوان كارت |
| `titleSmall` | 14 | 600 | عنوان صغير |
| `bodyLarge` | 16 | 400 | نص أساسي، نص الحقول |
| `bodyMedium` | 14 | 400 | نص عادي |
| `bodySmall` | 12 | 400 | نص مساعد (لون ثانوي) |
| `labelLarge` | 16 | 700 | نص الأزرار |
| `labelMedium` | 14 | 600 | أسعار، تقييم |
| `labelSmall` | 12 | 500 | Chips وملاحظات |

```dart
Text('عنوان', style: context.textTheme.headlineSmall);
```

---

## 6. الثوابت — `app_constants.dart`

| الكلاس | القيم |
|---|---|
| `AppSpacing` | `xs=4`, `sm=8`, `md=12`, `lg=16`, `xl=24`, `xxl=32`, `screen` (padding الشاشة) |
| `AppRadius` | `sm=8`, `md=12`, `lg=16`, `xl=24`, `pill=100` + getters `smAll`, `mdAll`... |
| `AppSizes` | `buttonSmall=40`, `buttonMedium=48`, `buttonLarge=56`, `inputHeight=56`, `iconSm=18`, `iconMd=24`, `iconLg=32`, `avatarSm=40`, `avatarMd=56`, `avatarLg=80`, `appBarHeight=56` |
| `AppDurations` | `fast=150ms`, `normal=250ms`, `slow=400ms` |
| `AppConstants` | `appNameEn`, `appNameAr`, `currency='EGP'`, `fontFamily='Cairo'` |

---

## 7. الـ Widgets الجاهزة

### 7.1 `AppButton`

زرار موحد بخمسة أشكال وثلاثة أحجام مع حالة تحميل.

| Parameter | النوع | الافتراضي | الوصف |
|---|---|---|---|
| `label` | `String` | **مطلوب** | نص الزرار |
| `onPressed` | `VoidCallback?` | **مطلوب** | الأكشن. `null` = الزرار معطّل |
| `variant` | `AppButtonVariant` | `primary` | `primary` / `secondary` / `outlined` / `text` / `danger` |
| `size` | `AppButtonSize` | `medium` | `small`=40 / `medium`=48 / `large`=56 |
| `icon` | `IconData?` | `null` | أيقونة قبل النص |
| `trailingIcon` | `IconData?` | `null` | أيقونة بعد النص |
| `isLoading` | `bool` | `false` | يعرض Spinner ويمنع الضغط |
| `isExpanded` | `bool` | `true` | بعرض الشاشة (`false` = بعرض المحتوى) |

```dart
AppButton(label: 'تسجيل الدخول', onPressed: _login, isLoading: loading);
AppButton(label: 'إلغاء', variant: AppButtonVariant.danger, onPressed: _cancel);
AppButton(label: 'المزيد', variant: AppButtonVariant.text, onPressed: _more);
```

### 7.2 `AppTextField`

حقل إدخال بيستخدم `InputDecorationTheme` من الثيم (حدود، focus، error تلقائي).

| Parameter | النوع | الافتراضي | الوصف |
|---|---|---|---|
| `controller` | `TextEditingController?` | `null` | |
| `label` | `String?` | `null` | عنوان الحقل |
| `hint` | `String?` | `null` | نص إرشادي |
| `helperText` | `String?` | `null` | نص مساعد أسفل الحقل |
| `prefixIcon` | `IconData?` | `null` | أيقونة في البداية |
| `suffixIcon` | `Widget?` | `null` | widget في النهاية |
| `keyboardType` | `TextInputType?` | `null` | |
| `textInputAction` | `TextInputAction?` | `null` | |
| `validator` | `String? Function(String?)?` | `null` | للتحقق داخل `Form` |
| `onChanged` / `onSubmitted` | `ValueChanged<String>?` | `null` | |
| `onTap` | `VoidCallback?` | `null` | مفيد مع `readOnly` (اختيار تاريخ مثلًا) |
| `inputFormatters` | `List<TextInputFormatter>?` | `null` | |
| `obscureText` | `bool` | `false` | إخفاء النص |
| `enabled` / `readOnly` | `bool` | `true` / `false` | |
| `maxLines` | `int` | `1` | للوصف النصي (مثلًا وصف المشكلة) |
| `maxLength` | `int?` | `null` | العداد مخفي |
| `autofocus` | `bool` | `false` | |

**Constructors جاهزة:**

- `AppTextField.password(...)` — أيقونة قفل + زرار إظهار/إخفاء تلقائي.
- `AppTextField.search(...)` — أيقونة بحث + `TextInputAction.search`.

### 7.3 `AppCard`

الكارت الأساسي. باقي الكروت مبنية عليه.

| Parameter | النوع | الافتراضي | الوصف |
|---|---|---|---|
| `child` | `Widget` | **مطلوب** | المحتوى |
| `onTap` | `VoidCallback?` | `null` | `null` = غير قابل للضغط |
| `padding` | `EdgeInsetsGeometry` | `all(16)` | |
| `color` | `Color?` | `colorScheme.surface` | |
| `borderColor` | `Color?` | `colorScheme.outline` | |
| `borderRadius` | `BorderRadius?` | `AppRadius.lgAll` | |

### 7.4 `ServiceCategoryCard`

كارت فئة الخدمة (يطابق `service_categories`).

| Parameter | النوع | الافتراضي | الوصف |
|---|---|---|---|
| `title` | `String` | **مطلوب** | اسم الفئة |
| `icon` | `IconData` | **مطلوب** | الأيقونة |
| `onTap` | `VoidCallback?` | `null` | |
| `isSelected` | `bool` | `false` | تمييز بلون `primary` |

### 7.5 `ProviderCard`

كارت الفني (يطابق `service_providers` و`favorite_providers`).

| Parameter | النوع | الافتراضي | الوصف |
|---|---|---|---|
| `name` | `String` | **مطلوب** | اسم الفني |
| `profession` | `String` | **مطلوب** | المهنة |
| `rating` | `double` | **مطلوب** | من 0 إلى 5 (`average_rating`) |
| `completedJobs` | `int` | `0` | `total_completed_jobs` |
| `imageUrl` | `String?` | `null` | صورة الفني (أيقونة افتراضية لو `null`) |
| `isVerified` | `bool` | `false` | علامة التوثيق (هوية + سيلفي) |
| `isOnline` | `bool` | `false` | نقطة الحالة (أخضر/رمادي) |
| `isFavorite` | `bool` | `false` | حالة القلب |
| `priceFrom` | `num?` | `null` | أقل سعر بالجنيه |
| `onTap` | `VoidCallback?` | `null` | |
| `onFavoriteTap` | `VoidCallback?` | `null` | لو `null` زرار المفضلة مش بيظهر |

### 7.6 `AppAppBar`

| Parameter | النوع | الافتراضي | الوصف |
|---|---|---|---|
| `title` | `String?` | `null` | العنوان |
| `titleWidget` | `Widget?` | `null` | بديل مخصص للعنوان (له الأولوية) |
| `showBack` | `bool` | `true` | زرار رجوع (يظهر فقط لو في شاشة سابقة، ويتعكس في RTL) |
| `onBack` | `VoidCallback?` | `null` | الافتراضي `Navigator.maybePop` |
| `actions` | `List<Widget>?` | `null` | |
| `centerTitle` | `bool` | `true` | |
| `bottom` | `PreferredSizeWidget?` | `null` | مثلًا `TabBar` |
| `transparent` | `bool` | `false` | خلفية شفافة |

Constructor جاهز: `AppAppBar.transparent(...)` للشاشات اللي فوق صورة.

### 7.7 `StatusChip`

شارة حالة الحجز (مطابقة لـ `bookings.status`).

| Parameter | النوع | الوصف |
|---|---|---|
| `status` | `BookingStatus` | **مطلوب:** `pending`, `accepted`, `inProgress`, `completed`, `cancelled` |
| `label` | `String?` | نص مخصص (الافتراضي عربي حسب الحالة) |

---

## 8. قواعد للفريق

1. أي widget جديد يتحط في `shared/widgets/` ويتضاف لـ `widgets.dart`، ويتوثق هنا.
2. استخدم `EdgeInsetsDirectional` بدل `EdgeInsets.only(left/right)`.
3. لو محتاج لون أو حجم جديد: ضيفه في `AppColors` / `AppConstants` الأول، متكتبوش رقم مباشر.
4. الأزرار والحقول من `AppButton` و`AppTextField` فقط، متستخدمش `ElevatedButton` أو `TextField` مباشرة في الشاشات.
5. جرّب أي تعديل على الثيمين (dark و light) قبل الـ commit.
