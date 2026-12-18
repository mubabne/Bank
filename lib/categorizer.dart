import 'bank_transaction.dart';

class CategoryRule {
  const CategoryRule(
    this.category, {
    this.prefixes = const [],
    this.words = const [],
    this.patterns = const [],
    this.descriptionOnly = false,
  });

  final String category;
  final List<String> prefixes;
  final List<String> words;

  final List<String> patterns;

  final bool descriptionOnly;
}

abstract final class TransactionCategorizer {
  static const income = 'Income';
  static const savings = 'Savings';
  static const ownTransfers = 'Own transfers';
  static const other = 'Other';

  static const nonSpending = {savings, ownTransfers};

  static const rules = <CategoryRule>[
    CategoryRule(
      ownTransfers,
      descriptionOnly: true,
      prefixes: ['өөрийн данс', 'ooriin dans', 'own account'],
    ),
    CategoryRule(
      savings,
      descriptionOnly: true,
      prefixes: [
        'хадгаламж',
        'hadgalamj',
        'hadgalamz',
        'хуримтлал',
        'hurimtlal',
        'savings',
        'saving',
      ],
    ),
    CategoryRule(
      'Loans',
      descriptionOnly: true,
      prefixes: [
        'зээл',
        'zeel',
        'loan',
        'storepay',
        'lendmn',
        'lend.mn',
        'pocketzero',
        'pocket zero',
        'лизинг',
        'leasing',
      ],
      words: ['pocket'],
    ),
    CategoryRule(
      'Fees',
      descriptionOnly: true,
      prefixes: ['шимтгэл', 'shimtgel', 'хураамж', 'huraamj', 'commission'],
      words: ['fee', 'fees'],
    ),
    CategoryRule(
      'Cash',
      descriptionOnly: true,
      prefixes: ['бэлэн мөнгө', 'belen mongo', 'belen mungu', 'cash'],
      words: ['atm', 'атм'],
    ),
    CategoryRule(
      'Transport',
      prefixes: [
        'такси',
        'taxi',
        'ubcab',
        'ub cab',
        'автобус',
        'avtobus',
        'u-money',
        'umoney',
        'ухаалаг карт',
        'шатахуун',
        'shatahuun',
        'бензин',
        'benzin',
        'petrovis',
        'петровис',
        'шунхлай',
        'shunkhlai',
        'shunhlai',
        'магнай трейд',
        'magnai',
        'sod mongol',
        'сод монгол',
        'fuel',
        'gas station',
        'зогсоол',
        'zogsool',
        'ubcar',
        'parking',
        'миат',
        'miat',
        'hunnu air',
        'aero mongolia',
        'нислэг',
        'flight',
        'airline',
        'галт тэрэг',
        'railway',
      ],
      words: ['bus'],
    ),
    CategoryRule(
      'Phone & internet',
      prefixes: [
        'unitel',
        'юнител',
        'mobicom',
        'мобиком',
        'skytel',
        'скайтел',
        'g-mobile',
        'gmobile',
        'univision',
        'юнивишн',
        'skymedia',
        'ddish',
        'looktv',
        'look tv',
      ],
      words: ['voo'],
    ),
    CategoryRule(
      'Bills',
      descriptionOnly: true,
      prefixes: [
        'цахилгаан',
        'tsahilgaan',
        'electric',
        'дулаан',
        'dulaan',
        'heating',
        'усны',
        'usnii',
        'ус хангамж',
        'усуг',
        'usug',
        'water',
        'түрээс',
        'turees',
        'tvrees',
        'rent',
        'орон сууц',
        'oron suuts',
        'utilit',
        'хогны',
        'татвар',
        'tatvar',
        'даатгал',
        'daatgal',
        'insurance',
      ],
      words: ['сөх', 'suh', 'tax'],
    ),
    CategoryRule(
      'Health',
      prefixes: [
        'эмийн сан',
        'emiin san',
        'pharmacy',
        'аптек',
        'эмнэлэг',
        'emneleg',
        'hospital',
        'clinic',
        'клиник',
        'шүдний',
        'shudnii',
        'dental',
        'monos',
        'монос',
        'фитнес',
        'fitness',
      ],
      words: ['gym'],
    ),
    CategoryRule(
      'Education',
      prefixes: [
        'сургалт',
        'surgalt',
        'сургууль',
        'surguuli',
        'school',
        'university',
        'их сургууль',
        'шутис',
        'must.edu',
        'tuition',
        'coursera',
        'udemy',
        'номын',
        'nomiin',
      ],
      words: ['ном', 'book', 'books', 'course', 'курс'],
    ),
    CategoryRule(
      'Subscriptions',
      prefixes: [
        'netflix',
        'spotify',
        'youtube',
        'apple.com',
        'itunes',
        'icloud',
        'google',
        'openai',
        'chatgpt',
        'anthropic',
        'claude.ai',
        'microsoft',
        'adobe',
        'canva',
        'github',
        'notion',
        'duolingo',
        'subscription',
      ],
      words: ['apple'],
    ),
    CategoryRule(
      'Entertainment',
      prefixes: [
        'кино',
        'kino',
        'cinema',
        'cineplex',
        'өргөө',
        'urgoo',
        'тэнгис',
        'tengis',
        'steam',
        'playstation',
        'xbox',
        'nintendo',
        'game',
        'тоглоом',
        'togloom',
        'караоке',
        'karaoke',
        'концерт',
        'concert',
        'тасалбар',
        'ticket',
        'billiard',
        'биллиард',
        'bowling',
        'боулинг',
        'pc club',
      ],
    ),
    CategoryRule(
      'Shopping',
      prefixes: [
        'их дэлгүүр',
        'state department',
        'department store',
        'shoppy',
        'шоппи',
        'хувцас',
        'huvtsas',
        'clothing',
        'clothes',
        'гутал',
        'gutal',
        'shoes',
        'amazon',
        'aliexpress',
        'taobao',
        'temu',
        'shein',
        'молл',
        'pc mall',
        'hunnu mall',
        'alipa',
        'shangri',
        'ikea',
        'электрон',
        'electronics',
        'гоо сайхан',
        'cosmetic',
        'beauty',
        'үсчин',
        'uschin',
        'salon',
      ],
      words: ['mall'],
    ),
    CategoryRule(
      'Dining',
      prefixes: [
        'хоол',
        'hool',
        'кофе',
        'kofe',
        'coffee',
        'cafe',
        'caffe',
        'кафе',
        'ресторан',
        'restoran',
        'restaurant',
        'pizza',
        'пицца',
        'burger',
        'бургер',
        'tom n toms',
        'caffe bene',
        'paris baguette',
        'бууз',
        'buuz',
        'хуушуур',
        'khuushuur',
        'суши',
        'sushi',
        'bbq',
        'grill',
        'bubble tea',
        'food',
        'dining',
      ],
      words: ['kfc', 'pub', 'паб'],
    ),
    CategoryRule(
      'Groceries',
      prefixes: [
        'хүнс',
        'huns',
        'hvns',
        'дэлгүүр',
        'delguur',
        'supermarket',
        'grocery',
        'market',
        'маркет',
        'nomin',
        'номин',
        'emart',
        'e-mart',
        'имарт',
        'sansar',
        'сансар',
        'orgil',
        'оргил',
        'gs25',
        'gs-',
        'cupos',
        'circle k',
        'circlek',
        '7-eleven',
        'seven eleven',
        'good price',
        'талх',
        'talh',
      ],
      words: ['cu', 'mart', 'мах'],
    ),
    CategoryRule(
      'Phone & internet',
      descriptionOnly: true,
      prefixes: ['нэгж', 'negj', 'интернэт', 'internet', 'утасны', 'utasnii'],
      words: ['дата', 'data'],
    ),
    CategoryRule(
      'Invoices',
      descriptionOnly: true,
      prefixes: ['нэхэмжлэл', 'nehemjlel', 'invoice', 'inv-'],
    ),
    CategoryRule('QPay payments', descriptionOnly: true, prefixes: ['qpay']),
    CategoryRule(
      'SocialPay',
      descriptionOnly: true,
      prefixes: ['socialpay', 'social pay'],
    ),
    CategoryRule(
      'Transfers',
      descriptionOnly: true,
      prefixes: ['шилжүүлэг', 'shiljuuleg', 'shilj', 'transfer'],
      words: ['p2p'],
      patterns: [
        r'\d\*{3,}\d',
        r'\p{L}-с(?![\p{L}\p{N}])',
      ],
    ),
  ];

