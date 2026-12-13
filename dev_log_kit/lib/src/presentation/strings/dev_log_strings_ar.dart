import 'dev_log_strings.dart';

/// The Arabic words of the log, in simple Modern Standard Arabic.
final class DevLogStringsAr implements DevLogStrings {
  const DevLogStringsAr();

  /// Arabic plural: [n] 1 and 2 have forms of their own, 3 to 10 the plural,
  /// the rest the singular with a number.
  static String _n(int n, String one, String two, String few, String many) {
    if (n == 1) return one;
    if (n == 2) return two;
    return n >= 3 && n <= 10 ? '$n $few' : '$n $many';
  }

  @override
  String get title => 'Developer Log';
  @override
  String get back => 'رجوع';
  @override
  String get searchHint => 'ابحث في الـ Log';
  @override
  String get redactionNote =>
      'تُخفى بيانات الدخول فقط. كل ما عداها يظهر كما هو.';

  @override
  String get filterAll => 'الكل';
  @override
  String get filterProblems => 'المشكلات';
  @override
  String get filterCalls => 'الـ Requests';
  @override
  String get filterEvents => 'الأحداث';
  @override
  String get filterBluetooth => 'Bluetooth';
  @override
  String get filterButton => 'تصفية';
  @override
  String get filterSheetTitle => 'عرض';
  @override
  String get filterReset => 'إعادة الضبط';

  @override
  String entries(int n) => _n(n, 'سجل واحد', 'سجلان', 'سجلات', 'سجلًا');
  @override
  String count(int shown, int problems) =>
      '${entries(shown)} · '
      '${_n(problems, 'مشكلة واحدة', 'مشكلتان', 'مشكلات', 'مشكلة')}';
  @override
  String dropped(int n) =>
      'حُذف ${_n(n, 'سجل أقدم', 'سجلان أقدم', 'سجلات أقدم', 'سجلًا أقدم')}';
  @override
  String get emptyTitle => 'لا شيء مسجل بعد';
  @override
  String get emptyBody =>
      'تظهر هنا الـ Requests والأخطاء والأحداث أثناء عمل التطبيق.';
  @override
  String get noMatchTitle => 'لا توجد نتائج';
  @override
  String get noMatchBody =>
      'غيّر التصفية أو نص البحث. اكتب #12 للوصول إلى السجل رقم 12.';

  @override
  String get clear => 'مسح';
  @override
  String get clearTitle => 'مسح الـ Log؟';
  @override
  String get clearBody => 'تُحذف كل السجلات من هذا الجهاز ولا يمكن التراجع.';
  @override
  String get clearConfirm => 'مسح';
  @override
  String get cancel => 'إلغاء';
  @override
  String get copyAll => 'نسخ الكل';
  @override
  String get copy => 'نسخ';
  @override
  String get copied => 'تم النسخ';
  @override
  String copiedAll(int n) =>
      'تم نسخ ${_n(n, 'سجل واحد', 'سجلين', 'سجلات', 'سجلًا')}';

  @override
  String get export => 'تصدير';
  @override
  String get exportTitle => 'تصدير كملف نصي';
  @override
  String get exportWhole => 'الـ Log كله';
  @override
  String get exportFiltered => 'ما تعرضه القائمة الآن';
  @override
  String get exportSecretsNote =>
      'لا تدخل بيانات الدخول في الملف إلا إذا كان مفتاح «إظهار الأسرار» مفعلًا.';
  @override
  String get exportFailed => 'تعذرت مشاركة الملف.';
  @override
  String exportDone(int n) =>
      'تمت مشاركة ${_n(n, 'سجل واحد', 'سجلين', 'سجلات', 'سجلًا')}';

  @override
  String get revealSecrets => 'إظهار الأسرار';
  @override
  String get revealNote =>
      'يعرض الـ Tokens وكلمات المرور كاملة حتى يُغلق التطبيق.';

