import 'app_strings.dart';

class AppStringsMn extends AppStrings {
  const AppStringsMn();

  @override
  String categoryName(String key) => switch (key) {
    'Income' => 'Орлого',
    'Other' => 'Бусад',
    'Bank activity' => 'Банкны гүйлгээ',
    'Dining' => 'Хоол, кофе',
    'Groceries' => 'Хүнс',
    'Transport' => 'Тээвэр',
    'Bills' => 'Төлбөр, ашиглалт',
    'Phone & internet' => 'Утас, интернэт',
    'Shopping' => 'Худалдан авалт',
    'Health' => 'Эрүүл мэнд',
    'Education' => 'Боловсрол',
    'Entertainment' => 'Зугаа цэнгэл',
    'Subscriptions' => 'Захиалгат үйлчилгээ',
    'Loans' => 'Зээл',
    'Fees' => 'Шимтгэл',
    'Cash' => 'Бэлэн мөнгө',
    'Transfers' => 'Шилжүүлэг',
    'Savings' => 'Хадгаламж',
    'Own transfers' => 'Өөрийн данс хооронд',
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
  String get languageSubtitle => 'Аппын хэлээ сонгоно уу.';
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
  String get signInSubtitle => 'Зарлага, үлдэгдэл, сүүлийн гүйлгээгээ нэг дороос тайван харахын тулд нэвтэрнэ үү.';
  @override
  String get signUpSubtitle => 'Банкны гүйлгээгээ төгрөгөөр, аюулгүйгээр цэгцэлж эхлээрэй.';
  @override
  String get fullName => 'Овог нэр';
  @override
  String get emailAddress => 'Имэйл хаяг';
  @override
  String get password => 'Нууц үг';
  @override
  String get showPassword => 'Нууц үг харах';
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
  String get newToMailance => 'Mailance-д шинэ үү?';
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
  String get accountCreatedConfirm => 'Бүртгэл үүслээ. Имэйлээ шалгаж баталгаажуулаад нэвтэрнэ үү.';
  @override
  String get genericError => 'Алдаа гарлаа. Дахин оролдоно уу.';
  @override
  String get enterEmailFirst => 'Эхлээд имэйл хаягаа оруулна уу.';
  @override
  String get resetEmailSent => 'Нууц үг сэргээх имэйл илгээлээ.';
  @override
  String get storyHeadline => 'Таны мөнгөний түүх,\nхүснэгтгүйгээр.';
  @override
  String get storyBody => 'Mailance таны имэйлд ирсэн банкны мэдэгдлийг аюулгүйгээр ойлгомжтой, хэрэгтэй өдөр тутмын тойм болгоно.';
  @override
  String get availableBalanceCaps => 'БОЛОМЖИТ ҮЛДЭГДЭЛ';
  @override
  String savedSync(int transactions, int emails) => '$emails банкны имэйлээс $transactions гүйлгээ хадгаллаа.';
  @override
  String get gmailRateLimited => 'Gmail түр хязгаарлаж байна. Нэг минут хүлээгээд дахин синк хийнэ үү.';
  @override
  String gmailSyncFailed(String error) => 'Gmail синк амжилтгүй: $error';
  @override
  String get loadFailed => 'Гүйлгээг ачаалж чадсангүй. Дахин оролдоно уу.';
  @override
  String get navOverview => 'Тойм';
  @override
  String get navTransactions => 'Гүйлгээ';
  @override
  String get navInsights => 'Шинжилгээ';
  @override
  String get navAccounts => 'Данс';
  @override
  String get signOut => 'Гарах';
  @override
  String get profile => 'Профайл';
  @override
  String greeting(String? name, int hour) => '${hour < 12 ? 'Өглөөний мэнд' : hour < 18 ? 'Өдрийн мэнд' : 'Оройн мэнд'}${name == null ? '' : ', $name'}';
  @override
  String get headerSubtitle => 'Өнөөдрийн санхүүгийн тойм.';
  @override
  String get transactionsSubtitle => 'Импортолсон бүх гүйлгээгээ хайж, шалгаарай.';
  @override
  String get insightsSubtitle => 'Ангилал, мөнгө хүрэлцэх хугацаа, мөнгө хаашаа явсан.';
  @override
  String get accountsSubtitle => 'Холбогдсон эх сурвалж ба одоогийн үлдэгдэл.';
  @override
  String get syncInbox => 'Имэйл синк';
  @override
  String get syncing => 'Синк хийж байна…';
  @override
  String get connectAndSync => 'Gmail холбож синк хийх';
  @override
  String get filterAll => 'Бүгд';
  @override
  String get filterExpenses => 'Зарлага';
  @override
  String get filterIncome => 'Орлого';
  @override
  String get searchHint => 'Худалдаачин эсвэл ангиллаар хайх';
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
  String get categoriesEmptyHint => 'Ангиллыг гүйлгээ бүрийн утгаас үүсгэдэг. Мэдээлэл гаргахын тулд имэйлээ синк хийнэ үү.';
  @override
  String largestCategory(String name) => 'Энэ сарын хамгийн том зарлага: $name. Ангилал дээр дарж дэлгэрэнгүйг харна уу.';
  @override
  String get noSpendingData => 'Зарлагын мэдээлэл алга.';
  @override
  String get gmailImports => 'Gmail импорт';
  @override
  String get notConnected => 'Холбогдоогүй';
  @override
  String get currentBalance => 'Одоогийн үлдэгдэл';
  @override
  String get transactionsImported => 'Импортолсон гүйлгээ';
  @override
  String get lastSynced => 'Сүүлд синк хийсэн';
  @override
  String get never => 'Хийгээгүй';
  @override
  String get connectGmail => 'Gmail холбох';
  @override
  String get syncNow => 'Одоо синк хийх';
  @override
  String get mailanceProfile => 'Mailance профайл';
  @override
  String get signedIn => 'Нэвтэрсэн';
  @override
  String get connected => 'Холбогдсон';
  @override
  String get offline => 'Салсан';
  @override
  String get currentBalanceCaps => 'ОДООГИЙН ҮЛДЭГДЭЛ';
  @override
  String get hideBalance => 'Үлдэгдэл нуух';
  @override
  String get showBalance => 'Үлдэгдэл харах';
  @override
  String get storedSecurely => 'Таны бүртгэлд аюулгүй хадгалагдсан';
  @override
  String get todayCaps => 'ӨНӨӨДӨР';
  @override
  String acrossTransactions(int count) => '$count гүйлгээгээр';
  @override
  String get thisMonthCaps => 'ЭНЭ САР';
  @override
  String recordedTransactions(int count) => '$count гүйлгээ бүртгэгдсэн';
  @override
  String get incomeThisMonthCaps => 'ЭНЭ САРЫН ОРЛОГО';
  @override
  String depositsLine(int count, String today) => '$count орлого · өнөөдөр $today';
  @override
  String get recentTransactions => 'Сүүлийн гүйлгээ';
  @override
  String loadedCount(int count) => '$count ачааллаа';
  @override
  String get noSavedTransactions => 'Хадгалсан гүйлгээ алга. Gmail холбоод имэйлээ синк хийнэ үү.';
  @override
  String get spendingThisMonth => 'Энэ сарын зарлага';
  @override
  String totalAmount(String amount) => 'Нийт $amount';
  @override
  String get categoryTotalsAfterSync => 'Анхны синкийн дараа ангиллын дүн гарна.';
  @override
  String get categoriesInfo => 'Ангиллыг гүйлгээний утгаас үүсгэдэг. Дарж дотор нь юу байгааг хараарай.';
  @override
  String get transactionDetails => 'Гүйлгээний дэлгэрэнгүй';
  @override
  String get merchantSubject => 'Худалдаачин / гарчиг';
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
  String get description => 'Гүйлгээний утга';
  @override
  String get emailSubject => 'Имэйлийн гарчиг';
  @override
  String get emailSender => 'Илгээгч';
  @override
  String get emailPreview => 'Имэйлийн хэсэг';
  @override
  String get importReference => 'Импортын дугаар';
  @override
  String categoryRowSubtitle(int count, int percent) => 'Энэ сард $count · зарлагын $percent%';
  @override
  String categoryRowNothing(String average) => 'Энэ сард алга · дундаж $average/сар';
  @override
  String categoryHeaderCount(int count) => 'Энэ сард $count гүйлгээ';
  @override
  String get thisMonth => 'Энэ сар';
  @override
  String get lastMonth => 'Өмнөх сар';
  @override
  String lastMonthCompare(String last, String difference, bool higher) => '$last · энэ сар $difference ${higher ? 'илүү' : 'бага'}';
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
  String latestOf(int shown, int total) => 'Сүүлийн $shown (нийт $total)';
  @override
  String inLastFewMonths(int count) => 'Сүүлийн хэдэн сард $count';
  @override
  String get noTransactionsInCategory => 'Энэ ангилалд гүйлгээ алга.';
  @override
  String get healthDanger => 'Аюултай';
  @override
  String get healthCareful => 'Болгоомжтой';
  @override
  String get healthOkay => 'Хэвийн';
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
  String healthDangerMessage(String runway) => 'Таны мөнгө ердийн зарлагаар ердөө $runway хүрэлцэнэ. Зарлагаа танах эсвэл орлогоо нэмэх хэрэгтэй.';
  @override
  String healthCarefulMessage(String runway) => 'Таны мөнгө ердийн зарлагаар ойролцоогоор $runway хүрэлцэнэ. Наад зах нь 3 сарын нөөцтэй байхыг зорь.';
  @override
  String healthOkayMessage(String runway) => 'Таны мөнгө ердийн зарлагаар ойролцоогоор $runway хүрэлцэнэ. Энэ бол сайн нөөц.';
  @override
  String get healthNoBalanceMessage => 'Үлдэгдлээ харуулахын тулд имэйлээ синк хийнэ үү.';
  @override
  String get healthNoHistoryMessage => 'Зарлагын түүх хангалтгүй байна. Мөнгө хэр удаан хүрэлцэхийг харахын тулд имэйлээ синк хийнэ үү.';
  @override
  String get financialHealthCaps => 'САНХҮҮГИЙН БАЙДАЛ';
  @override
  String get ofRunway => 'хүрэлцэнэ';
  @override
  String runwayLine(String runway) => '$runway хүрэлцэнэ';
  @override
  String get avgSpendingShort => 'Сарын дундаж зарлага';
  @override
  String get moneyAvailable => 'Боломжит мөнгө';
  @override
  String get leftAfterThisMonth => 'Сарын эцэст үлдэх';
  @override
  String get paceTooEarly => 'Сарын эхэн тул хэлэхэд эрт байна';
  @override
  String get paceSame => 'Ердийнхтэй ойролцоо';
  @override
  String paceFaster(int percent) => 'Ердийнхөөс $percent% хурдан';
  @override
  String paceSlower(int percent) => 'Ердийнхөөс $percent% удаан';
  @override
  String get financialHealth => 'Санхүүгийн байдал';
  @override
  String get bankBalanceFromEmails => 'Банкны үлдэгдэл (имэйлээс)';
  @override
  String get savingsAccounts => 'Хадгаламжийн данс';
  @override
  String avgSpendingPerMonth(int days) => 'Сарын дундаж зарлага (сүүлийн $days хоног)';
  @override
  String get avgSpendingPerDay => 'Өдрийн дундаж зарлага';
  @override
  String get spentThisMonthSoFar => 'Энэ сард одоогоор зарцуулсан';
  @override
  String get spendingPace => 'Энэ сарын зарлагын хурд';
  @override
  String get expectedRestOfMonth => 'Сарын үлдсэн хугацааны хүлээгдэж буй зарлага';
  @override
  String get moneyLastsUntil => 'Мөнгө дуусах өдөр';
  @override
  String get moreThanThreeYears => '3-аас дээш жил';
  @override
  String get avgIncomePerMonth => 'Сарын дундаж орлого';
  @override
  String get howItIsWorkedOut => 'Хэрхэн тооцдог вэ';
  @override
  String get howRunway => 'Хүрэлцэх хугацаа = боломжит мөнгө ÷ сарын дундаж зарлага.';
  @override
  String get howAvailable => 'Боломжит мөнгө = банкны имэйлээс авсан сүүлийн үлдэгдэл + Mailance дахь хадгаламжийн данс.';
  @override
  String get howAverage => 'Дундаж зарлагыг сүүлийн 90 хүртэлх хоногийн зарлагаар тооцно. Хадгаламж руу болон өөрийн данс хооронд шилжүүлсэн мөнгийг зарлагад тооцохгүй.';
  @override
  String get thresholdDanger => '1 сараас бага · Аюултай';
  @override
  String get thresholdCareful => '1–3 сар · Болгоомжтой';
  @override
  String get thresholdOkay => '3+ сар · Хэвийн';
  @override
  String percentGoalLine(String percent) => 'Сар бүр орлогын $percent%-ийг хуримтлуулах';
  @override
  String get syncIncomeForTarget => 'Энэ сарын зорилтыг тооцохын тулд орлогоо синк хийнэ үү';
  @override
  String monthlyTargetReached(String saved) => 'Сарын зорилт биелсэн · энэ сард $saved';
  @override
  String savedOfTarget(String saved, String target) => 'Энэ сард $saved / $target';
  @override
  String amountGoalLine(String goal, String? date) => 'Зорилго $goal${date == null ? '' : ' · $date гэхэд'}';
  @override
  String get goalReached => 'Зорилго биелсэн';
  @override
  String percentReached(int percent) => '$percent% биелсэн';
  @override
  String get targetDatePassed => 'хугацаа өнгөрсөн';
  @override
  String savePerMonth(String amount) => 'сард $amount хадгалах';
  @override
  String get setGoalAndTrack => 'Зорилго тавьж, явцаа хянаарай.';
  @override
  String savedInAccounts(String total, int count) => '$count дансанд нийт $total';
  @override
  String get newButton => 'Шинэ';
  @override
  String get savingsSetupNeeded => 'Хадгаламжийн хэсэгт өгөгдлийн санг нэг удаа шинэчлэх шаардлагатай. Supabase-ийн SQL Editor дээр supabase/migrations/20261213_savings_accounts.sql-г ажиллуулаад «Дахин шалгах» дээр дарна уу.';
  @override
  String get checkAgain => 'Дахин шалгах';
  @override
  String get noSavingsYet => 'Хадгаламжийн данс алга. Зорилтот дүн эсвэл орлогын хувиар нэгийг үүсгээрэй.';
  @override
  String get enterPercentage => 'Хувиа оруулна уу';
  @override
  String get enterTargetAmount => 'Зорилтот дүнгээ оруулна уу';
  @override
  String get percentRange => '1-ээс 100 хүртэлх тоо оруулна уу';
  @override
  String get enterAmountOrEmpty => 'Дүн оруулах эсвэл хоосон орхино уу';
  @override
  String get reachGoalBy => 'Зорилгодоо хүрэх огноо';
  @override
  String get runSavingsUpdateFirst => 'Эхлээд Supabase дээр хадгаламжийн шинэчлэлийг ажиллуулна уу.';
  @override
  String get couldNotCreateSavings => 'Хадгаламжийн данс үүсгэж чадсангүй. Дахин оролдоно уу.';
  @override
  String percentHelpWithIncome(String income) => 'Сар бүр таны хадгалсан дүнг дундаж орлогын ($income/сар) энэ хувьтай харьцуулна.';
  @override
  String get percentHelpNoIncome => 'Сар бүр таны хадгалсан дүнг орлогын энэ хувьтай харьцуулна. Синк хийсэн имэйлд орлого гарсны дараа тооцоолно.';
  @override
  String get newSavingsAccount => 'Шинэ хадгаламжийн данс';
  @override
  String get name => 'Нэр';
  @override
  String get savingsNameHint => 'Нөөц сан, шинэ зөөврийн компьютер…';
  @override
  String get giveItAName => 'Нэр өгнө үү';
  @override
  String get goal => 'Зорилго';
  @override
  String get targetAmount => 'Зорилтот дүн';
  @override
  String get percentOfIncomeShort => 'Орлогын %';
  @override
  String get percentOfMonthlyIncome => 'Сарын орлогын хувь';
  @override
  String get addTargetDate => 'Хугацаа нэмэх (заавал биш)';
  @override
  String reachItBy(String date) => '$date гэхэд хүрэх';
  @override
  String get removeDate => 'Огноо хасах';
  @override
  String get alreadySaved => 'Одоо байгаа хадгаламж (заавал биш)';
  @override
  String get createSavingsAccount => 'Хадгаламжийн данс үүсгэх';
  @override
  String get addMoney => 'Мөнгө нэмэх';
  @override
  String get withdraw => 'Мөнгө авах';
  @override
  String get depositNote => 'Хадгаламжид хийсэн';
  @override
  String get withdrawalNote => 'Хадгаламжаас авсан';
  @override
  String get startingAmountNote => 'Эхний үлдэгдэл';
  @override
  String get couldNotSave => 'Хадгалж чадсангүй. Дахин оролдоно уу.';
  @override
  String get deleteSavingsTitle => 'Хадгаламжийн дансыг устгах уу?';
  @override
  String deleteSavingsBody(String name) => '“$name” болон түүний түүх устна. Буцаах боломжгүй.';
  @override
  String get couldNotDelete => 'Устгаж чадсангүй. Дахин оролдоно уу.';
  @override
  String get deleteSavingsTooltip => 'Хадгаламжийн данс устгах';
  @override
  String get thisMonthsTarget => 'Энэ сарын зорилт';
  @override
  String get waitingForIncome => 'Орлогын мэдээлэл хүлээж байна';
  @override
  String get savedThisMonth => 'Энэ сард хадгалсан';
  @override
  String get neededPerMonth => 'Хугацаандаа хүрэхэд сард шаардлагатай';
  @override
  String get created => 'Үүсгэсэн';
  @override
  String get history => 'Түүх';
  @override
  String get nothingAddedYet => 'Одоогоор юу ч нэмээгүй. «Мөнгө нэмэх» дээр дарж эхлээрэй.';
  @override
  String get enterAmountAboveZero => '0-ээс их дүн оруулна уу';
  @override
  String onlyHaveInAccount(String maximum) => 'Энэ дансанд ердөө $maximum байна';
  @override
  String get amount => 'Дүн';
  @override
  String upTo(String maximum) => 'Дээд тал нь $maximum';
  @override
  String perMonth(String amount) => '$amount/сар';
}