  static final List<String> expenseCategories = <String>{
    for (final rule in rules) rule.category,
    other,
  }.toList(growable: false);

  static String categorize({
    required bool isIncome,
    required String description,
    String? emailText,
  }) {
    if (isIncome) return income;
    final primary = _normalize(description);
    for (final rule in _compiled) {
      if (rule.matches(primary)) return rule.category;
    }
    final secondary = _normalize(emailText ?? '');
    if (secondary.isNotEmpty) {
      for (final rule in _compiled) {
        if (!rule.descriptionOnly && rule.matches(secondary)) {
          return rule.category;
        }
      }
    }
    return other;
  }

  static final _emailDescriptionPattern = RegExp(
    r'description\s*:\s*(.{1,80}?)\s+balance\s*:',
    caseSensitive: false,
  );

  static String? descriptionFromEmail(String? text) {
    if (text == null || text.isEmpty) return null;
    final flat = text
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&#39;', "'")
        .replaceAll('&quot;', '"')
        .replaceAll(RegExp(r'\s+'), ' ');
    final value = _emailDescriptionPattern.firstMatch(flat)?.group(1)?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  static BankTransaction enrich(BankTransaction transaction) {
    final subject = transaction.emailSubject?.trim() ?? '';
    final title = transaction.title.trim();
    final titleIsFallback = title == subject || title == 'Golomt Bank';
    final fromEmail = descriptionFromEmail(transaction.emailSnippet);
    final useEmail =
        fromEmail != null &&
        (titleIsFallback ||
            fromEmail.toLowerCase().startsWith(title.toLowerCase()));
    final description = useEmail ? fromEmail : (titleIsFallback ? '' : title);
    return transaction.copyWith(
      title: useEmail ? fromEmail : null,
      category: categorize(
        isIncome: transaction.isIncome,
        description: description,
        emailText: '$subject\n${transaction.emailSnippet ?? ''}',
      ),
    );
  }

  static String _normalize(String text) =>
      text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  static final List<_CompiledRule> _compiled = [
    for (final rule in rules) _CompiledRule(rule),
  ];
}

class _CompiledRule {
  _CompiledRule(CategoryRule rule)
    : category = rule.category,
      descriptionOnly = rule.descriptionOnly,
      _pattern = _build(rule);

  final String category;
  final bool descriptionOnly;
  final RegExp? _pattern;

  bool matches(String text) => _pattern?.hasMatch(text) ?? false;

  static RegExp? _build(CategoryRule rule) {
    final alternatives = [
      for (final prefix in rule.prefixes) _escape(prefix),
      for (final word in rule.words) '${_escape(word)}(?![\\p{L}\\p{N}])',
    ];
    final parts = [
      if (alternatives.isNotEmpty)
        '(?<![\\p{L}\\p{N}])(?:${alternatives.join('|')})',
      ...rule.patterns,
    ];
    if (parts.isEmpty) return null;
    return RegExp(parts.join('|'), unicode: true);
  }

  static String _escape(String keyword) => keyword.replaceAllMapped(
    RegExp(r'[\\^$.*+?()[\]{}|/]'),
    (match) => '\\${match[0]}',
  );
}