  @override
  String get stateCancelled => 'أُلغي';
  @override
  String get stateFailed => 'لا يوجد Response';
  @override
  String get stateWaiting => 'في الانتظار';

  @override
  String get today => 'اليوم';

  @override
  String get replay => 'إعادة إرسال';
  @override
  String retriedAs(String id) => 'أُعيد باسم $id';

  @override
  String repeats(int n) => '×$n';

  @override
  String get eventNavigation => 'شاشة';
  @override
  String get eventSession => 'جلسة';
  @override
  String get eventBluetooth => 'Bluetooth';
  @override
  String get eventInfo => 'معلومة';
  @override
  String get eventError => 'خطأ';
  @override
  String get eventFailure => 'إخفاق';

  @override
  String get tabRequest => 'Request';
  @override
  String get tabResponse => 'Response';
  @override
  String get copyCurl => 'نسخ أمر curl';
  @override
  String get copyDetails => 'نسخ التفاصيل';
  @override
  String get shareEntry => 'مشاركة';
  @override
  String get shareFailed => 'المشاركة غير متاحة.';

  @override
  String get fieldEntry => 'رقم السجل';
  @override
  String get fieldStatus => 'Status';

  @override
  String get fieldOperation => 'العملية';
  @override
  String get fieldUrl => 'URL كامل';
  @override
  String get fieldStarted => 'وقت البدء';
  @override
  String get fieldDuration => 'المدة';
  @override
  String get fieldRequestId => 'Request ID';
  @override
  String get fieldSize => 'الحجم';

  @override
  String get flagAborted => 'توقف التطبيق عن قراءة الـ Body قبل نهايته.';

  @override
  String get sectionError => 'Error';
  @override
  String get sectionDetail => 'التفاصيل';

  @override
  String get truncated => 'يُحتفظ بالجزء الأول فقط من هذا الـ Body.';

  @override
  String get entryGoneTitle => 'هذا السجل لم يعد موجودًا';
  @override
  String get entryGoneBody => 'مُسح الـ Log، أو امتلأ وكان هذا أقدم سجل فيه.';
  @override
  String get noResponseTitle => 'لا يوجد Response بعد';

  @override
  String get bubbleOpen => 'فتح الـ Developer Log';
  @override
  String unseenProblems(int n) =>
      '${_n(n, 'مشكلة واحدة', 'مشكلتان', 'مشكلات', 'مشكلة')} لم تُشاهد';

  @override
  String get callTitle => 'تفاصيل الـ Request';
  @override
  String get settingsTitle => 'إعدادات الـ Log';
  @override
  String get groupTop => 'أعلى الصفحة';
  @override
  String get topFacts => 'معلومات أعلى الصفحة';
  @override
  String get groupOpening => 'عند الفتح';
  @override
  String get opensOn => 'يفتح على';
  @override
  String get headersAuto => 'فتح Headers تلقائيًا';
  @override
  String get jsonDepth => 'مستوى فتح JSON';
  @override
  String get depthAll => 'الكل';
  @override
  String get groupText => 'النص';
  @override
  String get textSize => 'حجم الخط';
  @override
  String get wrapLines => 'التفاف الأسطر';
  @override
  String get groupSession => 'لهذه الجلسة فقط';
  @override
  String get notSaved => 'لا يُحفَظ. تعود مخفية عند إغلاق التطبيق.';
  @override
  String get find => 'بحث في الصفحة';
  @override
  String get findPrevious => 'النتيجة السابقة';
  @override
  String get findNext => 'النتيجة التالية';
  @override
  String get findClose => 'إغلاق البحث';
  @override
  String get sectionBody => 'Body';
  @override
  String get noBody => 'لا يوجد Body';
  @override
  String ofTotal(int n, int total) => '$n من $total';
  @override
  String sectionHeaders(int n) => 'Headers $n';
  @override
  String get codeColours => 'ألوان الكود';
  @override
  String get paletteLight => 'فاتح';
  @override
  String get paletteNavy => 'كحلي';
  @override
  String get paletteBlack => 'أسود';
}
