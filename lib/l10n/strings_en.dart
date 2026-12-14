import '../bank_account.dart';
import 'app_strings.dart';

class AppStringsEn extends AppStrings {
  const AppStringsEn();

  @override
  String get switchLanguageMenu => 'Монгол хэл';
  @override
  String get languageTitle => 'Language';
  @override
  String get languageSubtitle => 'Choose the app language.';
  @override
  String get tryAgain => 'Try again';
  @override
  String get cancel => 'Cancel';
  @override
  String get save => 'Save';
  @override
  String get delete => 'Delete';
  @override
  String get notAvailable => 'Not available';
  @override
  String get notAvailableYet => 'Not available yet';
  @override
  String get welcomeBack => 'Welcome back';
  @override
  String get createYourAccount => 'Create your account';
  @override
  String get signInSubtitle => 'Sign in to see your spending, balance, and recent bank activity in one calm place.';
  @override
  String get signUpSubtitle => 'Start securely organizing your bank activity in Mongolian tugriks.';
  @override
  String get fullName => 'Full name';
  @override
  String get emailAddress => 'Email address';
  @override
  String get password => 'Password';
  @override
  String get showPassword => 'Show password';
  @override
  String get hidePassword => 'Hide password';
  @override
  String get forgotPassword => 'Forgot password?';
  @override
  String get createAccount => 'Create account';
  @override
  String get signIn => 'Sign in';
  @override
  String get alreadyHaveAccount => 'Already have an account?';
  @override
  String get newToMailance => 'New to Mailance?';
  @override
  String get isolationNote => 'Your imported transactions are isolated to your account.';
  @override
  String get enterEmail => 'Please enter your email address.';
  @override
  String get passwordTooShort => 'Use a password with at least 8 characters.';
  @override
  String get enterName => 'Please enter your name.';
  @override
  String get signUpFailed => 'Sign up failed.';
  @override
  String get loginFailed => 'Login failed.';
  @override
  String get accountCreatedConfirm => 'Account created. Check your email to confirm it, then sign in.';
  @override
  String get genericError => 'Something went wrong. Please try again.';
  @override
  String get enterEmailFirst => 'Enter your email address first.';
  @override
  String get resetEmailSent => 'Password reset email sent.';
  @override
  String get storyHeadline => 'Your money story,\nwithout the spreadsheet.';
  @override
  String get storyBody => 'Mailance securely turns bank alerts from your inbox into a clear, useful daily overview.';
  @override
  String get availableBalanceCaps => 'AVAILABLE BALANCE';
  @override
  String savedSync(int transactions, int emails) => 'Saved $transactions transactions from $emails bank emails.';
  @override
  String get gmailRateLimited => 'Gmail is limiting requests right now. Wait a minute, then sync again.';
  @override
  String gmailSyncFailed(String error) => 'Gmail sync failed: $error';
  @override
  String get loadFailed => 'Could not load your transactions. Please try again.';
  @override
  String get navOverview => 'Overview';
  @override
  String get navTransactions => 'Transactions';
  @override
  String get navInsights => 'Insights';
  @override
  String get navAccounts => 'Accounts';
  @override
  String get signOut => 'Sign out';
  @override
  String get profile => 'Profile';
  @override
  String greeting(String? name, int hour) => '${hour < 12 ? 'Good morning' : hour < 18 ? 'Good afternoon' : 'Good evening'}, ${name ?? 'there'}';
  @override
  String get headerSubtitle => 'Here’s what your money is doing today.';
  @override
  String get transactionsSubtitle => 'Search and review every imported bank transaction.';
  @override
  String get insightsSubtitle => 'Your categories, your runway, and where money went.';
  @override
  String get accountsSubtitle => 'Your connected sources and current balances.';
  @override
  String get syncInbox => 'Sync inbox';
  @override
  String get syncing => 'Syncing…';
  @override
  String get connectAndSync => 'Connect Gmail and sync';
  @override
  String get filterAll => 'All';
  @override
  String get filterExpenses => 'Expenses';
  @override
  String get filterIncome => 'Income';
  @override
  String get searchHint => 'Search merchant or category';
  @override
  String transactionCount(int count) => '$count ${count == 1 ? 'transaction' : 'transactions'}';
  @override
  String get noMatchingTransactions => 'No matching transactions.';
  @override
  String get monthlySpendingCaps => 'MONTHLY SPENDING';
  @override
  String get monthlyIncomeCaps => 'MONTHLY INCOME';
  @override
  String get netCashFlowCaps => 'NET CASH FLOW';
  @override
  String get categories => 'Categories';
  @override
  String get categoriesEmptyHint => 'Categories are built from each transaction’s description. Sync your inbox to fill them in.';
  @override
  String largestCategory(String name) => '$name is your largest category this month. Tap a category to open it.';
  @override
  String get noSpendingData => 'No spending data yet.';
  @override
  String get gmailImports => 'Gmail imports';
  @override
  String get bank => 'Bank';
  @override
  String bankName(BankPreset bank) => switch (bank) {
    BankPreset.golomt => 'Golomt Bank',
    BankPreset.khan => 'Khan Bank',
    BankPreset.tdb => 'Trade and Development Bank',
    BankPreset.xac => 'XacBank',
    BankPreset.state => 'State Bank',
    BankPreset.other => 'Other bank',
  };
  @override
  String get bankAccount => 'Bank account';
  @override
  String get bankAccounts => 'Bank accounts';
  @override
  String get addBankAccount => 'Add bank account';
  @override
  String get editBankAccount => 'Edit bank account';
  @override
  String get bankAccountsEmpty =>
      'Add the bank accounts you want Mailance to sync from Gmail.';
  @override
  String get bankAccountsSetupNeeded =>
      'Bank accounts will be available after the database update.';
  @override
  String get golomtSetupHelp =>
      'Golomt’s alert email is filled in. Use the sender shown in Gmail if your alerts come from a different address.';
  @override
  String get otherBankSetupHelp =>
      'Open a transaction alert in Gmail and copy the sender’s full email address. Mailance can read MNT alerts with a labeled transaction amount and a clear income or expense indicator.';
  @override
  String get bankAccountNickname => 'Account nickname';
  @override
  String get bankAccountNicknameHint => 'Everyday spending';
  @override
  String get alertSender => 'Bank alert email address';
  @override
  String get enterAlertSender => 'Enter the sender’s email address.';
  @override
  String get bankAccountSuffix => 'Last 4 digits (optional)';
  @override
  String get bankAccountSuffixHelp =>
      'Use the account digits shown in the alert. Leave blank only if this sender sends alerts for one account.';
  @override
  String get enterBankSuffix => 'Enter exactly four digits.';
  @override
  String get sharedBankSenderNeedsSuffix =>
      'Add the last four digits when accounts share a sender.';
  @override
  String get updateExistingBankSuffix =>
      'Add the last four digits to your existing account with this sender first.';
  @override
  String get duplicateBankAccount =>
      'Choose a different nickname or email and last-four match.';
  @override
  String get bankSyncEnabled => 'Include in Gmail sync';
  @override
  String get bankSyncPaused => 'Sync paused';
  @override
  String get noBankBalance => 'No balance found yet';
  @override
  String get enableBankSyncFirst => 'Enable Gmail sync for a bank account first.';
  @override
  String get savingBankAccount => 'Saving…';
  @override
  String get notConnected => 'Not connected';
  @override
  String get currentBalance => 'Current balance';
  @override
  String get transactionsImported => 'Transactions imported';
  @override
  String get lastSynced => 'Last synced';
  @override
  String get never => 'Never';
  @override
  String get connectGmail => 'Connect Gmail';
  @override
  String get syncNow => 'Sync now';
  @override
  String get mailanceProfile => 'Mailance profile';
  @override
  String get signedIn => 'Signed in';
  @override
  String get connected => 'Connected';
  @override
  String get offline => 'Offline';
  @override
  String get currentBalanceCaps => 'CURRENT BALANCE';
  @override
  String get hideBalance => 'Hide balance';
  @override
  String get showBalance => 'Show balance';
  @override
  String get storedSecurely => 'Stored securely for your account';
  @override
  String get todayCaps => 'TODAY';
  @override
  String acrossTransactions(int count) => 'Across $count transactions';
  @override
  String get thisMonthCaps => 'THIS MONTH';
  @override
  String recordedTransactions(int count) => '$count recorded transactions';
  @override
  String get incomeThisMonthCaps => 'INCOME THIS MONTH';
  @override
  String depositsLine(int count, String today) => '$count ${count == 1 ? 'deposit' : 'deposits'} · today $today';
  @override
  String get recentTransactions => 'Recent transactions';
  @override
  String loadedCount(int count) => '$count loaded';
  @override
  String get noSavedTransactions => 'No saved transactions yet. Connect Gmail and sync your inbox.';
  @override
  String get spendingThisMonth => 'Spending this month';
  @override
  String totalAmount(String amount) => '$amount total';
  @override
  String get categoryTotalsAfterSync => 'Category totals will appear after your first sync.';
  @override
  String get categoriesInfo => 'Categories come from each transaction’s description. Tap one to see what’s inside.';
  @override
  String get transactionDetails => 'Transaction details';
  @override
  String get merchantSubject => 'Merchant / subject';
  @override
  String get category => 'Category';
  @override
  String get dateAndTime => 'Date and time';
  @override
  String get currency => 'Currency';
  @override
  String get type => 'Type';
  @override
  String get income => 'Income';
  @override
  String get expense => 'Expense';
  @override
  String get source => 'Source';
  @override
  String get description => 'Description';
  @override
  String get emailSubject => 'Email subject';
  @override
  String get emailSender => 'Email sender';
  @override
  String get emailPreview => 'Email preview';
  @override
  String get importReference => 'Import reference';
  @override
  String categoryRowSubtitle(int count, int percent) => '$count this month · $percent% of spending';
  @override
  String categoryRowNothing(String average) => 'Nothing this month · avg $average/mo';
  @override
  String categoryHeaderCount(int count) => '$count ${count == 1 ? 'transaction' : 'transactions'} this month';
  @override
  String get thisMonth => 'This month';
  @override
  String get lastMonth => 'Last month';
  @override
  String lastMonthCompare(String last, String difference, bool higher) => '$last · this month is $difference ${higher ? 'higher' : 'lower'}';
  @override
  String get monthlyAverage => 'Monthly average';
  @override
  String lastDays(int days) => '(last $days days)';
  @override
  String get shareOfSpending => 'Share of this month’s spending';
  @override
  String get whereItGoes => 'Where it goes';
  @override
  String get groupedByDescription => 'Grouped by the bank’s transaction description.';
  @override
  String latestOf(int shown, int total) => 'Latest $shown of $total';
  @override
  String inLastFewMonths(int count) => '$count in the last few months';
  @override
  String get noTransactionsInCategory => 'No transactions in this category yet.';
  @override
  String get healthDanger => 'Danger zone';
  @override
  String get healthCareful => 'Be careful';
  @override
  String get healthOkay => 'You’re okay';
  @override
  String get healthUnknown => 'Not enough data';
  @override
  String get underADay => 'under a day';
  @override
  String days(int count) => '$count ${count == 1 ? 'day' : 'days'}';
  @override
  String get threePlusYears => '3+ years';
  @override
  String months(String count) => '$count months';
  @override
  String healthDangerMessage(String runway) => 'Your money covers only about $runway of your usual spending. Cut back or bring in income soon.';
  @override
  String healthCarefulMessage(String runway) => 'Your money covers about $runway of your usual spending. Aim for at least 3 months as a safety cushion.';
  @override
  String healthOkayMessage(String runway) => 'Your money covers about $runway of your usual spending. That’s a healthy cushion.';
  @override
  String get healthNoBalanceMessage => 'Sync your inbox so Mailance can read your balance.';
  @override
  String get healthNoHistoryMessage => 'Not enough spending history yet. Sync your inbox to see how long your money lasts.';
  @override
  String get financialHealthCaps => 'FINANCIAL HEALTH';
  @override
  String get ofRunway => 'of runway';
  @override
  String runwayLine(String runway) => '$runway of runway';
  @override
  String get avgSpendingShort => 'Avg spending / month';
  @override
  String get moneyAvailable => 'Money available';
  @override
  String get leftAfterThisMonth => 'Left after this month';
  @override
  String get paceTooEarly => 'Too early in the month to tell';
  @override
  String get paceSame => 'About the same as usual';
  @override
  String paceFaster(int percent) => '$percent% faster than usual';
  @override
  String paceSlower(int percent) => '$percent% slower than usual';
  @override
  String get financialHealth => 'Financial health';
  @override
  String get bankBalanceFromEmails => 'Bank balance (from bank emails)';
  @override
  String get savingsAccounts => 'Savings accounts';
  @override
  String avgSpendingPerMonth(int days) => 'Average spending per month (last $days days)';
  @override
  String get avgSpendingPerDay => 'Average spending per day';
  @override
  String get spentThisMonthSoFar => 'Spent this month so far';
  @override
  String get spendingPace => 'Spending pace this month';
  @override
  String get expectedRestOfMonth => 'Expected spending for the rest of the month';
  @override
  String get moneyLastsUntil => 'Money lasts until';
  @override
  String get moreThanThreeYears => 'More than 3 years';
  @override
  String get avgIncomePerMonth => 'Average income per month';
  @override
  String get howItIsWorkedOut => 'How this is worked out';
  @override
  String get howRunway => 'Runway = money available ÷ average monthly spending.';
  @override
  String get howAvailable => 'Money available = your latest bank balance from the bank emails + your Mailance savings accounts.';
  @override
  String get howAverage => 'Average spending uses your expenses from up to the last 90 days. Moving money into savings or between your own accounts doesn’t count as spending.';
  @override
  String get thresholdDanger => 'Under 1 month · Danger';
  @override
  String get thresholdCareful => '1–3 months · Careful';
  @override
  String get thresholdOkay => '3+ months · Okay';
  @override
  String percentGoalLine(String percent) => 'Save $percent% of income every month';
  @override
  String get syncIncomeForTarget => 'Sync your income to set this month’s target';
  @override
  String monthlyTargetReached(String saved) => 'Monthly target reached · $saved this month';
  @override
  String savedOfTarget(String saved, String target) => '$saved of $target this month';
  @override
  String amountGoalLine(String goal, String? date) => 'Goal $goal${date == null ? '' : ' by $date'}';
  @override
  String get goalReached => 'Goal reached';
  @override
  String percentReached(int percent) => '$percent% reached';
  @override
  String get targetDatePassed => 'target date passed';
  @override
  String savePerMonth(String amount) => 'save $amount/month';
  @override
  String get setGoalAndTrack => 'Set a goal and track your progress.';
  @override
  String savedInAccounts(String total, int count) => '$total saved in $count ${count == 1 ? 'account' : 'accounts'}';
  @override
  String get newButton => 'New';
  @override
  String get savingsSetupNeeded => 'Savings needs a one-time database update. In Supabase, open SQL Editor and run supabase/migrations/20261213_savings_accounts.sql, then tap Check again.';
  @override
  String get checkAgain => 'Check again';
  @override
  String get noSavingsYet => 'No savings accounts yet. Create one with a target amount or a percentage of your income.';
  @override
  String get enterPercentage => 'Enter a percentage';
  @override
  String get enterTargetAmount => 'Enter a target amount';
  @override
  String get percentRange => 'Use a number from 1 to 100';
  @override
  String get enterAmountOrEmpty => 'Enter an amount, or leave empty';
  @override
  String get reachGoalBy => 'Reach the goal by';
  @override
  String get runSavingsUpdateFirst => 'Run the savings database update in Supabase first.';
  @override
  String get couldNotCreateSavings => 'Could not create the savings account. Please try again.';
  @override
  String percentHelpWithIncome(String income) => 'Each month Mailance checks what you add against this share of your average income ($income/month).';
  @override
  String get percentHelpNoIncome => 'Each month Mailance checks what you add against this share of your income, once income shows up in your synced emails.';
  @override
  String get newSavingsAccount => 'New savings account';
  @override
  String get name => 'Name';
  @override
  String get savingsNameHint => 'Emergency fund, new laptop…';
  @override
  String get giveItAName => 'Give it a name';
  @override
  String get goal => 'Goal';
  @override
  String get targetAmount => 'Target amount';
  @override
  String get percentOfIncomeShort => '% of income';
  @override
  String get percentOfMonthlyIncome => 'Percent of monthly income';
  @override
  String get addTargetDate => 'Add a target date (optional)';
  @override
  String reachItBy(String date) => 'Reach it by $date';
  @override
  String get removeDate => 'Remove date';
  @override
  String get alreadySaved => 'Already saved (optional)';
  @override
  String get createSavingsAccount => 'Create savings account';
  @override
  String get addMoney => 'Add money';
  @override
  String get withdraw => 'Withdraw';
  @override
  String get depositNote => 'Deposit';
  @override
  String get withdrawalNote => 'Withdrawal';
  @override
  String get startingAmountNote => 'Starting amount';
  @override
  String get couldNotSave => 'Could not save that. Please try again.';
  @override
  String get deleteSavingsTitle => 'Delete savings account?';
  @override
  String deleteSavingsBody(String name) => '“$name” and its history will be deleted. This can’t be undone.';
  @override
  String get couldNotDelete => 'Could not delete. Please try again.';
  @override
  String get deleteSavingsTooltip => 'Delete savings account';
  @override
  String get thisMonthsTarget => 'This month’s target';
  @override
  String get waitingForIncome => 'Waiting for income data';
  @override
  String get savedThisMonth => 'Saved this month';
  @override
  String get neededPerMonth => 'Needed per month to hit the date';
  @override
  String get created => 'Created';
  @override
  String get history => 'History';
  @override
  String get nothingAddedYet => 'Nothing added yet. Tap Add money to start.';
  @override
  String get enterAmountAboveZero => 'Enter an amount above 0';
  @override
  String onlyHaveInAccount(String maximum) => 'You only have $maximum in this account';
  @override
  String get amount => 'Amount';
  @override
  String upTo(String maximum) => 'Up to $maximum';
  @override
  String perMonth(String amount) => '$amount/mo';
}
