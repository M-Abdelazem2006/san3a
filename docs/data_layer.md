# توثيق طبقة البيانات (Data Layer)

> **Phase 2 Integration Notice:** This file describes the pre-merge Cubit/Bloc proposal (`lib/logic/`, `app_repositories.dart`). In the unified Phase 2 codebase, state management uses `ChangeNotifier` controllers in `lib/state/`, abstract repositories + `Mock*` implementations in `lib/data/repositories/`, 12 models in `lib/data/models/`, and 7 mock datasets in `lib/data/mock/`. See `docs/PHASE_2_DOCUMENTATION.md` for the current architecture.

## 1) الفكرة وفصل الطبقات

```
UI (Widgets)  →  Cubit (lib/logic)  →  Repository (lib/data/repositories)  →  Mock Data (lib/data/mock)  /  API لاحقًا
```

- **الـ UI** بيتعامل مع الـ Cubit بس. ممنوع يعمل `import` لأي ملف من `data/mock` أو `data/repositories`.
- **الـ Cubit** بيتعامل مع الـ Repository (الـ abstract class بس) ومبيعرفش الداتا جاية منين.
- **الـ Repository** هو الوسيط. النسخة الحالية `Mock...` بتقرا من `data/mock`، ولما الـ API يجهز بنكتب نسخة `Api...` من غير ما نلمس الـ Cubits ولا الشاشات.
- **الـ Models** كلاسات بسيطة بتمثّل الداتا، ومتشاركة بين كل الطبقات.

```
lib/
├── data/
│   ├── models/         ← شكل الداتا
│   ├── mock/           ← داتا وهمية محلية
│   ├── repositories/   ← abstract + نسخة Mock لكل Repository
│   ├── app_repositories.dart   ← المكان الوحيد لاختيار Mock أو API
│   └── app_exception.dart
└── logic/              ← الـ Cubits والـ States + validators
```

## 2) الـ Models

| Model | الوصف | أهم الحقول |
|---|---|---|
| `ServiceType` | أنواع الخدمات (enum) | `apiName` (زي الداتا)، `arabicName` |
| `Governorate` / `City` | المحافظات ومدنها | `id`, `name`, `cities` |
| `Customer` | العميل | `id`, `phone` (01xxxxxxxxx), `name?`, `governorateId?`, `cityId?` |
| `Technician` | الحرفي | `id`, `name`, `serviceType`, `governorateId`, `cityId`, `verification`, `isOnline`, `ratingAverage`, `ratingsCount` |
| `ServiceRequest` | طلب خدمة | `id`, `customerId`, `serviceType`, `description`, `imagePaths`, `governorateId`, `cityId`, `needsInspection`, `status`, `technicianId?`, `priceEgp?` |
| `RequestStatus` | حالات الطلب (enum) | جديد ← معاينة ← تم تحديد السعر ← جاري التنفيذ ← تم، أو ملغي |
| `RequestOffer` | العرض اللي بيوصل للحرفي | `requestId`, `technicianId`, `status` (pending / accepted / rejected / expired) |
| `IncomingOffer` | عرض + تفاصيل طلبه (لشاشة الحرفي) | `offer`, `request` |
| `Inspection` | المعاينة الفنية | `requestId`, `technicianId`, `findings`, `estimatedPriceEgp` |
| `Review` | تقييم العميل للحرفي | `stars` (1..5), `comment?`, `technicianId`, `customerId` |
| `TechnicianRegistration` | بيانات تسجيل الحرفي خطوة بخطوة | `step`, `serviceType`, `name`, `email`, `emailVerified`, `idFrontPath`, `idBackPath`, `selfiePath` |
| `JobRecord` | صف من الداتا الحقيقية (شغلانة اتنفذت) | تفاصيل تحت |

كل الأسعار بالجنيه المصري (`priceEgp`, `estimatedPriceEgp`).
`Customer`, `Technician`, `ServiceRequest`, `Review` فيهم `fromJson` / `toJson` (أسماء الحقول snake_case) للربط مع الـ API بعدين.

## 3) الداتا الحقيقية (JobRecord)

