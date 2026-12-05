// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AppLocalizationsKk extends AppLocalizations {
  AppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get appTitle => 'KeregePOS';

  @override
  String get appRegion => 'QAZAQSTAN';

  @override
  String get navPos => 'КАССА';

  @override
  String get navShift => 'ТАРИХ';

  @override
  String get navProducts => 'ТАУАРЛАР';

  @override
  String get navStaff => 'ҚЫЗМЕТКЕРЛЕР';

  @override
  String get navDebts => 'ҚАРЫЗДАР';

  @override
  String get navAnalytics => 'АНАЛИТИКА';

  @override
  String get navDelivery => 'ЖЕТКІЗУ';

  @override
  String get navApproval => 'МАҚҰЛДАУ';

  @override
  String get navAudit => 'АУДИТ';

  @override
  String get navSettings => 'БАПТАУЛАР';

  @override
  String get navPosShort => 'Касса';

  @override
  String get navShiftShort => 'Тарих';

  @override
  String get navMore => 'Тағы';

  @override
  String get navProductsShort => 'Тауарлар';

  @override
  String get navStaffShort => 'Қызметкерлер';

  @override
  String get navDebtsShort => 'Қарыздар';

  @override
  String get navAnalyticsShort => 'Аналитика';

  @override
  String get navDeliveryShort => 'Жеткізу';

  @override
  String get navApprovalShort => 'Мақұлдау';

  @override
  String get navAuditShort => 'Аудит';

  @override
  String get navSettingsShort => 'Баптаулар';

  @override
  String get modeCashier => 'Касса';

  @override
  String get modeOwner => 'Иесі';

  @override
  String get logout => 'Жүйеден шығу';

  @override
  String get systemOnline => 'Жүйе онлайн';

  @override
  String get shiftOpened => 'Ауысым ашық';

  @override
  String get shiftClosed => 'Ауысым жабық';

  @override
  String get roleOwner => 'Иесі';

  @override
  String get roleAdmin => 'Әкімші';

  @override
  String get roleSeniorCashier => 'Аға кассир';

  @override
  String get roleSeniorCashierShort => 'Аға кассир';

  @override
  String get roleManager => 'Менеджер';

  @override
  String get roleCashier => 'Кассир';

  @override
  String get cancel => 'Болдырмау';

  @override
  String get ok => 'OK';

  @override
  String get close => 'Жабу';

  @override
  String get create => 'Жасау';

  @override
  String get delete => 'Жою';

  @override
  String get refresh => 'Жаңарту';

  @override
  String get add => 'Қосу';

  @override
  String get save => 'Сақтау';

  @override
  String get search => 'Іздеу';

  @override
  String get loadMore => 'Тағы жүктеу';

  @override
  String get noData => 'Деректер жоқ';

  @override
  String errorPrefix(String error) {
    return 'Қате: $error';
  }

  @override
  String get pinTerminal => 'Терминал #001';

  @override
  String get pinSelectProfile => 'ПРОФИЛЬДІ ТАҢДАҢЫЗ';

  @override
  String get pinCashierLabel => 'Кассир';

  @override
  String get pinEnterForLogin => 'Кіру үшін PIN енгізіңіз';

  @override
  String get pinChangeTerminal => 'Терминалды ауыстыру';

  @override
  String get pinWelcome => 'Қош келдіңіз';

  @override
  String get pinEnterCode => '4 санды PIN-кодты енгізіңіз';

  @override
  String get pinEncryptedAccess => 'ШИФРЛАНҒАН КІРУ';

  @override
  String get pinFirstRunTitle => 'Қош келдіңіз!';

  @override
  String get pinFirstRunSubtitle => 'Бірінші пайдаланушыны жасаңыз';

  @override
  String get pinFieldName => 'Аты';

  @override
  String get pinFieldPin => 'PIN-код (4 сан)';

  @override
  String get pinFieldConfirm => 'PIN-ді растаңыз';

  @override
  String get pinErrorLength => 'PIN 4 саннан тұруы керек';

  @override
  String get pinErrorMismatch => 'PIN-кодтар сәйкес келмейді';

  @override
  String get pinCreateAndLogin => 'Жасап кіру';

  @override
  String pinLockedMessage(String display) {
    return 'Құлыпталған: $display';
  }

  @override
  String get pinSec => 'сек.';

  @override
  String get paymentTitle => 'Төлем';

  @override
  String get paymentToPay => 'Төлеуге';

  @override
  String paymentVatLine(String amount) {
    return 'оның ішінде ҚҚС 12%: $amount';
  }

  @override
  String get paymentCash => 'Қолма-қол';

  @override
  String get paymentCard => 'Карта';

  @override
  String get paymentKaspiQR => 'Kaspi QR';

  @override
  String get paymentMix => 'Аралас';

  @override
  String get paymentChange => 'Қайтарым';

  @override
  String get paymentCardHint => 'Картаны терминалға тигізіңіз';

  @override
  String get paymentQRHint => 'Сатып алушыға QR-кодты көрсетіңіз';

  @override
  String paymentPayButton(String amount) {
    return 'Төлеу $amount';
  }

  @override
  String paymentPendingButton(String amount) {
    return 'Енгізіңіз $amount';
  }

  @override
  String get shiftNotOpened => 'Ауысым ашылмаған';

  @override
  String shiftCashierLabel(String name) {
    return 'Кассир: $name';
  }

  @override
  String get shiftCashInDrawer => 'Кассадағы қолма-қол (₸)';

  @override
  String get shiftOpen => 'Ауысымды ашу';

  @override
  String get shiftReconciliation => 'Ауысым тексеру';

  @override
  String get shiftCountCash => 'Қолма-қол санау';

  @override
  String get shiftCountInstruction =>
      'Кассадағы әрбір банкнот санын енгізіңіз.';

  @override
  String get shiftBanknote => 'БАНКНОТ';

  @override
  String get shiftCoin => 'ТИЫНДАР';

  @override
  String get shiftSubtotal => 'Жиыны';

  @override
  String get shiftManualAdjust => 'Қолмен түзету';

  @override
  String get shiftAdjustSubtitle =>
      'Тапшылық немесе артықшылық туралы жазбалар';

  @override
  String get shiftNote => 'Жазба';

  @override
  String get shiftStatCash => 'ҚОЛМА-ҚОЛ';

  @override
  String get shiftStatCard => 'КАРТА';

  @override
  String get shiftStatKaspiQR => 'KASPI QR';

  @override
  String get shiftStatReturns => 'ҚАЙТАРЫМДАР';

  @override
  String get shiftSummary => 'Ауысым қорытындысы';

  @override
  String get shiftStartBalance => 'Бастапқы қалдық';

  @override
  String get shiftCashSales => 'Қолма-қол сатылымдар';

  @override
  String get shiftReturnsPayouts => 'Қайтарымдар/Төлемдер';

  @override
  String get shiftExpectedBalance => 'КҮТІЛЕТІН ҚАЛДЫҚ';

  @override
  String get shiftCounted => 'САНАЛДЫ';

  @override
  String get shiftDiscrepancy => 'Алшақтық';

  @override
  String get shiftLabel => 'Ауысым';

  @override
  String shiftNumber(int number) {
    return 'Ауысым №$number';
  }

  @override
  String get shiftReceipts => 'чек';

  @override
  String get shiftCashStart => 'Бастапқы қолма-қол';

  @override
  String get shiftCurrentBalance => 'Ағымдағы қалдық';

  @override
  String get shiftCloseZReport => 'Ауысымды жабу (Z-есеп)';

  @override
  String get shiftCloseConfirmTitle => 'Ауысымды жабу керек пе?';

  @override
  String get shiftCloseConfirmBody =>
      'Z-есеп қалыптастырылады. Бұл әрекетті қайтару мүмкін емес.';

  @override
  String get shiftCloseButton => 'Ауысымды жабу';

  @override
  String get shiftCloseFooter =>
      'Ауысымды жабу арқылы кассадағы қолма-қол санағын растайсыз.';

  @override
  String get productsTitle => 'Тауарлар';

  @override
  String productsCountLabel(int count) {
    return 'каталогта $count позиция';
  }

  @override
  String get productsTotalStat => 'БАРЛЫҚ ТАУАРЛАР';

  @override
  String get productsWeightedStat => 'САЛМАҚТЫҚ';

  @override
  String get productsPieceStat => 'ДАНАЛЫҚ';

  @override
  String get productsAvgPriceStat => 'ОРТАША БАҒА';

  @override
  String get productsTotalShort => 'БАРЛЫҒЫ';

  @override
  String get productsAvgPriceShort => 'ОРТ. БАҒА';

  @override
  String get productsSearchHint => 'Атау немесе штрих-код бойынша іздеу...';

  @override
  String productsTabAll(int count) {
    return 'Барлығы ($count)';
  }

  @override
  String productsTabWeighted(int count) {
    return 'Салмақтық ($count)';
  }

  @override
  String productsTabPiece(int count) {
    return 'Даналық ($count)';
  }

  @override
  String get productsColName => 'ТАУАР';

  @override
  String get productsColBarcode => 'ШТРИХ-КОД';

  @override
  String get productsColVat => 'ҚҚС';

  @override
  String get productsColPrice => 'БАҒА';

  @override
  String get productsNotFound => 'Ештеңе табылмады';

  @override
  String get productsEmpty => 'Тауарлар жоқ';

  @override
  String get productsTryAnother => 'Басқа сұрауды қолданып көріңіз';

  @override
  String get productsEmptyHint =>
      'Бірінші тауарды қосыңыз немесе\nбаптауларда демо-деректерді жүктеңіз';

  @override
  String get productsDeleteConfirm => 'Тауарды жою керек пе?';

  @override
  String get productsNew => 'Жаңа тауар';

  @override
  String get productsFieldBarcode => 'Штрих-код (GTIN)';

  @override
  String get productsNkt => 'ҰТК';

  @override
  String get productsEnterBarcode => 'Штрих-кодты енгізіңіз';

  @override
  String get productsNktNotFound => 'ҰТК-да табылмады';

  @override
  String productsNktError(String error) {
    return 'ҰТК қатесі: $error';
  }

  @override
  String get productsFieldName => 'Атауы';

  @override
  String get productsFieldPrice => 'Бағасы (₸)';

  @override
  String get productsWeighted => 'Салмақтық тауар';

  @override
  String get productsWeightedSubPriceKg => 'Кг үшін баға';

  @override
  String get productsWeightedSubPricePcs => 'Дана үшін баға';

  @override
  String get productsTypeWeighted => 'Салмақтық';

  @override
  String get productsTypePiece => 'Даналық';

  @override
  String get cashiersTitle => 'Қызметкерлер';

  @override
  String cashiersCountLabel(int count) {
    return '$count қызметкер';
  }

  @override
  String get cashiersStatTotal => 'Барлығы';

  @override
  String get cashiersStatOwners => 'Иелері';

  @override
  String get cashiersStatManagers => 'Менеджерлер';

  @override
  String get cashiersColName => 'АТЫ';

  @override
  String get cashiersColRole => 'РӨЛІ';

  @override
  String get cashiersEmpty => 'Кассирлер жоқ';

  @override
  String get cashiersNew => 'Жаңа кассир';

  @override
  String get cashiersFieldName => 'Аты';

  @override
  String get cashiersFieldPin => 'PIN (4 сан)';

  @override
  String get cashiersFieldRole => 'Рөлі';

  @override
  String get cashiersEnterName => 'Атын енгізіңіз';

  @override
  String get debtsTitle => 'Қарыздар';

  @override
  String debtsCountLabel(int open, int clients) {
    return '$open ашық, $clients клиент';
  }

  @override
  String get debtsNewDebt => 'Жаңа қарыз';

  @override
  String get debtsTotalBanner => 'ЖАЛПЫ БЕРЕШЕК';

  @override
  String get debtsRecordsLabel => 'жазба';

  @override
  String debtsTabOpen(int count) {
    return 'Ашық ($count)';
  }

  @override
  String debtsTabAll(int count) {
    return 'Барлығы ($count)';
  }

  @override
  String get debtsEmpty => 'Қарыздар жоқ';

  @override
  String get debtsPayTitle => 'Қарызды өтеу';

  @override
  String debtsPayRemaining(String amount) {
    return 'Қалдық: $amount';
  }

  @override
  String get debtsFieldAmount => 'Сома (₸)';

  @override
  String get debtsEnterAmount => 'Соманы енгізіңіз';

  @override
  String get debtsPay => 'Төлеу';

  @override
  String get debtsCreateTitle => 'Қарызға сату';

  @override
  String get debtsFieldClient => 'Клиент';

  @override
  String get debtsFieldNote => 'Ескертпе';

  @override
  String get debtsSelectClient => 'Клиентті таңдаңыз';

  @override
  String get debtsRecord => 'Қарызды жазу';

  @override
  String get debtsClientDefault => 'Клиент';

  @override
  String get debtsPaid => 'Өтелді';

  @override
  String debtsOfTotal(String amount) {
    return '$amount ішінен';
  }

  @override
  String get debtsPayment => 'Төлем';

  @override
  String get debtsClosed => 'Жабық';

  @override
  String debtsPaidLabel(String amount) {
    return 'Өтелді: $amount';
  }

  @override
  String get analyticsTitle => 'Аналитика';

  @override
  String get analyticsSubtitle => 'Бизнеске шолу';

  @override
  String get analyticsToday => 'БҮГІН';

  @override
  String get analyticsYesterday => 'КЕШЕ';

  @override
  String get analyticsWeek => 'АПТА';

  @override
  String get analyticsMonth => 'АЙ';

  @override
  String get analyticsReceipts => 'чек';

  @override
  String get analyticsPaymentTypes => 'Төлем түрлері бойынша';

  @override
  String get analyticsTopProducts => 'Топ тауарлар (30 күн)';

  @override
  String get analyticsCashiers => 'Кассирлер';

  @override
  String get analyticsLowStock => 'Қалдықтар (аз)';

  @override
  String get analyticsDebts => 'Қарыздар';

  @override
  String get analyticsAllNormal => 'Бәрі қалыпты';

  @override
  String get analyticsCash => 'Қолма-қол';

  @override
  String get analyticsCard => 'Карта';

  @override
  String get analyticsKaspiQR => 'Kaspi QR';

  @override
  String get analyticsOpenDebts => 'Ашық';

  @override
  String get analyticsToPayDebts => 'Төлеуге';

  @override
  String get analyticsPaidDebts => 'Өтелді';

  @override
  String get deliveryTitle => 'Тауар жеткізу';

  @override
  String get deliverySearchHint => 'Тауар іздеу...';

  @override
  String deliveryCostLabel(String amount) {
    return 'Өзіндік құн: $amount';
  }

  @override
  String deliveryLinesLabel(int count) {
    return 'Позициялар ($count)';
  }

  @override
  String get deliveryEmptyHint => 'Жеткізу үшін тауарларды қосыңыз';

  @override
  String get deliveryFieldQty => 'Саны';

  @override
  String get deliveryFieldCost => 'Өзіндік құн (тиын)';

  @override
  String get deliverySubmit => 'Жеткізуді рәсімдеу';

  @override
  String get deliverySuccess => 'Жеткізу рәсімделді';

  @override
  String get approvalTitle => 'Тауарларды мақұлдау';

  @override
  String get approvalSubtitle => 'ҰТК тауарлары тексеруді күтуде';

  @override
  String get approvalEmpty => 'Күтудегі тауарлар жоқ';

  @override
  String get approvalPending => 'КҮТУДЕ';

  @override
  String approvalFrom(String name) {
    return 'кімнен: $name';
  }

  @override
  String get approvalBarcode => 'Штрих-код';

  @override
  String get approvalNtin => 'ҰТИН';

  @override
  String get approvalSalePrice => 'Сату бағасы';

  @override
  String get approvalReject => 'Қабылдамау';

  @override
  String get approvalApprove => 'Мақұлдау';

  @override
  String get approvalApproveTitle => 'Тауарды мақұлдау';

  @override
  String get approvalFieldName => 'Атауы';

  @override
  String get approvalFieldPrice => 'Сату бағасы (тиын)';

  @override
  String get approvalRejectTitle => 'Тауарды қабылдамау';

  @override
  String get approvalRejectReason => 'Себебі (міндетті емес)';

  @override
  String get approvalApproved => 'Тауар мақұлданды';

  @override
  String get approvalRejected => 'Тауар қабылданбады';

  @override
  String get auditTitle => 'Аудит журналы';

  @override
  String auditTotalLabel(int count) {
    return 'Барлық жазбалар: $count';
  }

  @override
  String get auditEmpty => 'Жазбалар жоқ';

  @override
  String get auditActionReceiptCreated => 'Чек жасалды';

  @override
  String get auditActionShiftOpened => 'Ауысым ашылды';

  @override
  String get auditActionShiftClosed => 'Ауысым жабылды';

  @override
  String get auditActionNktApproved => 'ҰТК тауар мақұлданды';

  @override
  String get auditActionNktRejected => 'ҰТК тауар қабылданбады';

  @override
  String get auditActionProductCreated => 'Тауар жасалды';

  @override
  String get auditActionProductEdited => 'Тауар өзгертілді';

  @override
  String get auditActionProductDeleted => 'Тауар жойылды';

  @override
  String get auditActionDebtCreated => 'Қарыз жасалды';

  @override
  String get auditActionDebtPaid => 'Қарыз өтелді';

  @override
  String get auditActionCashierCreated => 'Кассир қосылды';

  @override
  String get auditActionDeliveryReceived => 'Жеткізу рәсімделді';

  @override
  String get settingsTitle => 'Баптаулар';

  @override
  String get settingsSubtitle => 'Жүйе конфигурациясы';

  @override
  String get settingsActions => 'Әрекеттер';

  @override
  String get settingsSeedDemo => 'Демо-деректерді жүктеу';

  @override
  String get settingsSeedDemoSub => '17 тауар, 6 санат, 3 клиент';

  @override
  String get settingsCheckNkt => 'ҰТК тексеру';

  @override
  String get settingsCheckNktSub => 'Штрих-код немесе атау бойынша тауар іздеу';

  @override
  String get settingsSystem => 'Жүйе';

  @override
  String get settingsAbout => 'Жүйе туралы';

  @override
  String get settingsAboutSub => 'KeregePOS v0.2.0';

  @override
  String get settingsServer => 'Сервер';

  @override
  String get settingsServerStatus => 'Сервер күйі';

  @override
  String get settingsServerConnected => 'Қосылған';

  @override
  String get settingsServerUnavailable => 'Қол жетімсіз';

  @override
  String get settingsIntegrations => 'Интеграциялар';

  @override
  String get settingsLanguage => 'Тіл / Язык';

  @override
  String get settingsLanguageSub => 'Қазақша';

  @override
  String get settingsLanguageKk => 'Қазақша';

  @override
  String get settingsFiscal => 'Фискализация';

  @override
  String get settingsNotConnected => 'Қосылмаған';

  @override
  String get settingsNktTitle => 'ҰТК (Ұлттық тауар каталогы)';

  @override
  String get settingsNktConnected => 'Қосылған';

  @override
  String get settingsNktNotConfigured => 'Баптау қажет';

  @override
  String get settingsNktSearch => 'ҰТК-дан іздеу';

  @override
  String get settingsNktBarcode => 'Штрих-код';

  @override
  String get settingsNktName => 'Атауы';

  @override
  String get settingsNktGtinHint => 'GTIN (штрих-код)';

  @override
  String get settingsNktNameHint => 'Тауар атауы';

  @override
  String get settingsNktNotFound => 'Ештеңе табылмады';

  @override
  String get settingsNktSocial => 'ӘМТ';

  @override
  String get posTabProducts => 'Тауарлар';

  @override
  String get posTabReceipt => 'Чек';

  @override
  String get posSearchHint => 'Іздеу / штрих-код / SKU';

  @override
  String get posCatAll => 'Барлығы';

  @override
  String get posCatFood => 'Тағам';

  @override
  String get posCatDrinks => 'Сусындар';

  @override
  String get posCatGrocery => 'Бакалея';

  @override
  String get posCatDairy => 'Сүт өнімдері';

  @override
  String get posCatOther => 'Басқа';

  @override
  String get posOnline => 'Онлайн';

  @override
  String get posEnterNameOr => 'Атауды енгізіңіз немесе';

  @override
  String get posScanBarcode => 'штрих-кодты сканерлеңіз';

  @override
  String get posNotFoundLocally => 'Жергілікті табылмады';

  @override
  String get posEnterFullBarcode => 'Толық штрих-кодты енгізіңіз (8–14 сан)';

  @override
  String get posForAutoNkt => 'ҰТК-да автоматты іздеу үшін';

  @override
  String posBarcodeProgress(int current) {
    return '$current сан енгізілді, 8–14 қажет';
  }

  @override
  String posNotFoundQuery(String query) {
    return '«$query» сұрауы бойынша ештеңе табылмады';
  }

  @override
  String get posSearchingNkt => 'ҰТК-да іздеу...';

  @override
  String get posNotFoundLocallyHeader => 'Тауар жергілікті табылмады';

  @override
  String posNktFoundCount(int count, String barcode) {
    return '$barcode штрих-коды бойынша ҰТК-да $count табылды';
  }

  @override
  String get posNktSelectInstruction => 'Каталогқа қосу үшін тауарды таңдаңыз:';

  @override
  String get posNktAddTitle => 'ҰТК-дан тауар қосу';

  @override
  String get posNktPriceKg => 'Кг бағасы (₸)';

  @override
  String get posNktPricePcs => 'Бағасы (₸)';

  @override
  String get posNktAddAndSell => 'Қосып сату';

  @override
  String get posNktSentForApproval => 'Тауар иесінің мақұлдауына жіберілді';

  @override
  String posNktCreateError(String error) {
    return 'Тауар жасау қатесі: $error';
  }

  @override
  String get posCartTitle => 'Ағымдағы чек';

  @override
  String get posCartItems => 'поз.';

  @override
  String get posCartEmpty => 'Себет бос';

  @override
  String get posCartEmptyHint => 'Алғашқы тауарды сканерлеңіз';

  @override
  String get posQuantity => 'Саны';

  @override
  String get posVat12 => 'ҚҚС 12%';

  @override
  String get posTotal => 'Жиыны';

  @override
  String get posPayment => 'ТӨЛЕМ';

  @override
  String posPaymentWithAmount(String amount) {
    return 'ТӨЛЕМ  $amount';
  }

  @override
  String get posTakeaway => 'Өзіммен';

  @override
  String get posCancelSale => 'Болдырмау';

  @override
  String get posCancelSaleTitle => 'Сатылымды болдырмау керек пе?';

  @override
  String posCancelSaleBody(int count) {
    return 'Себетте $count позиция бар. Оларды қайтару мүмкін болмайды.';
  }

  @override
  String get posCancelSaleConfirm => 'Болдырмау';

  @override
  String get posCancelSaleKeep => 'Қалдыру';

  @override
  String get posOpenShiftFirst => 'Алдымен ауысымды ашыңыз';

  @override
  String get analyticsAllTime => 'Барлық уақыт';

  @override
  String get analyticsAutoRefresh => 'Авто жаңарту';

  @override
  String get analyticsAvgReceipt => 'Орташа чек';

  @override
  String get analyticsClearFilter => 'Сүзгіні тазалау';

  @override
  String get analyticsDateRange => 'Кезең';

  @override
  String get analyticsExport => 'Экспорт';

  @override
  String get analyticsExportSuccess => 'Экспорт орындалды';

  @override
  String get analyticsProductName => 'Тауар';

  @override
  String get analyticsQty => 'Саны';

  @override
  String get analyticsRevenue => 'Кіріс';

  @override
  String get analyticsRevenueByProduct => 'Тауар бойынша кіріс';

  @override
  String get approvalBatchApprove => 'Таңдалғандарды бекіту';

  @override
  String approvalBatchCount(int count) {
    return '$count тауар';
  }

  @override
  String get approvalDefaultMarkup => 'Әдепкі үстеме';

  @override
  String get cashiersDeactivate => 'Өшіру';

  @override
  String get cashiersDeactivateConfirm => 'Кассирді өшіресіз бе?';

  @override
  String get cashiersDeactivateHint =>
      'Кассир кіре алмайды. Кейін қайта белсендіруге болады.';

  @override
  String get cashiersDeactivated => 'Кассир өшірілді';

  @override
  String get cashiersEdit => 'Өзгерту';

  @override
  String get cashiersNewPin => 'Жаңа PIN';

  @override
  String get cashiersPinConfirm => 'PIN-ды растаңыз';

  @override
  String get cashiersResetPin => 'PIN-ды қалпына келтіру';

  @override
  String get cashiersResetPinSuccess => 'PIN қалпына келтірілді';

  @override
  String get cashiersRoleAdminDesc =>
      'Иесінің құқықтарынан басқасының бәрі: тауарлар, қызметкерлер, есептер';

  @override
  String get cashiersRoleCashierDesc =>
      'Сатылым және ауысым. Қайтару мен жеңілдік — аға қызметкердің PIN-імен';

  @override
  String get cashiersRoleSeniorDesc =>
      'Кассир + қайтару мен жеңілдікті өзі жасайды, кассирлерге растайды';

  @override
  String get debtsOverdue => 'Мерзімі өткен';

  @override
  String get debtsRemainingAmount => 'Өтеу қалдығы';

  @override
  String debtsDaysSuffix(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days күн',
    );
    return '$_temp0';
  }

  @override
  String get debtsSearch => 'Клиент немесе телефон бойынша іздеу';

  @override
  String get deliveryActualQty => 'Нақты';

  @override
  String get deliveryAddSupplier => 'Жеткізушіні қосу';

  @override
  String get deliveryCreateProduct => 'Тауар құру';

  @override
  String get deliveryDiscrepancy => 'Айырмашылық';

  @override
  String get deliveryDocNumber => 'Құжат нөмірі';

  @override
  String get deliveryExpectedQty => 'Күтілді';

  @override
  String get deliveryHistory => 'Жеткізілім тарихы';

  @override
  String get deliveryNoHistory => 'Жеткізілім тарихы жоқ';

  @override
  String get deliverySupplier => 'Жеткізуші';

  @override
  String get done => 'Дайын';

  @override
  String get importConfirm => 'Импортты растау';

  @override
  String get importCreate => 'Құрылды';

  @override
  String get importDone => 'Импорт аяқталды';

  @override
  String get importDownloadTemplate => 'Үлгіні жүктеу';

  @override
  String get importErrors => 'Қателер';

  @override
  String get importSelectFile => 'Файлды таңдау';

  @override
  String get importSkipped => 'Өткізілді';

  @override
  String get importTemplateSaved => 'Үлгі сақталды';

  @override
  String get importTitle => 'Тауар импорты';

  @override
  String get importUpdate => 'Жаңартылды';

  @override
  String get importUploadHint => 'CSV немесе Excel қолдалынады';

  @override
  String get paymentCancelTimeout => 'Күтуді тоқтату';

  @override
  String get paymentDebt => 'Қарызға';

  @override
  String get paymentDebtHint => 'Клиент қарызы ретінде жазылады';

  @override
  String get paymentNewReceipt => 'Жаңа чек';

  @override
  String get paymentNoShift => 'Ауысым ашыңыз';

  @override
  String get paymentPrintCopy => 'Чек көшірмесі';

  @override
  String get paymentProcessing => 'Төлемді өңдеу';

  @override
  String paymentReceiptNumber(String number) {
    return 'Чек № $number';
  }

  @override
  String get paymentSelectClient => 'Клиентті таңдау';

  @override
  String get paymentSuccess => 'Төленді';

  @override
  String get paymentTimeout => 'Күту уақыты өтті';

  @override
  String get posDelete => 'Жою';

  @override
  String get posEnterDiscount => 'Жеңілдік';

  @override
  String get posItemDiscount => 'Позицияға жеңілдік';

  @override
  String get posMultiAdd => 'Бірнеше қосу';

  @override
  String get posParkCart => 'Кейінге қалдыру';

  @override
  String get posParkedCarts => 'Кейінге қалдырылған чектер';

  @override
  String get posResume => 'Жалғастыру';

  @override
  String get posUndoRemove => 'Жоюды кері қайтару';

  @override
  String get productsEdit => 'Өзгерту';

  @override
  String get productsMargin => 'Үстеме';

  @override
  String get productsPurchasePrice => 'Сатып алу бағасы';

  @override
  String get productsSalePrice => 'Сату бағасы';

  @override
  String get productsStock => 'Қалдық';

  @override
  String get settingsBackup => 'Сақтық көшірме';

  @override
  String get settingsBackupExport => 'Экспорт';

  @override
  String get settingsBackupSub => 'Деректерді сақтау және қалпына келтіру';

  @override
  String get settingsPrinter => 'Чек принтері';

  @override
  String get settingsHardware => 'Құрылғылар';

  @override
  String get settingsServerConfigured => 'Сервер бапталған';

  @override
  String get settingsPrinterSub => 'Қосылу және басып шығаруды тексеру';

  @override
  String get settingsReceiptFormat => 'Чек пішімі';

  @override
  String get settingsReceiptFormatSub => 'Шапка, тұманша, деректемелер';

  @override
  String get settingsScanner => 'Штрих-код сканері';

  @override
  String get settingsScannerSub => 'Камера немесе USB';

  @override
  String get settingsSyncStatus => 'Синхрондау күйі';

  @override
  String get settingsWebkassa => 'Webkassa';

  @override
  String get settingsWebkassaLogin => 'Логин';

  @override
  String get settingsWebkassPwd => 'Құпия сөз';

  @override
  String get settingsWebkassaSub => 'Чектерді фискалдау (онлайн-ККМ)';

  @override
  String get settingsWebkassaTestMode => 'Сынақ режимі';

  @override
  String get shellNoNotifications => 'Хабарландыру жоқ';

  @override
  String get switchCashier => 'Кассирді ауыстыру';

  @override
  String get shiftDeposit => 'Енгізу';

  @override
  String get shiftDepositSuccess => 'Енгізілді';

  @override
  String get shiftDiscrepancyNote => 'Айырмашылық туралы түсініктеме';

  @override
  String get shiftEnterAmount => 'Сома';

  @override
  String get shiftEnterNote => 'Түсініктеме';

  @override
  String get shiftNoReceipts => 'Чектер болған жоқ';

  @override
  String get shiftOverdue24h => 'Ауысым 24 сағаттан астам ашық';

  @override
  String get shiftOverdueWarning => 'Ауысымды уақытында жабыңыз';

  @override
  String get shiftPrintReport => 'Есепті басып шығару';

  @override
  String get shiftReceiptList => 'Ауысым чектері';

  @override
  String get shiftSkipDenomination => 'Номиналдарды өткізу';

  @override
  String get shiftManualTotalTitle => 'Қолмен жиынтық енгізу';

  @override
  String get shiftManualTotalBody =>
      'Кассадағы қолма-қол ақшаның есептелген сомасын көрсетіңіз. Енгізілген мән номиналдар бойынша жиынтықты алмастырады.';

  @override
  String get shiftManualTotalLabel => 'Қолма-қол ақша жиынтығы';

  @override
  String get shiftManualTotalClear => 'Тазарту';

  @override
  String get shiftWithdraw => 'Алу';

  @override
  String get shiftWithdrawSuccess => 'Алынды';

  @override
  String get shiftXReport => 'X-есеп';

  @override
  String posStockExceeded(String qty) {
    return 'Қалдық асқан: қолжетімді $qty';
  }

  @override
  String posParkedCartLabel(int itemCount, String total) {
    return '$itemCount поз. · $total';
  }

  @override
  String get paymentTerminalUnavailable => 'Төлем терминалы қосылмаған';

  @override
  String get pinSelectCashier => 'Кассирді таңдаңыз';

  @override
  String pinCashierCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count профиль',
      one: '$count профиль',
    );
    return '$_temp0';
  }

  @override
  String get pinSelectedPrefix => 'Таңдалды: ';

  @override
  String get pinProceedToPin => 'Әрі қарай → PIN';

  @override
  String get pinLastBadge => 'СОҢҒЫ';

  @override
  String get pinAdminTile => 'Әкімші';

  @override
  String get pinAdminTileSubtitle => 'Email + құпиясөз';

  @override
  String get pinNewCashier => 'Жаңа кассир';

  @override
  String get posActionHistory => 'Тарих';

  @override
  String get posActionPrintReceipt => 'Чек басып шығару';

  @override
  String get posActionReportX => 'X есебі';

  @override
  String get posActionReportZ => 'Z есебі';

  @override
  String get posActionDeposit => 'Енгізу';

  @override
  String get posActionWithdraw => 'Алу';

  @override
  String get posActionOpenDrawer => 'Жәшікті ашу';

  @override
  String get posActionGoodsCodes => 'Тауар кодтары';

  @override
  String get posActionLock => 'Бұғаттау';

  @override
  String get shellSwitchCashierTitle => 'Кассирді ауыстыру?';

  @override
  String get shellSwitchCashierMessage =>
      'Себетте тауарлар бар. Кассирді ауыстыру ағымдағы сатылымды болдырмайды. Жалғастырғыңыз келе ме?';

  @override
  String get shellSwitchCashierConfirm => 'Ауыстыру';

  @override
  String get managerOverrideTitle => 'Менеджердің растауы қажет';

  @override
  String get managerOverrideActionLabel => 'ӘРЕКЕТ';

  @override
  String get managerOverrideLoginLabel => 'Менеджер логині';

  @override
  String get managerOverridePinLabel => 'Менеджер PIN-коды';

  @override
  String get managerOverrideConfirm => 'Растау';

  @override
  String get managerOverrideCancel => 'Бас тарту';

  @override
  String get managerOverrideLocked =>
      '3 қате әрекеттен кейін 30 сек. бұғатталды';

  @override
  String get managerOverrideNotFound => 'Логин табылмады';

  @override
  String get managerOverrideWrongPin => 'PIN дұрыс емес';

  @override
  String get managerOverrideThisUser => 'Бұл пайдаланушы';

  @override
  String managerOverrideInsufficientRole(String name) {
    return '$name бұл операцияны растай алмайды';
  }

  @override
  String get managerOverrideInactive => 'Тіркелгі өшірілген';

  @override
  String get managerOverrideOffline =>
      'Сервермен байланыс жоқ. Менеджер PIN-коды онлайн тексеріледі';

  @override
  String get managerOverrideTooMany => 'Әрекет тым көп. Кейінірек қайталаңыз';

  @override
  String get paymentRemaining => 'Қалды';

  @override
  String get posScanPrompt => 'Тауарды сканерлеңіз';

  @override
  String get posScanPromptHint => 'соңғы қосылған тауар осында пайда болады';

  @override
  String get platformSectionTitle => 'Платформа';

  @override
  String get platformStandaloneTitle => 'Дербес режим';

  @override
  String get platformStandaloneSubtitle =>
      'Барлық деректер — осы құрылғыда. Кассаны платформаға қосу үшін басыңыз (синхрондау, қойма, талдамалық).';

  @override
  String get platformLinkedTitle => 'Платформаға қосылған';

  @override
  String get platformLinkedSyncing => 'Бұлтпен синхрондау белсенді';

  @override
  String get platformStorePrefix => 'Дүкен';

  @override
  String get platformUnlinkAction => 'Ажырату';

  @override
  String get platformUnlinkSubtitle =>
      'Кассаны платформадан ажырату — деректер осында қалады';

  @override
  String get platformUnlinkConfirmTitle =>
      'Кассаны платформадан ажыратасыз ба?';

  @override
  String get platformUnlinkConfirmBody =>
      'Барлық деректер кассада қалады, синхрондау тоқтайды. Тариф слоты босайды — кассаны кез келген уақытта қайта қосуға болады.';

  @override
  String get platformUnlinkedByAdmin =>
      'Кассаны әкімші платформадан ажыратты. Деректер сақталды — касса дербес жұмыс істейді.';

  @override
  String get connectSkip => 'Өткізіп жіберу — дербес жұмыс істеу';

  @override
  String get connectSkipHint =>
      'Касса бұлтсыз жұмыс істейді: барлық деректер — осы құрылғыда. Платформаға кейінірек параметрлерде қосуға болады.';

  @override
  String get standaloneTitle => 'Дербес касса';

  @override
  String get standaloneSubtitle =>
      'Барлық деректер осы құрылғыда сақталады. Иесін жасаңыз — ол касса мен кассирлерді басқарады.';

  @override
  String get standaloneOwnerName => 'Атыңыз';

  @override
  String get standaloneStoreName => 'Дүкен атауы (міндетті емес)';

  @override
  String get standalonePin => 'PIN (4 сан)';

  @override
  String get standalonePinConfirm => 'PIN-ді қайталаңыз';

  @override
  String get standalonePinMismatch => 'PIN-кодтар сәйкес келмейді';

  @override
  String get standaloneSaveError =>
      'Деректерді сақтау мүмкін болмады — қайта көріңіз';

  @override
  String get standaloneDbError =>
      'Жергілікті дерекқор қолжетімсіз — кассаны қайта қосыңыз';

  @override
  String get standaloneStart => 'Жұмысты бастау';

  @override
  String get standaloneBackToConnect => 'Артқа — платформаға қосу';

  @override
  String get syncStandalone => 'Дербес';

  @override
  String get standaloneStoreDefault => 'Менің дүкенім';

  @override
  String get returnsTitle => 'Қайтару';

  @override
  String get returnsSearchHint => 'Чек нөмірі немесе QR сканері';

  @override
  String get returnsEmptyTitle => 'Қайтару үшін чекті табыңыз';

  @override
  String get returnsEmptyHint => 'Чек нөмірін енгізіңіз немесе QR сканерлеңіз';

  @override
  String get returnsNotFound => 'Соңғы 30 күнде мұндай чек жоқ';

  @override
  String get returnsCreditSale =>
      'Бұл қарызға сатылған — «Қарыздар» арқылы өтеңіз';

  @override
  String get returnsNothingLeft => 'Бұл чек бойынша бәрі қайтарылған';

  @override
  String get returnsNothingPicked => 'Не қайтарылатынын белгілеңіз';

  @override
  String get returnsTooMuch =>
      'Мұнша қайтару мүмкін емес — чекті қайта іздеңіз';

  @override
  String get returnsNotEnoughCash =>
      'Кассадағы қолма-қол ақша қайтару сомасынан аз';

  @override
  String get returnsFailed =>
      'Қайтаруды рәсімдеу мүмкін болмады. Қайталап көріңіз.';

  @override
  String returnsReceiptHeader(int number, String time) {
    return '№$number чек · $time';
  }

  @override
  String get returnsPieces => 'дана';

  @override
  String returnsBought(String qty) {
    return 'сатып алынды: $qty';
  }

  @override
  String returnsBoughtAndReturned(String qty, String returned) {
    return 'сатып алынды: $qty · қайтарылды: $returned';
  }

  @override
  String get returnsColName => 'Атауы';

  @override
  String get returnsColQty => 'Қайтару';

  @override
  String get returnsColSum => 'Сома';

  @override
  String returnsPositions(int count) {
    return 'Қайтаруға: $count тауар';
  }

  @override
  String get returnsTotal => 'Барлық қайтару';

  @override
  String get returnsSelectAll => 'Барлығын таңдау';

  @override
  String get returnsClearAll => 'Барлығын алып тастау';

  @override
  String get returnsNewSearch => 'Чекті іздеу';

  @override
  String get returnsAction => 'Қайтару';

  @override
  String get returnsConfirmTitle => 'Қайтаруды растау';

  @override
  String returnsConfirmBody(String amount) {
    return 'Сатып алушыға $amount қолма-қол беріңіз. Тауар қалдыққа қайтады.';
  }

  @override
  String returnsApprovalReason(String amount) {
    return '$amount сомасына қайтару';
  }

  @override
  String returnsDone(String amount) {
    return 'Қайтару рәсімделді: $amount';
  }

  @override
  String get cartColName => 'Атауы';

  @override
  String get cartColQty => 'Саны';

  @override
  String get cartColPrice => 'Бағасы';

  @override
  String get cartColTotal => 'Сома';

  @override
  String get cartQtyTitle => 'Саны';

  @override
  String get cartTotal => 'БАРЛЫҒЫ';

  @override
  String get posPay => 'ТӨЛЕМ';

  @override
  String get posDiscount => 'Жеңілдік';

  @override
  String get posNew => '＋ Жаңа';

  @override
  String get posPark => 'Кейінге қалдыру';

  @override
  String get posParked => 'Ашық чектер';

  @override
  String get posSearch => 'Іздеу';

  @override
  String get posReturn => 'Қайтару';

  @override
  String get posDebts => 'Қарыздар';

  @override
  String posShortageLine(String name, String requested, String onHand) {
    return '$name — $requested, қалдық $onHand';
  }

  @override
  String posShortageReason(String parts) {
    return 'Қалдықтан көп сату: $parts';
  }

  @override
  String get posDiscountApprovalReason => 'Чекке жеңілдік';

  @override
  String get posDiscountTitle => 'Чекке жеңілдік';

  @override
  String get posApply => 'Қолдану';

  @override
  String get posParkedTitle => 'Кейінге қалдырылған чектер';

  @override
  String posParkedLine(int count, String amount) {
    return '$count тауар — $amount';
  }

  @override
  String get posSearchTitle => 'Тауарды іздеу';

  @override
  String posDeposited(String amount) {
    return 'Салынды: $amount';
  }

  @override
  String posWithdrawn(String amount) {
    return 'Алынды: $amount';
  }

  @override
  String get posCashMoveTooMuch => 'Сома кассадағы қолма-қол ақшадан көп';

  @override
  String get posCashMoveFailed =>
      'Операцияны жүргізу мүмкін болмады. Қайталап көріңіз.';

  @override
  String get debtsSearchHint => 'Аты / телефоны';

  @override
  String get debtsNone => 'Борышкерлер жоқ';

  @override
  String get debtsPickClient => 'Клиентті таңдаңыз';

  @override
  String debtsLastOp(String phone, String date) {
    return '$phone · соңғы операция $date';
  }

  @override
  String get debtsBalance => 'ҚАРЫЗ';

  @override
  String get debtsNoHistory => 'Операциялар жоқ';

  @override
  String get debtsColDate => 'КҮНІ';

  @override
  String get debtsColOp => 'ОПЕРАЦИЯ';

  @override
  String get debtsColSum => 'СОМА';

  @override
  String get debtsEntrySale => 'Қарызға сату';

  @override
  String get debtsEntryPayment => 'Өтеу';

  @override
  String get debtsToday => 'бүгін';

  @override
  String debtsDaysAgo(int days) {
    return '$days күн';
  }

  @override
  String debtsPayFor(String name, String amount) {
    return '$name өтеу · $amount';
  }

  @override
  String get debtsPayAccept => 'Қабылдау';

  @override
  String debtsPayTooMuch(String amount) {
    return 'Бұл қарыздан көп ($amount)';
  }

  @override
  String get debtsPayFailed =>
      'Өтеуді жүргізу мүмкін болмады. Сервермен байланысты тексеріңіз.';

  @override
  String debtsPayPartial(String amount) {
    return 'Тек $amount қабылданды — қалғаны өтпеді, қайталап көріңіз';
  }

  @override
  String debtsDrawerFailed(String amount) {
    return 'Өтеу жазылды, бірақ сома кассаға түспеді. $amount қолмен салыңыз.';
  }

  @override
  String get debtsLoadFailed =>
      'Қарыздарды жүктеу мүмкін болмады. Сервермен байланысты тексеріңіз.';

  @override
  String get debtsRetry => 'Қайталау';

  @override
  String get debtsClose => 'Жабу';

  @override
  String get debtsRefresh => 'Жаңарту';

  @override
  String get debtsOverdueOnly => '14 күннен ескі';

  @override
  String get debtsShowAll => 'Барлық борышкерлер';

  @override
  String get debtsPayButton => 'Қарызды өтеу';

  @override
  String debtsPaidFrom(String amount, String name) {
    return '$name: $amount қабылданды';
  }

  @override
  String get auditOpInsert => 'Құру';

  @override
  String get auditOpUpdate => 'Өзгерту';

  @override
  String get auditOpDelete => 'Жою';

  @override
  String get auditEntityProduct => 'Тауар';

  @override
  String get auditEntityReceipt => 'Чек';

  @override
  String get auditEntityShift => 'Ауысым';

  @override
  String get auditEntityDebt => 'Қарыз';

  @override
  String get auditEntityDebtPayment => 'Қарыз төлемі';

  @override
  String get auditEntityClient => 'Клиент';

  @override
  String get auditEntityUser => 'Қызметкер';

  @override
  String get auditEntityCategory => 'Санат';

  @override
  String get auditEntityGoodsReceipt => 'Тауар қабылдау';

  @override
  String get auditEntitySupplier => 'Жеткізуші';

  @override
  String get auditEntityStockMovement => 'Тауар қозғалысы';

  @override
  String get auditWhen => 'Уақыт';

  @override
  String get auditWho => 'Кім';

  @override
  String get auditObject => 'Нысан';

  @override
  String get auditSystem => 'жүйе';

  @override
  String get auditBefore => 'Бұрын';

  @override
  String get auditAfter => 'Кейін';

  @override
  String get auditLoadFailed =>
      'Журналды жүктеу мүмкін болмады. Сервермен байланысты тексеріңіз.';

  @override
  String get deliveryFailed =>
      'Қабылдауды жүргізу мүмкін болмады. Сервермен байланысты тексеріңіз.';

  @override
  String get deliveryCreateProductFailed =>
      'Тауарды құру мүмкін болмады. Өрістерді және байланысты тексеріңіз.';

  @override
  String get deliveryCreateSupplierFailed => 'Жеткізушіні қосу мүмкін болмады.';

  @override
  String deliveryReceiptLines(int count) {
    return 'Қабылдау · $count тауар';
  }

  @override
  String get errNoConnection =>
      'Сервермен байланыс жоқ. Интернетті тексеріңіз.';

  @override
  String get errForbidden => 'Бұл әрекетке құқық жеткіліксіз.';

  @override
  String get errNotFound => 'Табылмады — мүмкін, жойылған.';

  @override
  String get errConflict => 'Деректер өзгерген. Жаңартып, қайталаңыз.';

  @override
  String get errInvalid => 'Енгізілген деректерді тексеріңіз.';

  @override
  String get errServer => 'Сервер қатесі. Кейінірек көріңіз.';

  @override
  String get errUnknown => 'Бірдеңе дұрыс болмады. Қайталап көріңіз.';

  @override
  String get cashiersRoleManagerDesc =>
      'Аға кассир сияқты; әкімші панелінде — тауарлар мен қабылдау';

  @override
  String get syncOnline => 'ЖЕЛІДЕ';

  @override
  String get syncOffline => 'ЖЕЛІ ЖОҚ';

  @override
  String syncOfflineQueued(int count) {
    return 'ЖЕЛІ ЖОҚ · $count';
  }

  @override
  String syncQueued(int count) {
    return 'КЕЗЕК · $count';
  }

  @override
  String get syncStale => 'ЕСКІ ДЕРЕКТЕР';

  @override
  String syncStuck(int count) {
    return 'ТҰРЫП ҚАЛДЫ · $count';
  }

  @override
  String get syncNever => 'СИНХР. ЖОҚ';
}
