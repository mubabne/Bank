import '../bank_account.dart';
import 'app_strings.dart';

class AppStringsMn extends AppStrings {
  const AppStringsMn();

  @override
  String categoryName(String key) => switch (key) {
    'Income' => 'Орлого',
    'Other' => 'Бусад',
    'Bank activity' => 'Банкны гүйлгээ',
    'Dining' => 'Хоол, ундаа',
    'Groceries' => 'Хүнс',
    'Transport' => 'Тээвэр',
    'Bills' => 'Тогтмол төлбөр',
    'Phone & internet' => 'Утас, интернэт',
    'Shopping' => 'Худалдан авалт',
    'Health' => 'Эрүүл мэнд',
    'Education' => 'Боловсрол',
    'Entertainment' => 'Зугаа цэнгэл',
    'Subscriptions' => 'Үйлчилгээний захиалга',
    'Loans' => 'Зээл',
    'Fees' => 'Шимтгэл',
    'Cash' => 'Бэлэн мөнгө',
    'Transfers' => 'Шилжүүлэг',
    'Savings' => 'Хадгаламж',
    'Own transfers' => 'Өөрийн данс хоорондын шилжүүлэг',
    'Invoices' => 'Нэхэмжлэл',
    'QPay payments' => 'QPay төлбөр',
    'SocialPay' => 'SocialPay',
    _ => key,
  };