الداتا اللي عندنا هي **سجل شغلانات خلصت**، مش قايمة حرفيين. كل صف فيه:

| الأعمدة | المعنى |
|---|---|
| `technician_id`, `customer_id` | الحرفي والعميل |
| `service_type` | نوع الخدمة |
| `day_of_week`, `time_of_day`, `weather_condition` | ظروف الشغلانة |
| `job_duration_minutes`, `response_time_minutes` | مدة الشغل ووقت الاستجابة |
| `punctuality_rating` … `customer_satisfaction` (6 أعمدة) | **تقييم العميل للحرفي** (`RatingsByCustomer`) |
| `customer_behavior`, `clarity_of_issue`, `safety_and_environment`, `customer_punctuality`, `worker_satisfaction` | **تقييم الحرفي للعميل** (`RatingsByTechnician`) |
| `final_rating` | النجوم النهائية 1..5 |

- الخانات الفاضية (`NaN`) بتتحول `null` عن طريق `parseDouble`، فالحقول دي nullable.
- `JobRecord.fromRow` بتقرا من نفس أسماء أعمدة الـ CSV، فنفس الدالة هتشتغل على الملف الكامل.
- في الـ mock، **تقييم الحرفي وعدد المقيّمين** بيتحسبوا من `final_rating` (`MockTechnicianRepository`)، وتوزيع النجوم بيتحسب في `MockReviewRepository`.

### اللي مش في الداتا ومخترع في الـ mock
- أسماء الحرفيين ومدنهم ومحافظاتهم (`mock_technicians.dart`).
- الأسعار (الداتا مفيهاش أي سعر).
- حرفتا `carpentry` (نجارة) و`mechanic` (ميكانيكي) مضافتين للـ enum لأنهم في فكرة التطبيق، بس مفيش صفوف ليهم في الداتا.

## 4) الـ Mock Data

| الملف | فيه إيه |
|---|---|
| `mock_job_records.dart` | أول 10 صفوف من الداتا الحقيقية |
| `mock_technicians.dart` | 11 حرفي (10 من الداتا + واحد pending بيتخفي عن العملاء) |
| `mock_locations.dart` | أسوان، القاهرة، الإسكندرية، الأقصر ومدنهم |
| `mock_customers.dart` | عميل تجريبي `01000000000` + كود التأكيد الثابت `123456` |

**إضافة عنصر جديد:** ضيف سطر في الملف المناسب بنفس شكل الأسطر اللي فوقه، ومحتاجش تلمس أي حاجة تانية.
**إضافة الداتا الكاملة:** حوّل الـ CSV لـ JSON (أو اقراه بحزمة `csv`)، واقرا كل صف بـ `JobRecord.fromRow`، وبدّل `mockJobRecords`.

## 5) الـ Repositories

| Repository | بيعمل إيه |
|---|---|
| `AuthRepository` | `requestOtp(phone)` ثم `verifyOtp(phone, code)` ← `Customer` |
| `LocationRepository` | `getGovernorates()` |
| `TechnicianRepository` | `getTechnicians(serviceType, governorateId, cityId)`: الحرفيين المعتمدين في نفس المحافظة، ونفس المدينة الأول، ثم بالأعلى تقييمًا |
| `RequestRepository` | إنشاء الطلب، العروض للحرفي، قبول/رفض، المعاينة، موافقة العميل على السعر، الإلغاء، إنهاء الشغل |
| `ReviewRepository` | `getReviews`, `getStarDistribution`, `addReview` |
| `TechnicianRegistrationRepository` | `sendEmailCode`, `verifyEmailCode`, `submit` |

### تدفق الطلب (زي أوبر)
1. العميل بيعمل طلب ← `RequestRepository.createRequest` ← الحالة **جديد**، والطلب بيتبعت لحد 5 حرفيين أونلاين في نفس الحرفة والمنطقة (`RequestOffer` حالته `pending`).
2. الحرفي يرفض ← عرضه بس `rejected`.
3. الحرفي يقبل ← باقي العروض بتبقى `expired`، والطلب بيتعيّن له:
   - لو العميل طلب **معاينة** ← الحالة **معاينة**، والحرفي بيجي ويسجّل `Inspection` (المشكلة والسعر) ← **تم تحديد السعر**.
   - لو العميل وصف المشكلة ← الحرفي لازم يحدد السعر وقت القبول ← **تم تحديد السعر**.
