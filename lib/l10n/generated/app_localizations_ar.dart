// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'فاصومو';

  @override
  String get home => 'الرئيسية';

  @override
  String get calendar => 'التقويم';

  @override
  String get reminders => 'التذكيرات';

  @override
  String get about => 'حول';

  @override
  String get currentHijriDate => 'التاريخ الهجري الحالي';

  @override
  String get upcomingFastingDays => 'أيام الصيام القادمة';

  @override
  String get activateReminder => 'تفعيل التذكير';

  @override
  String get deactivateReminder => 'إلغاء التذكير';

  @override
  String get whiteDays => 'الأيام البيض';

  @override
  String get mondayThursday => 'الاثنين والخميس';

  @override
  String get dayOfArafah => 'يوم عرفة';

  @override
  String get dayOfAshura => 'يوم عاشوراء';

  @override
  String get dayOfTasua => 'يوم تاسوعاء';

  @override
  String get ramadan => 'رمضان';

  @override
  String get shawwalSixDays => 'الست من شوال';

  @override
  String get whiteDaysDesc =>
      'الأيام 13 و14 و15 من كل شهر هجري. صيام هذه الأيام مستحب بشدة.';

  @override
  String get mondayThursdayDesc =>
      'كان النبي صلى الله عليه وسلم يصوم الاثنين والخميس.';

  @override
  String get arafahDesc =>
      'التاسع من ذي الحجة. صيام هذا اليوم يكفر ذنوب سنتين.';

  @override
  String get ashuraDesc => 'العاشر من محرم. صيام هذا اليوم يكفر ذنوب سنة.';

  @override
  String get tasuaDesc => 'التاسع من محرم. يستحب صيامه مع عاشوراء.';

  @override
  String get ramadanDesc => 'شهر رمضان - الصيام واجب.';

  @override
  String get shawwalDesc => 'ستة أيام من شوال بعد عيد الفطر تعدل صيام الدهر.';

  @override
  String get reminderSettings => 'إعدادات التذكير';

  @override
  String get reminderTime => 'وقت التذكير';

  @override
  String get dayBefore => 'قبل يوم';

  @override
  String get morningOfDay => 'صباح اليوم';

  @override
  String get customTime => 'وقت مخصص';

  @override
  String get sameDay => 'في نفس اليوم';

  @override
  String atTime(String time) {
    return 'الساعة $time';
  }

  @override
  String get notificationMessage => 'رسالة الإشعار';

  @override
  String get customMessageHint => 'اكتب رسالة إشعار مخصصة';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get close => 'إغلاق';

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get editReminder => 'تعديل التذكير';

  @override
  String get manageReminders => 'إدارة تذكيرات أيام الصيام';

  @override
  String get activeReminders => 'تذكيرات أيام الصيام';

  @override
  String get notificationsDenied =>
      'الإشعارات معطلة لتطبيق فاصومو. فعّلها من إعدادات النظام لتصلك التذكيرات.';

  @override
  String get reminderSyncFailed => 'تعذر تحديث التذكيرات المجدولة';

  @override
  String get reminderSaveFailed => 'تعذر حفظ التذكير';

  @override
  String reminderTitle(int daysBefore, String type) {
    String _temp0 = intl.Intl.pluralLogic(
      daysBefore,
      locale: localeName,
      other: 'بعد $daysBefore يوماً: $type',
      few: 'بعد $daysBefore أيام: $type',
      two: 'بعد يومين: $type',
      one: 'غداً: $type',
      zero: 'اليوم: $type',
    );
    return '$_temp0';
  }

  @override
  String daysUntil(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعد $count يوماً',
      few: 'بعد $count أيام',
      two: 'بعد يومين',
      one: 'غداً',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String get fastingDay => 'يوم صيام';

  @override
  String get noUpcomingFasting => 'لا توجد أيام صيام قادمة';

  @override
  String get noSpecificFastingDay => 'لا توجد أيام صيام محددة';

  @override
  String get errorOccurred => 'حدث خطأ';

  @override
  String get monthUnavailable => 'هذا الشهر خارج نطاق التقويم المدعوم';

  @override
  String get specialDays => 'أيام مميزة';

  @override
  String get previousMonth => 'الشهر السابق';

  @override
  String get nextMonth => 'الشهر التالي';

  @override
  String get goToToday => 'اليوم';

  @override
  String get goToTodayTooltip => 'الانتقال إلى الشهر الحالي';

  @override
  String get gregorianDays => 'ميلادي';

  @override
  String get gregorianDaysTooltip => 'إظهار أرقام الأيام الميلادية';

  @override
  String get calendarSettingSaveFailed => 'تعذّر حفظ إعداد التقويم';

  @override
  String get monthView => 'شهر';

  @override
  String get yearView => 'سنة';

  @override
  String get previousYear => 'السنة السابقة';

  @override
  String get nextYear => 'السنة التالية';

  @override
  String get yearUnavailable => 'هذه السنة خارج نطاق التقويم المدعوم';

  @override
  String get currentMonth => 'الشهر الحالي';

  @override
  String yearViewMonthLabel(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم صيام',
      many: '$count يوم صيام',
      few: '$count أيام صيام',
      two: 'يوما صيام',
      one: 'يوم صيام واحد',
      zero: 'لا أيام صيام',
    );
    return '$month، $_temp0';
  }

  @override
  String hijriYear(String year) {
    return '$year هـ';
  }

  @override
  String hijriDate(String day, String month, String year) {
    return '$day $month $year';
  }

  @override
  String get hijriMonth1 => 'محرم';

  @override
  String get hijriMonth2 => 'صفر';

  @override
  String get hijriMonth3 => 'ربيع الأول';

  @override
  String get hijriMonth4 => 'ربيع الآخر';

  @override
  String get hijriMonth5 => 'جمادى الأولى';

  @override
  String get hijriMonth6 => 'جمادى الآخرة';

  @override
  String get hijriMonth7 => 'رجب';

  @override
  String get hijriMonth8 => 'شعبان';

  @override
  String get hijriMonth9 => 'رمضان';

  @override
  String get hijriMonth10 => 'شوال';

  @override
  String get hijriMonth11 => 'ذو القعدة';

  @override
  String get hijriMonth12 => 'ذو الحجة';

  @override
  String get language => 'اللغة';

  @override
  String get languageSystem => 'لغة النظام';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get aboutApp => 'عن فاصومو';

  @override
  String get aboutDesc =>
      'فاصومو هو تطبيق لتتبع الصيام الإسلامي يساعد المسلمين على متابعة أيام الصيام المستحبة وفقاً لسنة النبي محمد صلى الله عليه وسلم.';

  @override
  String version(String version) {
    return 'الإصدار $version';
  }

  @override
  String get islamicReferences => 'المراجع الإسلامية';

  @override
  String get hadithWhiteDays =>
      '\"من صام ثلاثة أيام من كل شهر فكأنما صام الدهر كله\" (البخاري ومسلم)';

  @override
  String get hadithMondayThursday =>
      '\"كان النبي يصوم الاثنين والخميس\" (الترمذي)';

  @override
  String get hadithArafah =>
      '\"صيام يوم عرفة يكفر السنة الماضية والباقية\" (مسلم)';

  @override
  String get hadithAshura => '\"صيام يوم عاشوراء يكفر السنة الماضية\" (مسلم)';

  @override
  String get features => 'المميزات';

  @override
  String get featureCalendarTitle => 'التقويم الهجري';

  @override
  String get featureCalendarDesc =>
      'تقويم هجري كامل مع عرض أيام الصيام المستحبة';

  @override
  String get featureRemindersDesc => 'تنبيهات ذكية لأيام الصيام القادمة';

  @override
  String get featureLanguagesTitle => 'دعم اللغات';

  @override
  String get featureLanguagesDesc => 'دعم كامل للغتين العربية والإنجليزية';

  @override
  String get contactSupport => 'التواصل والدعم';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get website => 'الموقع';

  @override
  String get credits => 'شكر وتقدير';

  @override
  String get creditsText =>
      'تم تطوير هذا التطبيق لمساعدة المسلمين على متابعة أيام الصيام المستحبة وفقاً للسنة النبوية الشريفة.';

  @override
  String get copyright => '© فاصومو. جميع الحقوق محفوظة.';

  @override
  String monthProgress(int day, int total) {
    return 'اليوم $day من $total';
  }

  @override
  String get weekStripTitle => 'هذا الأسبوع';

  @override
  String fastingDaysFrom(String date) {
    return 'أيام الصيام من $date';
  }

  @override
  String get yourFasting => 'صيامك';

  @override
  String get fastingProgress => 'تقدّم الصيام';

  @override
  String get currentStreak => 'السلسلة الحالية';

  @override
  String get longestStreak => 'أطول سلسلة';

  @override
  String get markFastedToday => 'صمتُ اليوم';

  @override
  String get markAsFasted => 'تسجيل كيوم صيام';

  @override
  String get fasted => 'تم الصيام';

  @override
  String get thisMonth => 'هذا الشهر';

  @override
  String get thisYear => 'هذا العام';

  @override
  String fastedOfDue(int fasted, int due) {
    return '$fasted من $due';
  }

  @override
  String monthFastedSummary(int fasted, int due) {
    return 'هذا الشهر: $fasted من $due من أيام الصيام';
  }

  @override
  String get trackerEmpty => 'سجّل الأيام التي تصومها لتبدأ سلسلتك.';

  @override
  String get noFastingDaysYet => 'لا توجد أيام صيام حتى الآن.';

  @override
  String get fastLogSaveFailed => 'تعذّر حفظ سجل الصيام';

  @override
  String get fastLogLoadFailed => 'تعذّر تحميل سجل الصيام';

  @override
  String get qadaTitle => 'صيام القضاء';

  @override
  String get qadaDaysLeft => 'أيام متبقية للقضاء';

  @override
  String qadaMadeUpOfOwed(int madeUp, int owed) {
    return 'قُضي $madeUp من $owed';
  }

  @override
  String qadaHomeSummary(int count) {
    return 'أيام القضاء المتبقية: $count';
  }

  @override
  String ramadanOfYear(String year) {
    return 'رمضان $year هـ';
  }

  @override
  String daysUntilRamadan(int count) {
    return 'الأيام المتبقية حتى رمضان: $count';
  }

  @override
  String get qadaNoneOwed => 'لا يوجد صيام قضاء مستحق.';

  @override
  String get qadaAddOwed => 'إضافة أيام مستحقة';

  @override
  String get qadaOwedDialogTitle => 'أيام مستحقة من رمضان';

  @override
  String get qadaOwedDialogHint =>
      'الأيام التي أفطرتها ولم تُسجَّل في التقويم.';

  @override
  String get qadaOwedYear => 'رمضان عام';

  @override
  String get qadaOwedDays => 'الأيام المستحقة';

  @override
  String get addOneDay => 'إضافة يوم';

  @override
  String get removeOneDay => 'إزالة يوم';

  @override
  String get missed => 'أفطرت';

  @override
  String get madeUp => 'قضاء';

  @override
  String get makeUpFast => 'صيام قضاء';

  @override
  String get makeUpFastHint => 'يُحتسب من الأيام المستحقة عليك';

  @override
  String get qadaExplanation =>
      'سجّل أيام رمضان التي أفطرتها في التقويم، أو أضف أيامًا مستحقة من أعوام سابقة. كل يوم قضاء يسدّ أقدم رمضان أولًا، ويُحتسب أيضًا في سلسلتك ومجاميعك.';

  @override
  String get qadaSaveFailed =>
      'تعذّر الحفظ. لا يكون صيام القضاء في رمضان ولا في العيد ولا في يوم لم يأتِ بعد.';

  @override
  String get logMakeUpFast => 'تسجيل يوم قضاء';

  @override
  String get pickMakeUpDay => 'يوم صيام القضاء';

  @override
  String get recentMakeUps => 'آخر أيام القضاء';

  @override
  String get removeMakeUp => 'حذف يوم القضاء هذا';

  @override
  String get noMakeUpDayAvailable =>
      'لا يوجد يوم يمكن تسجيله بعد: لا يكون القضاء في رمضان ولا في العيد.';

  @override
  String qadaReminderTitle(int daysBefore) {
    String _temp0 = intl.Intl.pluralLogic(
      daysBefore,
      locale: localeName,
      other: 'بعد $daysBefore يوماً: يوم مناسب للقضاء',
      few: 'بعد $daysBefore أيام: يوم مناسب للقضاء',
      two: 'بعد يومين: يوم مناسب للقضاء',
      one: 'غداً: يوم مناسب للقضاء',
      zero: 'اليوم: يوم مناسب للقضاء',
    );
    return '$_temp0';
  }

  @override
  String qadaReminderBody(int remaining) {
    return 'أيام القضاء المتبقية: $remaining';
  }

  @override
  String mergedReminderTitle(int daysBefore, String type) {
    String _temp0 = intl.Intl.pluralLogic(
      daysBefore,
      locale: localeName,
      other: 'بعد $daysBefore يوماً: $type + قضاء',
      few: 'بعد $daysBefore أيام: $type + قضاء',
      two: 'بعد يومين: $type + قضاء',
      one: 'غداً: $type + قضاء',
      zero: 'اليوم: $type + قضاء',
    );
    return '$_temp0';
  }

  @override
  String mergedReminderBody(String type, int remaining) {
    return 'صُمه بنية القضاء فيُحتسب لـ$type أيضًا. أيام القضاء المتبقية: $remaining';
  }

  @override
  String ramadanCountdownTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'رمضان بعد $count يوماً',
      few: 'رمضان بعد $count أيام',
      two: 'رمضان بعد يومين',
      one: 'رمضان غداً',
    );
    return '$_temp0';
  }

  @override
  String ramadanCountdownBody(int remaining) {
    return 'أيام القضاء المتبقية قبل رمضان: $remaining';
  }

  @override
  String get qadaReminders => 'تذكيرات القضاء';

  @override
  String get qadaRemindersOff => 'متوقفة';

  @override
  String get qadaRemindersIdle => 'مفعّلة. تبدأ عندما تكون عليك أيام قضاء.';

  @override
  String get weeklyReminder => 'أسبوعيًا';

  @override
  String get monthlyReminder => 'شهريًا';

  @override
  String get beforeRamadanReminder => 'قبل رمضان';

  @override
  String hijriDayOption(String day) {
    return 'اليوم $day من الشهر الهجري';
  }

  @override
  String get whiteDaysOption => 'الأيام البيض (13)';

  @override
  String daysBeforeOption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get addDaysBefore => 'إضافة';

  @override
  String get daysBeforeDialogTitle => 'عدد الأيام قبل رمضان';

  @override
  String daysBeforeInvalid(int max) {
    return 'أدخل رقمًا من 1 إلى $max';
  }

  @override
  String get reminderTimeLabel => 'الوقت';

  @override
  String weeklySummary(String days) {
    return 'أسبوعيًا: $days';
  }

  @override
  String monthlySummary(String day) {
    return 'شهريًا: اليوم $day';
  }

  @override
  String beforeRamadanSummary(String days) {
    return 'قبل رمضان: $days';
  }

  @override
  String get qadaRemindersFootnote =>
      'تتجاوز تذكيرات القضاء رمضان والعيدين والأيام التي صمتها، وتتوقف عندما لا يبقى عليك قضاء. وفي أيام صيام السنة تُدمج مع تذكير ذلك اليوم.';

  @override
  String get suggestedPace => 'الوتيرة المقترحة';

  @override
  String get suggestedPaceHint =>
      'يختار لك أيام القضاء، مقدّمًا الاثنين والخميس، ويتكيّف كلما تغيّر ما عليك.';

  @override
  String qadaPaceWeekly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لتُتمّ القضاء قبل رمضان، صُم $count يوم قضاء كل أسبوع.',
      many: 'لتُتمّ القضاء قبل رمضان، صُم $count يومًا من القضاء كل أسبوع.',
      few: 'لتُتمّ القضاء قبل رمضان، صُم $count أيام قضاء كل أسبوع.',
      two: 'لتُتمّ القضاء قبل رمضان، صُم يومَي قضاء كل أسبوع.',
      one: 'لتُتمّ القضاء قبل رمضان، صُم يوم قضاء واحدًا كل أسبوع.',
      zero: 'لا يلزمك صيام قضاء هذا الأسبوع لتُتمّه قبل رمضان.',
    );
    return '$_temp0';
  }

  @override
  String get qadaPaceEveryDay =>
      'لتُتمّ القضاء قبل رمضان، صُم كل يوم يجوز فيه القضاء.';

  @override
  String qadaPaceNotEnough(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'لم يبقَ قبل رمضان إلا $count يوم، وهي أقل مما عليك. صُم ما استطعت منها، ويبقى الباقي عليك بعد رمضان.',
      many:
          'لم يبقَ قبل رمضان إلا $count يومًا، وهي أقل مما عليك. صُم ما استطعت منها، ويبقى الباقي عليك بعد رمضان.',
      few:
          'لم يبقَ قبل رمضان إلا $count أيام، وهي أقل مما عليك. صُم ما استطعت منها، ويبقى الباقي عليك بعد رمضان.',
      two: 'لم يبقَ قبل رمضان إلا يومان، وهما أقل مما عليك. صُمهما، ويبقى الباقي عليك بعد رمضان.',
      one: 'لم يبقَ قبل رمضان إلا يوم واحد، وهو أقل مما عليك. صُمه، ويبقى الباقي عليك بعد رمضان.',
      zero: 'لم يبقَ قبل رمضان يوم تقضي فيه ما عليك، ويبقى القضاء عليك بعده.',
    );
    return '$_temp0';
  }

  @override
  String qadaPaceNext(String date) {
    return 'التالي: $date';
  }

  @override
  String qadaPaceLineWeekly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الوتيرة المقترحة: $count يوم في الأسبوع',
      many: 'الوتيرة المقترحة: $count يومًا في الأسبوع',
      few: 'الوتيرة المقترحة: $count أيام في الأسبوع',
      two: 'الوتيرة المقترحة: يومان في الأسبوع',
      one: 'الوتيرة المقترحة: يوم واحد في الأسبوع',
      zero: 'الوتيرة المقترحة: لا أيام هذا الأسبوع',
    );
    return '$_temp0';
  }

  @override
  String get qadaPaceLineEveryDay => 'الوتيرة المقترحة: كل يوم تستطيعه';

  @override
  String qadaPaceLineNotEnough(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لم يبقَ للقضاء قبل رمضان إلا $count يوم',
      many: 'لم يبقَ للقضاء قبل رمضان إلا $count يومًا',
      few: 'لم يبقَ للقضاء قبل رمضان إلا $count أيام',
      two: 'لم يبقَ للقضاء قبل رمضان إلا يومان',
      one: 'لم يبقَ للقضاء قبل رمضان إلا يوم واحد',
      zero: 'لم يبقَ يوم للقضاء قبل رمضان',
    );
    return '$_temp0';
  }

  @override
  String get settings => 'الإعدادات';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingSaveFailed =>
      'تعذّر حفظ هذا الإعداد. سيبقى مطبّقًا حتى إغلاق التطبيق.';

  @override
  String get theme => 'السمة';

  @override
  String get themeSystem => 'حسب إعداد النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsCalendar => 'التقويم';

  @override
  String get hijriAdjustment => 'تعديل التاريخ الهجري';

  @override
  String get hijriAdjustmentExplanation =>
      'قد تبدأ الشهور في بلدك قبل تقويم أم القرى أو بعده بيوم بحسب رؤية الهلال. إن اختلف التاريخ الهجري المحلي فعدّله هنا، وسيتبعه التقويم وأيام الصيام والتذكيرات.';

  @override
  String hijriAdjustmentToday(String date) {
    return 'اليوم: $date';
  }

  @override
  String get hijriOffsetNone => 'دون تعديل';

  @override
  String hijriOffsetAdd(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'إضافة $days يومًا',
      few: 'إضافة $days أيام',
      two: 'إضافة يومين',
      one: 'إضافة يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String hijriOffsetSubtract(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'طرح $days يومًا',
      few: 'طرح $days أيام',
      two: 'طرح يومين',
      one: 'طرح يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get notificationTone => 'صوت التذكير';

  @override
  String get notificationToneSystem => 'صوت النظام الافتراضي';

  @override
  String get notificationToneSoftChime => 'رنين هادئ';

  @override
  String get notificationToneBell => 'جرس';

  @override
  String get notificationToneGentle => 'نغمة لطيفة';

  @override
  String get notificationToneVibrateOnly => 'اهتزاز فقط';

  @override
  String get notificationToneSilent => 'صامت';

  @override
  String notificationTonePlay(String tone) {
    return 'تجربة $tone';
  }

  @override
  String get notificationTonePreviewTitle => 'هكذا ستبدو تذكيراتك';

  @override
  String notificationTonePreviewBody(String tone) {
    return 'صوت التذكير: $tone';
  }

  @override
  String get notificationTonePreviewFailed => 'تعذّر تشغيل الصوت.';

  @override
  String get duasTitle => 'الأدعية والنية';

  @override
  String get duasAboutDesc =>
      'النية، ودعاء الإفطار وليلة القدر، والحديث الوارد في كل يوم صيام، مع مصادرها. متاحة دون اتصال.';

  @override
  String get duasOpen => 'الأدعية';

  @override
  String get duasFilterAll => 'الكل';

  @override
  String get duaSectionIntention => 'النية';

  @override
  String get duaSectionBreakingTheFast => 'الإفطار';

  @override
  String get duaSectionLaylatAlQadr => 'ليلة القدر';

  @override
  String get duaSectionVirtue => 'فضل كل صيام';

  @override
  String get duaIntentionTitle => 'النية';

  @override
  String get duaIntentionNote => 'النية محلها القلب، ولا يلزم التلفظ بها.';

  @override
  String get duaIftarTitle => 'عند الإفطار';

  @override
  String get duaIftarAsGuestTitle => 'إذا أفطرت عند أحد';

  @override
  String get duaLaylatAlQadrTitle => 'في ليلة القدر';

  @override
  String duaSources(String sources) {
    return 'المصدر: $sources';
  }

  @override
  String get duaSourceSeparator => '؛ ';

  @override
  String hadithSourceBukhari(String number) {
    return 'صحيح البخاري $number';
  }

  @override
  String hadithSourceMuslim(String number) {
    return 'صحيح مسلم $number';
  }

  @override
  String hadithSourceAbuDawud(String number) {
    return 'سنن أبي داود $number';
  }

  @override
  String hadithSourceTirmidhi(String number) {
    return 'جامع الترمذي $number';
  }

  @override
  String hadithSourceNasai(String number) {
    return 'سنن النسائي $number';
  }

  @override
  String hadithSourceIbnMajah(String number) {
    return 'سنن ابن ماجه $number';
  }

  @override
  String duaCopy(String title) {
    return 'نسخ $title';
  }

  @override
  String get duaCopied => 'تم النسخ';

  @override
  String get shareDay => 'مشاركة';

  @override
  String shareDayTooltip(String type) {
    return 'مشاركة $type صورةً';
  }

  @override
  String shareDayHeadline(int days, String type) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'صيام بعد $days يومًا: $type',
      few: 'صيام بعد $days أيام: $type',
      two: 'صيام بعد يومين: $type',
      one: 'صيام الغد: $type',
      zero: 'صيام اليوم: $type',
    );
    return '$_temp0';
  }

  @override
  String shareDayText(
    String headline,
    String hijriDate,
    String gregorianDate,
    String appName,
  ) {
    return '$headline، $hijriDate ($gregorianDate). مشاركة من تطبيق $appName.';
  }

  @override
  String get shareDayFailed => 'تعذّرت مشاركة هذا اليوم. حاول مرة أخرى.';

  @override
  String get cityPickerTitle => 'اختر مدينة';

  @override
  String get cityPickerSearchHint => 'ابحث باسم المدينة أو الدولة';

  @override
  String get cityPickerClearSearch => 'مسح البحث';

  @override
  String cityPickerNoResults(String query) {
    return 'لا توجد مدينة تطابق «$query». جرّب مدينة كبيرة قريبة.';
  }

  @override
  String skySunrise(String time) {
    return 'الشروق $time';
  }

  @override
  String skySunset(String time) {
    return 'الغروب $time';
  }

  @override
  String skyMoonrise(String time) {
    return 'شروق القمر $time';
  }

  @override
  String get skyDaytime => 'النهار';

  @override
  String get skyNight => 'الليل';

  @override
  String get skyDawn => 'الفجر';

  @override
  String get skyDusk => 'الغسق';

  @override
  String skyOver(String place) {
    return 'السماء فوق $place';
  }

  @override
  String skyOverApproximate(String place) {
    return 'السماء فوق $place، وهو موقع تقريبي';
  }

  @override
  String get skySunUp => 'الشمس فوق الأفق';

  @override
  String skyMoonUp(String phase, String percent) {
    return 'القمر فوق الأفق: $phase، مضاء بنسبة $percent';
  }

  @override
  String skyMoonDown(String phase, String percent) {
    return 'القمر تحت الأفق: $phase، مضاء بنسبة $percent';
  }

  @override
  String get moonNew => 'محاق';

  @override
  String get moonWaxingCrescent => 'هلال متزايد';

  @override
  String get moonFirstQuarter => 'تربيع أول';

  @override
  String get moonWaxingGibbous => 'أحدب متزايد';

  @override
  String get moonFull => 'بدر';

  @override
  String get moonWaningGibbous => 'أحدب متناقص';

  @override
  String get moonLastQuarter => 'تربيع أخير';

  @override
  String get moonWaningCrescent => 'هلال متناقص';

  @override
  String get locationApproximate => 'موقع تقريبي · حدِّد موقعك';

  @override
  String get locationMyLocation => 'موقعي';

  @override
  String get locationLocating => 'جارٍ تحديد الموقع…';

  @override
  String get locationChipHint => 'تغيير الموقع';

  @override
  String get locationSheetTitle => 'حدِّد موقعك';

  @override
  String get locationSheetBody =>
      'تُرسم السماء حسب موقعك التقريبي، ويبقى الموقع على هذا الجهاز فقط.';

  @override
  String get locationUseDevice => 'استخدم موقعي';

  @override
  String get locationUseDeviceDetail => 'تقريبي، في حدود كيلومتر. يطلب الإذن.';

  @override
  String get locationChooseCity => 'اختر مدينة';

  @override
  String get locationChooseCityDetail => 'يعمل دون اتصال ودون أي إذن';

  @override
  String get locationDenied =>
      'لم يُمنح إذن الموقع. يمكنك اختيار مدينة بدلًا من ذلك.';

  @override
  String get locationDeniedForever =>
      'الموقع محظور على فاصومو. اسمح به من الإعدادات، أو اختر مدينة.';

  @override
  String get locationServiceOff =>
      'خدمات الموقع متوقفة. شغّلها، أو اختر مدينة.';

  @override
  String get locationUnavailable =>
      'تعذّر تحديد موقعك. حاول مرة أخرى، أو اختر مدينة.';

  @override
  String get openSettings => 'الإعدادات';

  @override
  String get settingsPrayerTimes => 'مواقيت الصلاة';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get prayerMethod => 'طريقة الحساب';

  @override
  String get prayerMethodAutomatic => 'تلقائي (حسب الدولة)';

  @override
  String prayerMethodAutomaticResolved(String method) {
    return 'تلقائي: $method';
  }

  @override
  String get prayerMethodUmmAlQura => 'أم القرى، مكة المكرمة';

  @override
  String get prayerMethodEgyptian => 'الهيئة المصرية العامة للمساحة';

  @override
  String get prayerMethodMuslimWorldLeague => 'رابطة العالم الإسلامي';

  @override
  String get prayerMethodIsna => 'الجمعية الإسلامية لأمريكا الشمالية';

  @override
  String get prayerMethodKarachi => 'جامعة العلوم الإسلامية، كراتشي';

  @override
  String get prayerMethodDubai => 'دبي';

  @override
  String get prayerMethodKuwait => 'الكويت';

  @override
  String get prayerMethodQatar => 'قطر';

  @override
  String get prayerMethodSingapore => 'سنغافورة (المجلس الإسلامي)';

  @override
  String get prayerMethodTurkey => 'تركيا (رئاسة الشؤون الدينية)';

  @override
  String get prayerMethodTehran => 'معهد الجيوفيزياء، طهران';

  @override
  String get asrMethod => 'العصر';

  @override
  String get asrMethodStandard => 'الجمهور (الشافعي والمالكي والحنبلي)';

  @override
  String get asrMethodHanafi => 'الحنفي';

  @override
  String get highLatitudeRule => 'خطوط العرض العليا';

  @override
  String get highLatitudeMiddle => 'منتصف الليل';

  @override
  String get highLatitudeSeventh => 'سُبع الليل';

  @override
  String get highLatitudeAngle => 'زاوية الشفق';

  @override
  String get highLatitudeHint =>
      'للأماكن التي لا تُظلم فيها السماء بما يكفي للفجر أو العشاء';

  @override
  String get prayerAdjustments => 'تعديل المواقيت';

  @override
  String get prayerAdjustmentsHint =>
      'دقائق تُضاف إلى كل وقت أو تُطرح منه لتوافق مسجدك';

  @override
  String get prayerAdjustmentsNone => 'بلا تعديل';

  @override
  String prayerAdjustmentMinutes(String minutes) {
    return '$minutes د';
  }

  @override
  String prayerAdjustmentItem(String prayer, String minutes) {
    return '$prayer $minutes';
  }

  @override
  String prayerAdjustEarlier(String prayer) {
    return 'تقديم $prayer دقيقة';
  }

  @override
  String prayerAdjustLater(String prayer) {
    return 'تأخير $prayer دقيقة';
  }

  @override
  String get reset => 'إعادة الضبط';

  @override
  String ramadanStartsOn(String date) {
    return 'يُتوقَّع أن يبدأ يوم $date';
  }

  @override
  String ramadanFirstSuhoor(String time) {
    return 'ينتهي أول سحور عند $time (الفجر)';
  }

  @override
  String ramadanDayOf(int day, int days) {
    return 'اليوم $day من $days';
  }

  @override
  String ramadanIftarIn(String duration) {
    return 'الإفطار بعد $duration';
  }

  @override
  String ramadanSuhoorEndsIn(String duration) {
    return 'ينتهي السحور بعد $duration';
  }

  @override
  String durationHoursMinutes(int hours, String minutes) {
    return '$hours س $minutes د';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String durationSpoken(int hours, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours ساعة و',
      many: '$hours ساعة و',
      few: '$hours ساعات و',
      two: 'ساعتين و',
      one: 'ساعة و',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes دقيقة',
      many: '$minutes دقيقة',
      few: '$minutes دقائق',
      two: 'دقيقتين',
      one: 'دقيقة',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get ramadanSuhoorEnds => 'ينتهي السحور';

  @override
  String get ramadanIftar => 'الإفطار';

  @override
  String ramadanTimesFor(String place, String method) {
    return '$place · $method';
  }

  @override
  String ramadanTimesApproximate(String place) {
    return 'المواقيت لـ$place حتى تحدد موقعك';
  }

  @override
  String get ramadanComplete => 'اكتمل رمضان. عيد مبارك!';

  @override
  String get ramadanChecklistTitle => 'اليوم';

  @override
  String get ramadanTaraweeh => 'صلاة التراويح';

  @override
  String get ramadanQuranPages => 'صفحات القرآن';

  @override
  String ramadanQuranPagesValue(int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages صفحة',
      many: '$pages صفحة',
      few: '$pages صفحات',
      two: 'صفحتان',
      one: 'صفحة واحدة',
      zero: 'لا صفحات',
    );
    return '$_temp0';
  }

  @override
  String get ramadanQuranPageAdd => 'إضافة صفحة';

  @override
  String get ramadanQuranPageRemove => 'إزالة صفحة';

  @override
  String get ramadanPrayerTimesToday => 'مواقيت الصلاة اليوم';

  @override
  String get ramadanChecklistLoadFailed => 'تعذّر تحميل قائمة اليوم.';

  @override
  String get ramadanChecklistSaveFailed => 'تعذّر حفظ قائمة اليوم.';

  @override
  String suhoorNotificationTitle(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'ينتهي السحور بعد $minutes دقيقة',
      many: 'ينتهي السحور بعد $minutes دقيقة',
      few: 'ينتهي السحور بعد $minutes دقائق',
      two: 'ينتهي السحور بعد دقيقتين',
      one: 'ينتهي السحور بعد دقيقة',
      zero: 'انتهى وقت السحور',
    );
    return '$_temp0';
  }

  @override
  String suhoorNotificationBody(String time) {
    return 'يؤذَّن للفجر عند $time. أتمّ سحورك وانوِ الصيام.';
  }

  @override
  String iftarNotificationTitle(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'الإفطار بعد $minutes دقيقة',
      many: 'الإفطار بعد $minutes دقيقة',
      few: 'الإفطار بعد $minutes دقائق',
      two: 'الإفطار بعد دقيقتين',
      one: 'الإفطار بعد دقيقة',
      zero: 'حان وقت الإفطار',
    );
    return '$_temp0';
  }

  @override
  String iftarNotificationBody(String time) {
    return 'يؤذَّن للمغرب عند $time. تقبّل الله صيامك.';
  }

  @override
  String get suhoorReminder => 'السحور';

  @override
  String get iftarReminder => 'الإفطار';

  @override
  String iftarMinutesBefore(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'قبل المغرب بـ$minutes د',
      zero: 'عند المغرب',
    );
    return '$_temp0';
  }

  @override
  String get suhoorIftarOtherDays => 'في أيام الصيام الأخرى أيضًا';

  @override
  String get suhoorIftarOtherDaysDetail =>
      'الاثنين والخميس والأيام البيض وعرفة وغيرها';

  @override
  String homeWidgetNextFast(int days, String type) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$type بعد $days يوم',
      many: '$type بعد $days يوماً',
      few: '$type بعد $days أيام',
      two: '$type بعد يومين',
      one: 'غداً: $type',
      zero: 'اليوم: $type',
    );
    return '$_temp0';
  }

  @override
  String get homeWidgetOpenApp => 'افتح فاصومو للتحديث';

  @override
  String get settingsBackup => 'النسخ الاحتياطي';

  @override
  String get backupExport => 'تصدير نسخة احتياطية';

  @override
  String get backupExportSubtitle =>
      'احفظ تذكيراتك وإعداداتك وسجل صيامك في ملف. الملف غير مشفّر.';

  @override
  String get backupRestore => 'الاستعادة من ملف';

  @override
  String get backupRestoreSubtitle =>
      'استرجع نسخة احتياطية، على هاتف جديد مثلًا';

  @override
  String get backupInProgress => 'جارٍ العمل على النسخة الاحتياطية…';

  @override
  String get backupRestoreConfirmTitle => 'الاستعادة من نسخة احتياطية؟';

  @override
  String get backupRestoreConfirmBody =>
      'ستُستبدل تذكيراتك وإعداداتك وسجل صيامك بما في النسخة الاحتياطية التي تختارها، ويبقى ما لا تتضمنه النسخة كما هو. لا يمكن التراجع عن ذلك.';

  @override
  String get backupRestoreConfirmAction => 'اختيار ملف';

  @override
  String get backupExported => 'النسخة الاحتياطية جاهزة';

  @override
  String get backupRestored => 'تمت استعادة النسخة الاحتياطية';

  @override
  String get backupRestoredWithSkipped =>
      'تمت استعادة النسخة الاحتياطية، مع تجاوز أجزاء من إصدار أحدث من فاصومو.';

  @override
  String get backupErrorNewerVersion =>
      'أُنشئت هذه النسخة بإصدار أحدث من فاصومو. حدّث التطبيق ثم حاول مرة أخرى.';

  @override
  String get backupErrorCorrupt =>
      'هذا الملف ليس نسخة احتياطية من فاصومو، أو أنه تالف. لم يتغيّر شيء.';

  @override
  String get backupErrorChecksum =>
      'تغيّرت هذه النسخة أو تلفت بعد إنشائها. لم يتغيّر شيء.';

  @override
  String get backupErrorRestoreStorage =>
      'تعذّر حفظ البيانات المستعادة، لذا لم يتغيّر شيء.';

  @override
  String get backupErrorFile => 'تعذّرت قراءة هذا الملف. لم يتغيّر شيء.';

  @override
  String get backupErrorExport =>
      'تعذّر إنشاء النسخة الاحتياطية. حاول مرة أخرى.';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get onboardingNext => 'التالي';

  @override
  String get onboardingBack => 'السابق';

  @override
  String get onboardingLater => 'لاحقًا';

  @override
  String onboardingStepOf(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get onboardingWelcomeTitle => 'أهلًا بك في فاصومو';

  @override
  String get onboardingWelcomeBody =>
      'يعرض فاصومو أيام الصيام المستحبة والواجبة في العام الهجري، ويذكّرك قبل كل منها.';

  @override
  String get onboardingLanguageTitle => 'اختر لغتك';

  @override
  String get onboardingFastsTitle => 'أيّ أيام الصيام تهمّك؟';

  @override
  String get onboardingFastsBody =>
      'سيصلك تذكير قبل كل يوم تختاره، ويمكنك تغيير ذلك في أي وقت من التذكيرات.';

  @override
  String get onboardingFastsNone =>
      'لن تُضبط أي تذكيرات. يمكنك تفعيلها لاحقًا من التذكيرات.';

  @override
  String get onboardingSpecialDays => 'عرفة وعاشوراء وتاسوعاء';

  @override
  String get onboardingTimeTitle => 'متى نذكّرك؟';

  @override
  String get onboardingTimeBody =>
      'ينطبق هذا على كل التذكيرات التي اخترتها، ويمكنك تغيير كل منها لاحقًا.';

  @override
  String get onboardingEveningBefore => 'مساء اليوم السابق';

  @override
  String get onboardingMorningOf => 'صباح يوم الصيام';

  @override
  String get onboardingPickTime => 'تغيير وقت التذكير';

  @override
  String get onboardingLocationTitle => 'أين أنت؟';

  @override
  String get onboardingLocationBody =>
      'يرسم موقعك السماء الحقيقية في الرئيسية ويحدد مواقيت الصلاة. ويبقى على هذا الجهاز.';

  @override
  String onboardingLocationSet(String place) {
    return 'تم تحديد الموقع: $place';
  }

  @override
  String get onboardingNotificationsTitle => 'لا يفوتك صيام';

  @override
  String get onboardingNotificationsBody =>
      'يحتاج فاصومو إلى إذن الإشعارات لتصلك التذكيرات قبل كل صيام.';

  @override
  String get onboardingAllowNotifications => 'السماح بالإشعارات';

  @override
  String get onboardingNotNow => 'ليس الآن';

  @override
  String get onboardingSaveFailed =>
      'تعذّر حفظ اختياراتك. حاول مرة أخرى، أو تخطَّ.';

  @override
  String get nightSectionTitle => 'السحور والإفطار والقيام';

  @override
  String get qiyamReminder => 'قيام الليل';

  @override
  String get nightAlarmBoth => 'القيام والسحور';

  @override
  String get qiyamEveryNight => 'كل ليلة، طوال العام';

  @override
  String get qiyamLastThird => 'بداية الثلث الأخير';

  @override
  String get qiyamLastThirdDetail => 'يتغير مع المغرب والفجر كل ليلة';

  @override
  String get qiyamBeforeFajr => 'وقت قبل الفجر';

  @override
  String get qiyamBeforeFajrDetail => 'اختر من 30 دقيقة إلى 4 ساعات';

  @override
  String get qiyamLastThirdSummary => 'الثلث الأخير من الليل، كل ليلة';

  @override
  String durationHours(int hours) {
    return '$hours س';
  }

  @override
  String timeBeforeFajr(String duration) {
    return 'قبل الفجر بـ$duration';
  }

  @override
  String tonightAt(String time) {
    return 'الليلة عند $time';
  }

  @override
  String todayAt(String time) {
    return 'اليوم عند $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'غدًا عند $time';
  }

  @override
  String dayAt(String day, String time) {
    return '$day عند $time';
  }

  @override
  String get startsWithRamadan => 'يبدأ مع رمضان';

  @override
  String get nightTimesMissing => 'لا توجد أوقات لليل في موقعك الآن';

  @override
  String get reminderIsOff => 'متوقف';

  @override
  String nightBarRings(String time) {
    return 'يرن $time';
  }

  @override
  String nightBarNotifies(String time) {
    return '$time';
  }

  @override
  String prayerAt(String prayer, String time) {
    return '$prayer $time';
  }

  @override
  String nightBarSpoken(String maghrib, String fajr, String time) {
    return 'من المغرب عند $maghrib إلى الفجر عند $fajr. الموعد $time.';
  }

  @override
  String get suhoorSheetHint => 'في كل يوم من رمضان';

  @override
  String get suhoorHowLong => 'كم قبل الفجر';

  @override
  String get iftarSheetHint => 'في كل يوم من رمضان، عند المغرب أو قبله بقليل';

  @override
  String get alarmOption => 'منبّه';

  @override
  String get notificationOption => 'إشعار';

  @override
  String get alarmSoundLabel => 'صوت المنبّه';

  @override
  String get alarmSoundSystem => 'صوت منبّه الهاتف';

  @override
  String get alarmSnoozeLabel => 'غفوة';

  @override
  String get alarmTry => 'جرّب المنبّه';

  @override
  String get alarmTryStarted => 'سيرن بعد 10 ثوانٍ. اقفل هاتفك لتراه.';

  @override
  String get alarmTryFailed => 'تعذّر ضبط المنبّه.';

  @override
  String get alarmTryBody => 'هكذا سيوقظك.';

  @override
  String get alarmNotAllowed =>
      'هاتفك لا يسمح لفاصومو بتشغيل المنبّهات بعد، لذلك سيصلك كإشعار عادي.';

  @override
  String get alarmAllow => 'السماح بالمنبّهات';

  @override
  String get alarmLockScreenOff => 'يرن، لكنه لا يظهر على شاشة القفل بعد.';

  @override
  String get alarmUnsupported =>
      'لا يمكن للتطبيقات تشغيل المنبّهات إلا من iOS 26. في هذا الإصدار تصلك ثلاثة إشعارات متتالية قد يكتمها الوضع الصامت.';

  @override
  String get alarmPermissionTitle => 'دع فاصومو يوقظك';

  @override
  String get alarmPermissionBody =>
      'يحتاج هاتفك إلى إذنك قبل أن يرن أي تطبيق كمنبّه.';

  @override
  String get alarmPermissionExact => 'المنبّهات والتذكيرات';

  @override
  String get alarmPermissionExactDetail =>
      'يرن في الدقيقة المحددة، حتى والهاتف في وضع السكون.';

  @override
  String get alarmPermissionLock => 'الظهور على شاشة القفل';

  @override
  String get alarmPermissionLockDetail => 'لتوقفه أو تؤجله دون فتح القفل.';

  @override
  String get alarmPermissionAllow => 'السماح';

  @override
  String get alarmPermissionAllowed => 'مسموح';

  @override
  String get alarmPermissionNote =>
      'بدونهما سيصلك إشعار عادي قد يتأخر أو يكتمه الوضع الصامت.';

  @override
  String get alarmPermissionDone => 'تم';

  @override
  String get alarmPermissionSkip => 'استخدام الإشعارات بدلًا من ذلك';

  @override
  String coverageTitle(String date) {
    return 'مضبوطة حتى $date';
  }

  @override
  String get coverageBody =>
      'يُضاف المزيد كلما فتحت التطبيق. وسنذكّرك قبل أن تنتهي.';

  @override
  String get qiyamLastThirdNotificationTitle => 'بدأ الثلث الأخير من الليل';

  @override
  String get qiyamNotificationTitle => 'حان وقت قيام الليل';

  @override
  String qiyamNotificationBody(String time) {
    return 'يؤذَّن للفجر عند $time.';
  }

  @override
  String get qiyamSuhoorNotificationTitle => 'حان وقت القيام والسحور';

  @override
  String get alarmStop => 'إيقاف';

  @override
  String alarmSnooze(int minutes) {
    return 'غفوة $minutes د';
  }

  @override
  String get runOutAlarmsTitle => 'تنتهي منبّهاتك بعد 3 أيام';

  @override
  String get runOutAlarmsBody => 'افتح فاصومو لتستمر منبّهاتك وتذكيرات الصيام.';

  @override
  String get runOutAlarmsLastTitle => 'الليلة آخر منبّه لك';

  @override
  String get runOutAlarmsLastBody =>
      'افتح فاصومو الآن، وإلا ستتوقف منبّهاتك بعد الليلة.';

  @override
  String get runOutRemindersTitle => 'تنتهي تذكيراتك بعد 3 أيام';

  @override
  String get runOutRemindersBody => 'افتح فاصومو لتستمر.';

  @override
  String get runOutRemindersLastTitle => 'توشك تذكيراتك أن تتوقف';

  @override
  String get runOutRemindersLastBody => 'افتح فاصومو الآن لتستمر.';
}