  @override
  String get switchLanguageMenu => 'English';
  @override
  String get languageTitle => 'Хэл';
  @override
  String get languageSubtitle => 'Аппын хэлийг сонгоно уу.';
  @override
  String get tryAgain => 'Дахин оролдох';
  @override
  String get cancel => 'Болих';
  @override
  String get save => 'Хадгалах';
  @override
  String get delete => 'Устгах';
  @override
  String get notAvailable => 'Мэдээлэл алга';
  @override
  String get notAvailableYet => 'Одоогоор мэдээлэл алга';
  @override
  String get welcomeBack => 'Тавтай морил';
  @override
  String get createYourAccount => 'Бүртгэл үүсгэх';
  @override
  String get signInSubtitle =>
      'Орлого, зарлага, үлдэгдлээ хянахын тулд нэвтэрнэ үү.';
  @override
  String get signUpSubtitle =>
      'Банкны гүйлгээгээ нэг дороос хянахын тулд бүртгүүлнэ үү.';
  @override
  String get fullName => 'Овог, нэр';
  @override
  String get emailAddress => 'Имэйл хаяг';
  @override
  String get password => 'Нууц үг';
  @override
  String get showPassword => 'Нууц үг харуулах';
  @override
  String get hidePassword => 'Нууц үг нуух';
  @override
  String get forgotPassword => 'Нууц үгээ мартсан уу?';
  @override
  String get createAccount => 'Бүртгүүлэх';
  @override
  String get signIn => 'Нэвтрэх';
  @override
  String get alreadyHaveAccount => 'Бүртгэлтэй юу?';
  @override
  String get newToMailance => 'Бүртгэлгүй юу?';
  @override
  String get isolationNote => 'Таны гүйлгээ зөвхөн таны бүртгэлд хадгалагдана.';
  @override
  String get enterEmail => 'Имэйл хаягаа оруулна уу.';
  @override
  String get passwordTooShort => 'Нууц үг дор хаяж 8 тэмдэгттэй байх ёстой.';
  @override
  String get enterName => 'Нэрээ оруулна уу.';
  @override
  String get signUpFailed => 'Бүртгүүлж чадсангүй.';
  @override
  String get loginFailed => 'Нэвтэрч чадсангүй.';
  @override
  String get accountCreatedConfirm =>
      'Бүртгэл үүслээ. Имэйл хаягаа баталгаажуулаад нэвтэрнэ үү.';
  @override
  String get genericError => 'Алдаа гарлаа. Дахин оролдоно уу.';
  @override
  String get enterEmailFirst => 'Эхлээд имэйл хаягаа оруулна уу.';
  @override
  String get resetEmailSent =>
      'Нууц үг сэргээх холбоосыг таны имэйлд илгээлээ.';
  @override
  String get storyHeadline => 'Санхүүгийн мэдээллээ\nнэг дороос хараарай.';
  @override
  String get storyBody =>
      'Mailance банкны имэйл мэдэгдлээс гүйлгээг тань нэгтгэж, өдөр тутмын санхүүгийн тойм харуулна.';
  @override
  String get availableBalanceCaps => 'АШИГЛАХ БОЛОМЖТОЙ ҮЛДЭГДЭЛ';
  @override
  String savedSync(int transactions, int emails) =>
      'Банкны $emails мэдэгдлээс $transactions гүйлгээ хадгаллаа.';
  @override
  String get gmailRateLimited =>
      'Gmail-д хүсэлт илгээх хязгаарт хүрлээ. Түр хүлээгээд дахин оролдоно уу.';
  @override
  String gmailSyncFailed(String error) =>
      'Имэйлээс мэдээлэл татаж чадсангүй: $error';
  @override
  String get loadFailed =>
      'Гүйлгээний мэдээлэл татаж чадсангүй. Дахин оролдоно уу.';
  @override
  String get navOverview => 'Тойм';
  @override
  String get navTransactions => 'Гүйлгээ';
  @override
  String get navInsights => 'Тайлан';
  @override
  String get navAccounts => 'Данс';
  @override
  String get signOut => 'Гарах';
  @override
  String get profile => 'Миний бүртгэл';
  @override
  String greeting(String? name, int hour) =>
      '${hour < 12
          ? 'Өглөөний мэнд'
          : hour < 18
          ? 'Өдрийн мэнд'
          : 'Оройн мэнд'}${name == null ? '' : ', $name'}';
  @override
  String get headerSubtitle => 'Өнөөдрийн санхүүгийн тойм.';
  @override
  String get transactionsSubtitle =>
      'Татсан гүйлгээгээ хайж, дэлгэрэнгүйг хараарай.';
  @override
  String get insightsSubtitle =>
      'Зарлагын ангилал, мөнгө хүрэлцэх хугацаагаа хараарай.';
  @override
  String get accountsSubtitle =>
      'Холбосон Gmail, үлдэгдэл, хуримтлалаа хараарай.';
  @override
  String get syncInbox => 'Шинэчлэх';
  @override
  String get syncing => 'Шинэчилж байна…';
  @override
  String get connectAndSync => 'Gmail холбож, мэдээлэл татах';
  @override
  String get filterAll => 'Бүгд';
  @override
  String get filterExpenses => 'Зарлага';
  @override
  String get filterIncome => 'Орлого';
  @override
  String get searchHint => 'Гүйлгээ, ангиллаар хайх';
  @override
  String transactionCount(int count) => '$count гүйлгээ';
  @override
  String get noMatchingTransactions => 'Тохирох гүйлгээ олдсонгүй.';
  @override
  String get monthlySpendingCaps => 'САРЫН ЗАРЛАГА';
  @override
  String get monthlyIncomeCaps => 'САРЫН ОРЛОГО';
  @override
  String get netCashFlowCaps => 'ЦЭВЭР МӨНГӨН УРСГАЛ';
  @override
  String get categories => 'Ангилал';
  @override
  String get categoriesEmptyHint =>
      'Гүйлгээний утгаар ангиллыг тогтооно. Ангиллын дүнг харахын тулд мэдээллээ шинэчилнэ үү.';
  @override
  String largestCategory(String name) =>
      'Энэ сарын хамгийн их зарлагатай ангилал: $name. Дарж дэлгэрэнгүйг харна уу.';
  @override
  String get noSpendingData => 'Зарлагын мэдээлэл алга.';
  @override
  String get gmailImports => 'Gmail-ээс татсан гүйлгээ';
  @override
  String get bank => 'Банк';
  @override
  String bankName(BankPreset bank) => switch (bank) {
    BankPreset.golomt => 'Голомт банк',
    BankPreset.khan => 'ХААН Банк',
    BankPreset.tdb => 'Худалдаа хөгжлийн банк',
    BankPreset.xac => 'ХасБанк',
    BankPreset.state => 'Төрийн банк',
    BankPreset.other => 'Бусад банк',
  };
  @override
  String get bankAccount => 'Банкны данс';
  @override
  String get bankAccounts => 'Банкны дансууд';
  @override
  String get addBankAccount => 'Данс нэмэх';
  @override
  String get editBankAccount => 'Данс засах';
  @override
  String get bankAccountsEmpty =>
      'Gmail-ээс гүйлгээний мэдээлэл татах банкны дансуудаа нэмээрэй.';
  @override
  String get bankAccountsSetupNeeded =>
      'Өгөгдлийн сан шинэчлэгдсэний дараа банкны данс нэмэх боломжтой.';
  @override
  String get golomtSetupHelp =>
      'Голомт банкны мэдэгдлийн хаягийг бөглөсөн. Мэдэгдэл өөр хаягаас ирдэг бол Gmail-д харагдах илгээгчийн хаягийг оруулна уу.';
  @override
  String get otherBankSetupHelp =>
      'Gmail-д гүйлгээний мэдэгдлээ нээгээд илгээгчийн имэйл хаягийг хуулна уу. Гүйлгээний дүн болон орлого, зарлагын төрөл нь тодорхой төгрөгийн мэдэгдлийг уншина.';
  @override
  String get bankAccountNickname => 'Дансны нэр';
  @override
  String get bankAccountNicknameHint => 'Өдөр тутмын хэрэглээ';
  @override
  String get alertSender => 'Мэдэгдэл илгээгчийн имэйл';
  @override
  String get enterAlertSender => 'Илгээгчийн имэйл хаягийг оруулна уу.';
  @override
  String get bankAccountSuffix => 'Сүүлийн 4 орон (заавал биш)';
  @override
  String get bankAccountSuffixHelp =>
      'Мэдэгдэлд харагдах дансны дугаарын сүүлийн 4 орныг оруулна уу. Энэ хаягаас зөвхөн нэг дансны мэдэгдэл ирдэг бол хоосон үлдээж болно.';
  @override
  String get enterBankSuffix => 'Яг дөрвөн цифр оруулна уу.';
  @override
  String get sharedBankSenderNeedsSuffix =>
      'Мэдэгдэл ижил хаягаас ирдэг данс бүрийн сүүлийн 4 орон шаардлагатай.';
  @override
  String get updateExistingBankSuffix =>
      'Энэ хаягийг ашигладаг өмнөх дансныхаа сүүлийн 4 орныг эхлээд оруулна уу.';
  @override
  String get duplicateBankAccount =>
      'Дансны нэр эсвэл илгээгчийн хаяг, сүүлийн 4 орны хослол давхцаж байна.';
  @override
  String get bankSyncEnabled => 'Gmail-ээс мэдээлэл татах';
  @override
  String get bankSyncPaused => 'Мэдээлэл татахыг түр зогсоосон';
  @override
  String get noBankBalance => 'Үлдэгдэл хараахан олдоогүй';
  @override
  String get enableBankSyncFirst => 'Эхлээд нэг банкны дансны мэдээлэл татахыг идэвхжүүлнэ үү.';
  @override
  String get savingBankAccount => 'Хадгалж байна…';
  @override
  String get notConnected => 'Холбогдоогүй';
  @override
  String get currentBalance => 'Одоогийн үлдэгдэл';
  @override
  String get transactionsImported => 'Татсан гүйлгээ';
  @override
  String get lastSynced => 'Сүүлд шинэчилсэн';
  @override
  String get never => 'Шинэчлээгүй';
  @override
  String get connectGmail => 'Gmail холбох';
  @override
  String get syncNow => 'Одоо шинэчлэх';
  @override
  String get mailanceProfile => 'Mailance бүртгэл';
  @override
  String get signedIn => 'Нэвтэрсэн';
  @override
  String get connected => 'Холбогдсон';
  @override
  String get offline => 'Холбогдоогүй';
  @override
  String get currentBalanceCaps => 'ОДООГИЙН ҮЛДЭГДЭЛ';
  @override
  String get hideBalance => 'Үлдэгдлээ нуух';
  @override
  String get showBalance => 'Үлдэгдлээ харах';
  @override
  String get storedSecurely => 'Таны бүртгэлд аюулгүй хадгалагдсан';
  @override
  String get todayCaps => 'ӨНӨӨДӨР';
  @override
  String acrossTransactions(int count) => 'Нийт $count гүйлгээ';
  @override
  String get thisMonthCaps => 'ЭНЭ САР';
  @override
  String recordedTransactions(int count) => '$count гүйлгээ бүртгэгдсэн';
  @override
  String get incomeThisMonthCaps => 'ЭНЭ САРЫН ОРЛОГО';
  @override
  String depositsLine(int count, String today) =>
      '$count орлогын гүйлгээ · өнөөдөр $today';
  @override
  String get recentTransactions => 'Сүүлийн гүйлгээ';
  @override
  String loadedCount(int count) => '$count гүйлгээ татсан';
  @override
  String get noSavedTransactions =>
      'Бүртгэсэн гүйлгээ алга. Gmail-ээ холбоод мэдээллээ шинэчилнэ үү.';
  @override
  String get spendingThisMonth => 'Энэ сарын зарлага';
  @override
  String totalAmount(String amount) => 'Нийт $amount';
  @override
  String get categoryTotalsAfterSync =>
      'Мэдээллээ шинэчилсний дараа ангилал бүрийн дүн гарна.';
  @override
  String get categoriesInfo =>
      'Гүйлгээний утгаар ангиллыг тогтооно. Ангилал дээр дарж гүйлгээг нь хараарай.';
  @override
  String get transactionDetails => 'Гүйлгээний дэлгэрэнгүй';
  @override
  String get merchantSubject => 'Гүйлгээний нэр';
  @override
  String get category => 'Ангилал';
  @override
  String get dateAndTime => 'Огноо, цаг';
  @override
  String get currency => 'Валют';
  @override
  String get type => 'Төрөл';
  @override
  String get income => 'Орлого';
  @override
  String get expense => 'Зарлага';
  @override
  String get source => 'Эх сурвалж';
  @override
  String get description => 'Тайлбар';
  @override
  String get emailSubject => 'Имэйлийн гарчиг';
  @override
  String get emailSender => 'Илгээгч';
  @override
  String get emailPreview => 'Имэйлийн товч агуулга';
  @override
  String get importReference => 'Эх имэйлийн дугаар';
  @override
  String categoryRowSubtitle(int count, int percent) =>
      '$count гүйлгээ · сарын зарлагын $percent%';
  @override
  String categoryRowNothing(String average) =>
      'Энэ сард гүйлгээгүй · дундаж $average/сар';
  @override
  String categoryHeaderCount(int count) => 'Энэ сард $count гүйлгээ';
  @override
  String get thisMonth => 'Энэ сар';
  @override
  String get lastMonth => 'Өмнөх сар';
  @override
  String lastMonthCompare(String last, String difference, bool higher) =>
      '$last · энэ сарын зөрүү: ${higher ? '+' : '-'}$difference';
  @override
  String get monthlyAverage => 'Сарын дундаж';
  @override
  String lastDays(int days) => '(сүүлийн $days хоног)';
  @override
  String get shareOfSpending => 'Энэ сарын зарлагад эзлэх хувь';
  @override
  String get whereItGoes => 'Юунд зарцуулсан';
  @override
  String get groupedByDescription => 'Банкны гүйлгээний утгаар бүлэглэв.';
  @override
  String latestOf(int shown, int total) =>
      'Нийт $total гүйлгээний сүүлийн $shown';
  @override
  String inLastFewMonths(int count) => 'Сүүлийн хэдэн сард $count гүйлгээ';
  @override
  String get noTransactionsInCategory => 'Энэ ангилалд гүйлгээ алга.';
  @override
  String get healthDanger => 'Нөөц бага';
  @override
  String get healthCareful => 'Нөөц хязгаартай';
  @override
  String get healthOkay => 'Нөөц хангалттай';
  @override
  String get healthUnknown => 'Мэдээлэл хангалтгүй';
  @override
  String get underADay => 'нэг хоногоос бага';
  @override
  String days(int count) => '$count хоног';
  @override
  String get threePlusYears => '3+ жил';
  @override
  String months(String count) => '$count сар';
  @override
  String healthDangerMessage(String runway) =>
      'Мөнгө хүрэлцэх тооцоолсон хугацаа: $runway. Зарлагаа багасгах эсвэл орлогоо нэмэх хэрэгтэй.';
  @override
  String healthCarefulMessage(String runway) =>
      'Мөнгө хүрэлцэх тооцоолсон хугацаа: $runway. Дор хаяж 3 сарын зарлагыг нөхөх нөөцтэй болохыг зориорой.';
  @override
  String healthOkayMessage(String runway) =>
      'Мөнгө хүрэлцэх тооцоолсон хугацаа: $runway. Таны нөөц 3 ба түүнээс дээш сарын зарлагыг нөхөхөөр байна.';
  @override
  String get healthNoBalanceMessage =>
      'Үлдэгдлээ харахын тулд мэдээллээ шинэчилнэ үү.';
  @override
  String get healthNoHistoryMessage =>
      'Зарлагын түүх хангалтгүй байна. Мөнгө хүрэлцэх хугацааг тооцохын тулд мэдээллээ шинэчилнэ үү.';
  @override
  String get financialHealthCaps => 'САНХҮҮГИЙН БАЙДАЛ';
  @override
  String get ofRunway => 'хүрэлцэх хугацаа';
  @override
  String runwayLine(String runway) => 'Хүрэлцэх хугацаа: $runway';
  @override
  String get avgSpendingShort => 'Сарын дундаж зарлага';
  @override
  String get moneyAvailable => 'Ашиглах боломжтой мөнгө';
  @override
  String get leftAfterThisMonth => 'Сарын эцсийн тооцоолсон үлдэгдэл';
  @override
  String get paceTooEarly =>
      'Харьцуулахад сарын эхний мэдээлэл хангалтгүй байна';
  @override
  String get paceSame => 'Ердийн зарлагатай ойролцоо';
  @override
  String paceFaster(int percent) => 'Ердийнхөөс $percent%-иар их зарцуулсан';
  @override
  String paceSlower(int percent) => 'Ердийнхөөс $percent%-иар бага зарцуулсан';
  @override
  String get financialHealth => 'Санхүүгийн байдал';
  @override
  String get bankBalanceFromEmails => 'Банкны үлдэгдэл (имэйлээс)';
  @override
  String get savingsAccounts => 'Хуримтлал';
  @override
  String avgSpendingPerMonth(int days) =>
      'Сарын дундаж зарлага (сүүлийн $days хоног)';
  @override
  String get avgSpendingPerDay => 'Өдрийн дундаж зарлага';
  @override
  String get spentThisMonthSoFar => 'Энэ сард зарцуулсан дүн';
  @override
  String get spendingPace => 'Ердийн зарлагатай харьцуулбал';
  @override
  String get expectedRestOfMonth => 'Сар дуустал гарах зарлага (тооцоолол)';
  @override
  String get moneyLastsUntil => 'Мөнгө хүрэлцэх тооцоолсон огноо';
  @override
  String get moreThanThreeYears => '3-аас дээш жил';
  @override
  String get avgIncomePerMonth => 'Сарын дундаж орлого';
  @override
  String get howItIsWorkedOut => 'Хэрхэн тооцдог вэ';
  @override
  String get howRunway =>
      'Мөнгө хүрэлцэх хугацаа (сараар) = ашиглах боломжтой мөнгө ÷ сарын дундаж зарлага.';
  @override
  String get howAvailable =>
      'Ашиглах боломжтой мөнгө = банкны мэдэгдлээс авсан сүүлийн үлдэгдэл + бүртгэсэн хуримтлалын нийт үлдэгдэл.';
  @override
  String get howAverage =>
      'Дундаж зарлагыг хамгийн ихдээ сүүлийн 90 хоногийн мэдээллээр тооцно. Хадгаламж руу болон өөрийн данс хооронд шилжүүлсэн дүнг зарлагад оруулахгүй.';
  @override
  String get thresholdDanger => '1 сараас бага · Нөөц бага';
  @override
  String get thresholdCareful => '1 сараас 3 сар хүрэхгүй · Нөөц хязгаартай';
  @override
  String get thresholdOkay => '3 сар ба түүнээс дээш · Нөөц хангалттай';
  @override
  String percentGoalLine(String percent) =>
      'Сарын дундаж орлогын $percent%-ийг хуримтлуулах';
  @override
  String get syncIncomeForTarget =>
      'Сарын зорилтот дүнг тооцохын тулд мэдээллээ шинэчилнэ үү';
  @override
  String monthlyTargetReached(String saved) =>
      'Сарын зорилт биелсэн · энэ сард $saved хуримтлуулсан';
  @override
  String savedOfTarget(String saved, String target) =>
      'Энэ сард $saved / $target';
  @override
  String amountGoalLine(String goal, String? date) =>
      'Зорилтот дүн: $goal${date == null ? '' : ' · $date гэхэд'}';
  @override
  String get goalReached => 'Зорилт биелсэн';
  @override
  String percentReached(int percent) => 'Зорилтын $percent% биелсэн';
  @override
  String get targetDatePassed => 'зорилтот хугацаа өнгөрсөн';
  @override
  String savePerMonth(String amount) => 'сард $amount хуримтлуулах';
  @override
  String get setGoalAndTrack =>
      'Хуримтлалын зорилгоо тодорхойлж, явцыг нь хянаарай.';
  @override
  String savedInAccounts(String total, int count) =>
      '$count хуримтлалд нийт $total';
  @override
  String get newButton => 'Шинэ';
  @override
  String get savingsSetupNeeded =>
      'Хуримтлалын хэсэгт өгөгдлийн санг нэг удаа шинэчлэх шаардлагатай. Supabase-ийн SQL Editor-т supabase/migrations/20261213_savings_accounts.sql файлын кодыг ажиллуулаад «Дахин шалгах» дээр дарна уу.';
  @override
  String get checkAgain => 'Дахин шалгах';
  @override
  String get noSavingsYet =>
      'Хуримтлал үүсгээгүй байна. Зорилтот дүн эсвэл сарын дундаж орлогын хувиар зорилгоо тохируулаарай.';
  @override
  String get enterPercentage => '0-ээс их хувь оруулна уу';
  @override
  String get enterTargetAmount => '0-ээс их зорилтот дүн оруулна уу';
  @override
  String get percentRange => '0-ээс их, 100-аас хэтрэхгүй хувь оруулна уу';
  @override
  String get enterAmountOrEmpty => '0-ээс багагүй дүн оруулна уу';
  @override
  String get reachGoalBy => 'Зорилгодоо хүрэх огноог сонгоно уу';
  @override
  String get runSavingsUpdateFirst =>
      'Эхлээд Supabase дээр хуримтлалын өгөгдлийн сангийн шинэчлэлийг ажиллуулна уу.';
  @override
  String get couldNotCreateSavings =>
      'Хуримтлал үүсгэж чадсангүй. Дахин оролдоно уу.';
  @override
  String percentHelpWithIncome(String income) =>
      'Сонгосон хувийг сарын дундаж орлогоос ($income) тооцно.';
  @override
  String get percentHelpNoIncome =>
      'Орлогын мэдээлэлтэй болсны дараа сарын зорилтот дүнг тооцно.';
  @override
  String get newSavingsAccount => 'Шинэ хуримтлал';
  @override
  String get name => 'Нэр';
  @override
  String get savingsNameHint => 'Нөөц сан, шинэ зөөврийн компьютер…';
  @override
  String get giveItAName => 'Хуримтлалын нэрийг оруулна уу';
  @override
  String get goal => 'Зорилго';
  @override
  String get targetAmount => 'Зорилтот дүн';
  @override
  String get percentOfIncomeShort => 'Орлогын %';
  @override
  String get percentOfMonthlyIncome => 'Сарын дундаж орлогын хувь';
  @override
  String get addTargetDate => 'Зорилтот огноо нэмэх (заавал биш)';
  @override
  String reachItBy(String date) => 'Зорилтот огноо: $date';
  @override
  String get removeDate => 'Огноо хасах';
  @override
  String get alreadySaved => 'Хуримтлуулсан дүн (заавал биш)';
  @override
  String get createSavingsAccount => 'Хуримтлал үүсгэх';
  @override
  String get addMoney => 'Орлого бүртгэх';
  @override
  String get withdraw => 'Зарлага бүртгэх';
  @override
  String get depositNote => 'Хуримтлалд нэмсэн';
  @override
  String get withdrawalNote => 'Хуримтлалаас хассан';
  @override
  String get startingAmountNote => 'Эхний үлдэгдэл';
  @override
  String get couldNotSave => 'Хадгалж чадсангүй. Дахин оролдоно уу.';
  @override
  String get deleteSavingsTitle => 'Хуримтлалыг устгах уу?';
  @override
  String deleteSavingsBody(String name) =>
      '«$name» хуримтлал болон бүх бүртгэл нь устна. Энэ үйлдлийг буцаах боломжгүй.';
  @override
  String get couldNotDelete => 'Устгаж чадсангүй. Дахин оролдоно уу.';
  @override
  String get deleteSavingsTooltip => 'Хуримтлал устгах';
  @override
  String get thisMonthsTarget => 'Энэ сарын зорилт';
  @override
  String get waitingForIncome => 'Орлогын мэдээлэл хүлээж байна';
  @override
  String get savedThisMonth => 'Энэ сард хуримтлуулсан';
  @override
  String get neededPerMonth => 'Сар бүр хуримтлуулах дүн';
  @override
  String get created => 'Үүсгэсэн';
  @override
  String get history => 'Бүртгэлийн түүх';
  @override
  String get nothingAddedYet =>
      'Бүртгэл алга. «Орлого бүртгэх» дээр дарж эхлээрэй.';
  @override
  String get enterAmountAboveZero => '0-ээс их дүн оруулна уу';
  @override
  String onlyHaveInAccount(String maximum) => 'Үлдэгдэл хүрэлцэхгүй ($maximum)';
  @override
  String get amount => 'Дүн';
  @override
  String upTo(String maximum) => 'Дээд тал нь $maximum';
  @override
  String perMonth(String amount) => '$amount/сар';
}