4. العميل يوافق على السعر ← **جاري التنفيذ**، (أو يلغي ← **ملغي**).
5. الحرفي يخلّص ← **تم**، والعميل يقيّم بالنجوم والتعليق (`ReviewsCubit.submit`).

## 6) الـ State Management (Cubit)

| Cubit | الاستخدام |
|---|---|
| `AuthCubit` | `sendCode(phone)` ثم `verifyCode(phone, code)`؛ بيتحقق إن الرقم مصري صحيح |
| `TechniciansCubit` | `load(serviceType, governorateId, cityId)` |
| `CreateRequestCubit` | `submit(...)`؛ لازم وصف أو صور أو `needsInspection: true` |
| `RequestTrackingCubit(requestId)` | `load()`, `approvePrice()`, `cancel()` |
| `OffersCubit(technicianId)` | `load()`, `accept(offerId, priceEgp)`, `reject(offerId)`, `submitInspection(...)`, `completeJob(requestId)` |
| `ReviewsCubit(technicianId)` | `load()`, `submit(...)`؛ فيه المتوسط وتوزيع النجوم |
| `RegistrationCubit` | `selectTrade` ← `submitBasicInfo` ← `verifyEmail` ← `setIdFront` ← `setIdBack` ← `setSelfie` ← `submit` |

الـ State كلاسات `sealed` (Loading / Loaded / Error...) فالـ UI يقدر يعمل `switch` عليها.

### تسجيل الحرفي: ملاحظات مهمة
- **الكاميرا فقط:** الـ Cubit بياخد مسار الصورة بس. الـ UI هو اللي لازم يلتقطها بـ `image_picker` بـ `ImageSource.camera` (مش `gallery`). ده شرط الأمان بتاعك، وبيتطبّق في الـ UI مش في الـ Models.
- بنضيف محافظة ومدينة الحرفي في خطوة البيانات الأساسية، لأن التطبيق بيفلتر بالمنطقة.
- الحرفي بعد التسجيل حالته `pending`، ومبيظهرش للعملاء لحد ما يتوافق عليه من الـ backend.
- كود التأكيد (إيميل وموبايل) mock: الكود `123456`. التحقق الحقيقي من البطاقة والسيلفي بيتعمل في الـ backend.

## 7) الاستخدام

```yaml
# pubspec.yaml
dependencies:
  flutter_bloc: ^8.1.6
  image_picker: ^1.1.2   # لتصوير البطاقة والسيلفي من الكاميرا
```

```dart
// main.dart
final repos = AppRepositories.mock();

runApp(
  RepositoryProvider.value(
    value: repos,
    child: const MyApp(),
  ),
);

// في أي شاشة
BlocProvider(
  create: (ctx) => TechniciansCubit(ctx.read<AppRepositories>().technicians)
    ..load(serviceType: ServiceType.acRepair, governorateId: 'aswan', cityId: 'kom_ombo'),
  child: BlocBuilder<TechniciansCubit, TechniciansState>(
    builder: (context, state) => switch (state) {
      TechniciansLoading() => const CircularProgressIndicator(),
      TechniciansError(:final message) => Text(message),
      TechniciansLoaded(:final technicians) => ListView(
          children: technicians.map((t) => Text('${t.name} ⭐ ${t.ratingAverage}')).toList()),
    },
  ),
)
```

## 8) التحويل من Mock إلى API

1. اكتب `ApiTechnicianRepository` وباقي النسخ اللي بتـ `implements` نفس الـ abstract classes (هتستخدم `fromJson` / `toJson`).
2. ضيف `AppRepositories.api()` في `app_repositories.dart`.
3. غيّر سطر واحد في `main.dart`: `AppRepositories.mock()` ← `AppRepositories.api()`.

مفيش Cubit ولا شاشة بتتغيّر.
