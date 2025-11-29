<!-- 6db3f65b-e3ef-43a9-b871-6fa9c9dea355 165a6abf-faea-418d-b512-b5fe9bb20df7 -->
# تعديل جدول الكميات والعيارات

## التعديلات المطلوبة

### 1. تعديل `BarQuantity` model

- **الملف**: `lib/features/home/model/bar_quantity.dart`
- تغيير `weight` من String (مثل "1g") إلى `karat` (String مثل "18", "21", "24")
- إضافة دعم للكمية القابلة للإدخال المباشر

### 2. تحديث `HomeController`

- **الملف**: `lib/features/home/controller/home_controller.dart`
- تغيير `_barQuantities` من Map<String, BarQuantity> يستخدم الأوزان إلى Map يستخدم العيارات
- تحديث `updateBarQuantity` لدعم تحديث الكمية مباشرة (ليس فقط delta)
- إضافة دالة `setKaratQuantity(String karat, int quantity)` للإدخال المباشر
- تحديث `totalBarsValue` لحساب القيمة بناءً على:
- **البيع**: (سعر البيع للجرام × الكمية) + عمولة المحل
- **الشراء**: ((سعر البيع - buy_sell_difference) × الكمية) + عمولة المحل
- الحصول على أسعار الذهب من `GoldPricesCubit` state

### 3. تحديث UI في `home_screen.dart`

- **الملف**: `lib/features/home/view/home_screen.dart`
- تعديل `_buildQuantityInputs()`:
- استبدال `inputWeights = ["1g", "2.5g", "5g", "10g"]` بـ `karats = ["18", "21", "24"]`
- تغيير النص من "X جرام" إلى "عيار X"
- استبدال spinner بـ `TextField` للإدخال المباشر مع الحفاظ على أزرار الزيادة/النقصان
- ربط `TextField` بـ `setKaratQuantity` في الـ controller
- تحديث `_buildAccountSummary()`:
- عرض عمولة المحل في container عمولة المحل (موجود بالفعل)
- تحديث `totalBarsValue` و `finalValue` لاستخدام الحسابات الجديدة
- تحديث `_buildCommissionSection()`:
- تغيير النص من "عموله المحل عند البيع" إلى "عموله المحل" (لأنها تستخدم في البيع والشراء)

### 4. الحصول على بيانات الأسعار

- في `_buildQuantityInputs()` و `_buildAccountSummary()`:
- استخدام `BlocBuilder<GoldPricesCubit, GoldPricesState>` للحصول على `GoldPricesData`
- استخدام `data.getSellPrice(karat)` للحصول على سعر البيع
- استخدام `data.getBuyPrice(karat)` أو `data.getSellPrice(karat) - data.getBuySellDifference(karat)` للحصول على سعر الشراء
- التحقق من حالة `isBuySelected` في الـ controller لتحديد نوع الحساب

### 5. تحديث الحسابات

- **البيع**:
- لكل عيار: `(سعر البيع × الكمية) + عمولة المحل`
- المجموع الكلي = مجموع جميع العيارات
- **الشراء**:
- لكل عيار: `((سعر البيع - buy_sell_difference) × الكمية) + عمولة المحل`
- المجموع الكلي = مجموع جميع العيارات

## الملفات المطلوب تعديلها

1. `lib/features/home/model/bar_quantity.dart` - تحديث الـ model
2. `lib/features/home/controller/home_controller.dart` - تحديث الـ controller والحسابات
3. `lib/features/home/view/home_screen.dart` - تحديث UI والحسابات

## ملاحظات

- يجب الحفاظ على التصميم الحالي للـ UI
- يجب إضافة validation للكمية (أرقام فقط، قيم موجبة)
- يجب تحديث `finalValue` بناءً على نوع العملية (بيع/شراء)