/// Offline Bilingual Dictionary + Urdu <-> Roman-English Transliterator
/// Ensures menu items, kitchen ingredients, and custom names switch cleanly
/// between Urdu (`ur`) and English (`en`) even if entered in only one language.
class BilingualTranslator {
  BilingualTranslator._();

  static final RegExp _urduScriptRegex = RegExp(r'[\u0600-\u06FF]');

  static bool hasUrduScript(String text) => _urduScriptRegex.hasMatch(text);

  // Common Chai Hotel / Dhaba / Kitchen / Bakery / Khata bilingual pairs (English <-> Urdu)
  static const List<List<String>> _phrasePairs = [
    ['karak chai', 'کڑک چائے'],
    ['doodh patti', 'دودھ پتی'],
    ['green tea', 'سبز چائے'],
    ['kashmiri chai', 'کشمیری چائے'],
    ['matka chai', 'مٹکہ چائے'],
    ['sulemani chai', 'سلیمانی چائے'],
    ['special chai', 'سپیشل چائے'],
    ['gur wali chai', 'گڑ والی چائے'],
    ['elaichi chai', 'الائچی چائے'],
    ['sada paratha', 'سادہ پراٹھا'],
    ['aloo paratha', 'آلو پراٹھا'],
    ['meetha paratha', 'میٹھا پراٹھا'],
    ['cheese paratha', 'چیز پراٹھا'],
    ['lachha paratha', 'لچھا پراٹھا'],
    ['tandoori roti', 'تندوری روٹی'],
    ['khamiri naan', 'خمیری نان'],
    ['roghani naan', 'روغنی نان'],
    ['half fry egg', 'ہاف فرائی انڈا'],
    ['half fry', 'ہاف فرائی'],
    ['full fry', 'فل فرائی'],
    ['daal chana', 'دال چنا'],
    ['chana masala', 'چنا مصالحہ'],
    ['cake rusk', 'کیک رس'],
    ['nan khatai', 'نان خطائی'],
    ['cream roll', 'کریم رول'],
    ['bun maska', 'بن مسکہ'],
    ['cold drink', 'کولڈ ڈرنک'],
    ['mineral water', 'منرل واٹر'],
    ['mango shake', 'مینگو شیک'],
    ['fresh milk', 'تازہ دودھ'],
    ['tea leaves', 'چائے کی پتی'],
    ['cooking oil', 'کوکنگ آئل'],
    ['vegetable ghee', 'گھی'],
    ['fine flour', 'میدہ'],
    ['whole wheat flour', 'آٹا'],
    ['gas cylinder', 'گیس سلنڈر'],
    ['ice block', 'برف کی سلی'],
    ['night watchman', 'چوکیدار'],
    ['baldia challan', 'بلدیہ چالان'],
    ['madina bakery', 'مدینہ بیکری'],
    ['madina tandoor', 'مدینہ تندور'],
    ['bilal bakery', 'بلال بیکری'],
    ['bilal suppliers', 'بلال سپلائرز'],
    ['ahmad traders', 'احمد ٹریڈرز'],
    ['bank al-habib', 'بینک الحبیب'],
    ['al-madina chai hotel', 'المدینہ چائے ہوٹل'],
    ['chai hotel', 'چائے ہوٹل'],
    ['royal chai point', 'روئل چائے پوائنٹ'],
  ];

  static const List<List<String>> _wordPairs = [
    ['chai', 'چائے'],
    ['tea', 'چائے'],
    ['coffee', 'کافی'],
    ['doodh', 'دودھ'],
    ['milk', 'دودھ'],
    ['patti', 'پتی'],
    ['sugar', 'چینی'],
    ['cheeni', 'چینی'],
    ['atta', 'آٹا'],
    ['flour', 'آٹا'],
    ['maida', 'میدہ'],
    ['oil', 'آئل'],
    ['ghee', 'گھی'],
    ['paratha', 'پراٹھا'],
    ['roti', 'روٹی'],
    ['naan', 'نان'],
    ['omelet', 'آملیٹ'],
    ['omelette', 'آملیٹ'],
    ['egg', 'انڈا'],
    ['eggs', 'انڈے'],
    ['anda', 'انڈا'],
    ['anday', 'انڈے'],
    ['chana', 'چنا'],
    ['daal', 'دال'],
    ['salan', 'سالن'],
    ['curry', 'سالن'],
    ['samosa', 'سموسہ'],
    ['samosas', 'سموسے'],
    ['pakora', 'پکوڑا'],
    ['pakoray', 'پکوڑے'],
    ['biscuit', 'بسکٹ'],
    ['cake', 'کیک'],
    ['rusk', 'رس'],
    ['bun', 'بن'],
    ['butter', 'مکھن'],
    ['makhan', 'مکھن'],
    ['lassi', 'لسی'],
    ['water', 'پانی'],
    ['pani', 'پانی'],
    ['ice', 'برف'],
    ['baraf', 'برف'],
    ['juice', 'جوس'],
    ['shake', 'شیک'],
    ['mango', 'آم'],
    ['special', 'سپیشل'],
    ['karak', 'کڑک'],
    ['masala', 'مصالحہ'],
    ['bakery', 'بیکری'],
    ['tandoor', 'تندور'],
    ['hotel', 'ہوٹل'],
    ['dhaba', 'ڈھابہ'],
    ['cafe', 'کیفے'],
    ['store', 'اسٹور'],
    ['shop', 'دکان'],
    ['traders', 'ٹریڈرز'],
    ['suppliers', 'سپلائرز'],
    ['vendor', 'سپلائر'],
    ['wala', 'والا'],
    ['bhatta', 'بھتہ'],
    ['baldia', 'بلدیہ'],
    ['challan', 'چالان'],
    ['tax', 'ٹیکس'],
    ['gas', 'گیس'],
    ['electricity', 'بجلی'],
    ['rent', 'کرایہ'],
    ['watchman', 'چوکیدار'],
    ['chowkidar', 'چوکیدار'],
    ['security', 'سیکیورٹی'],
    ['salt', 'نمک'],
    ['namak', 'نمک'],
    ['spices', 'مصالحہ'],
    ['cardamom', 'الائچی'],
    ['fresh', 'تازہ'],
    ['morning', 'صبح'],
    ['evening', 'شام'],
    ['night', 'رات'],
    ['breakfast', 'ناشتہ'],
    ['lunch', 'دوپہر'],
    ['dinner', 'رات کھانا'],
    ['chicken', 'چکن'],
    ['beef', 'بیف'],
    ['mutton', 'مٹن'],
    ['karahi', 'کڑاہی'],
    ['biryani', 'بریانی'],
    ['qorma', 'قورمہ'],
    ['nihari', 'نہاری'],
    ['halwa', 'حلوہ'],
    ['puri', 'پوری'],
    ['kebab', 'کباب'],
    ['tikka', 'تکہ'],
    ['plate', 'پلیٹ'],
    ['cup', 'کپ'],
    ['glass', 'گلاس'],
    ['bottle', 'بوتل'],
    ['pepsi', 'پیپسی'],
    ['coke', 'کوک'],
    ['sprite', 'سپرائٹ'],
    ['table', 'ٹیبل'],
    ['takeaway', 'ٹیک اوے'],
    ['counter', 'کاؤنٹر'],
    ['bill', 'بل'],
    ['cash', 'کیش'],
    ['udhaar', 'ادھار'],
    ['settled', 'کلیئر'],
    ['payment', 'ادائیگی'],
    ['paid', 'ادا'],
    ['received', 'وصول'],
    ['big', 'بڑا'],
    ['small', 'چھوٹا'],
    ['full', 'فل'],
    ['half', 'ہاف'],
    ['royal', 'روئل'],
    ['point', 'پوائنٹ'],
    ['ali', 'علی'],
    ['ahmad', 'احمد'],
    ['ahmed', 'احمد'],
    ['bilal', 'بلال'],
    ['hamza', 'حمزہ'],
    ['usman', 'عثمان'],
    ['umar', 'عمر'],
    ['hassan', 'حسن'],
    ['hussain', 'حسین'],
    ['khan', 'خان'],
    ['tariq', 'طارق'],
    ['irfan', 'عرفان'],
    ['kamran', 'کامران'],
    ['imran', 'عمران'],
    ['salman', 'سلمان'],
    ['rizwan', 'رضوان'],
    ['kashif', 'کاشف'],
    ['aslam', 'اسلم'],
    ['akram', 'اکرم'],
    ['javed', 'جاوید'],
    ['madina', 'مدینہ'],
    ['lahore', 'لاہور'],
    ['karachi', 'کراچی'],
    ['multan', 'ملتان'],
    ['faisalabad', 'فیصل آباد'],
    ['peshawar', 'پشاور'],
    ['islamabad', 'اسلام آباد'],
    ['pansari', 'پنساری'],
    ['karyana', 'کریانہ'],
    ['kalonji', 'کلونجی'],
    ['zeera', 'زیرہ'],
    ['sonf', 'سونف'],
    ['chawal', 'چاول'],
    ['rice', 'چاول'],
    ['dalda', 'ڈالڈا'],
    ['unilever', 'یونی لیور'],
    ['national', 'نیشنل'],
    ['pantene', 'پینٹین'],
    ['sunsilk', 'سن سلک'],
    ['lipton', 'لپٹن'],
    ['surf', 'سرف'],
    ['lifebuoy', 'لائف بوائے'],
    ['soap', 'صابن'],
    ['shampoo', 'شیمپو'],
    ['ketchup', 'کیچپ'],
    ['achar', 'اچار'],
    ['kheer', 'کھیر'],
    ['matchbox', 'ماچس'],
    ['rashan', 'راشن'],
    ['bismillah', 'بسم اللہ'],
  ];

  static final Map<String, String> _enToUr = {
    for (final p in _phrasePairs) p[0]: p[1],
    for (final p in _wordPairs) p[0]: p[1],
  };

  static final Map<String, String> _urToEn = {
    for (final p in _phrasePairs) p[1]: _titleCase(p[0]),
    for (final p in _wordPairs) p[1]: _titleCase(p[0]),
  };

  static String _titleCase(String s) {
    return s
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  /// Resolves the best display string given stored English and Urdu columns and current app language.
  static String display({
    required String en,
    required String ur,
    required bool isUrdu,
  }) {
    final trimmedEn = en.trim();
    final trimmedUr = ur.trim();

    if (isUrdu) {
      if (trimmedUr.isNotEmpty && hasUrduScript(trimmedUr)) {
        return trimmedUr;
      }
      if (trimmedUr.isNotEmpty && trimmedUr != trimmedEn) {
        return toUrdu(trimmedUr);
      }
      return toUrdu(trimmedEn.isNotEmpty ? trimmedEn : trimmedUr);
    }

    if (trimmedEn.isNotEmpty && !hasUrduScript(trimmedEn)) {
      return trimmedEn;
    }
    if (trimmedEn.isNotEmpty && trimmedEn != trimmedUr) {
      return toEnglish(trimmedEn);
    }
    return toEnglish(trimmedUr.isNotEmpty ? trimmedUr : trimmedEn);
  }

  /// Localizes any single string (for order bill snapshots, voice results, etc.) when displaying in [isUrdu] mode.
  static String localize(String raw, {required bool isUrdu}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return raw;
    if (isUrdu) {
      return hasUrduScript(trimmed) ? trimmed : toUrdu(trimmed);
    }
    return hasUrduScript(trimmed) ? toEnglish(trimmed) : trimmed;
  }

  /// Converts English / Roman-Urdu text to Urdu script offline using dictionary phrases + phonetic fallback.
  static String toUrdu(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';
    if (hasUrduScript(trimmed)) return trimmed;

    String working = trimmed.toLowerCase();
    for (final pair in _phrasePairs) {
      if (working == pair[0]) return pair[1];
      if (working.contains(pair[0])) {
        working = working.replaceAll(pair[0], ' ${pair[1]} ');
      }
    }

    final tokens = working.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    final converted = tokens.map((tok) {
      if (hasUrduScript(tok)) return tok;
      if (RegExp(r'^[0-9.\-+:/()]+$').hasMatch(tok)) return tok;
      final match = RegExp(r'^([^A-Za-z0-9]*)([A-Za-z0-9\-]+)([^A-Za-z0-9]*)$').firstMatch(tok);
      if (match == null) return _romanWordToUrdu(tok);
      final lead = match.group(1) ?? '';
      final core = match.group(2) ?? '';
      final trail = match.group(3) ?? '';
      if (RegExp(r'^[0-9]+$').hasMatch(core)) return tok;
      final dict = _enToUr[core];
      final translated = dict ?? _romanWordToUrdu(core);
      return '$lead$translated$trail';
    });
    return converted.join(' ').trim();
  }

  /// Converts Urdu-script text to clean Title-Case English/Roman text offline.
  static String toEnglish(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';
    if (!hasUrduScript(trimmed)) return trimmed;

    String working = trimmed;
    for (final pair in _phrasePairs) {
      if (working == pair[1]) return _titleCase(pair[0]);
      if (working.contains(pair[1])) {
        working = working.replaceAll(pair[1], ' ${_titleCase(pair[0])} ');
      }
    }

    final tokens = working.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    final converted = tokens.map((tok) {
      if (!hasUrduScript(tok)) return tok;
      final match = RegExp(r'^([^\u0600-\u06FF]*)([\u0600-\u06FF]+)([^\u0600-\u06FF]*)$').firstMatch(tok);
      if (match == null) return _urduWordToRoman(tok);
      final lead = match.group(1) ?? '';
      final core = match.group(2) ?? '';
      final trail = match.group(3) ?? '';
      final dict = _urToEn[core];
      final translated = dict ?? _urduWordToRoman(core);
      return '$lead$translated$trail';
    });
    return converted.join(' ').trim();
  }

  static String _romanWordToUrdu(String word) {
    final w = word.toLowerCase();
    final buf = StringBuffer();
    int i = 0;

    while (i < w.length) {
      // Multi-char phonetic digraphs first
      if (i + 2 <= w.length) {
        final pair = w.substring(i, i + 2);
        const digraphs = {
          'kh': 'خ',
          'gh': 'غ',
          'sh': 'ش',
          'ch': 'چ',
          'th': 'تھ',
          'ph': 'پھ',
          'bh': 'بھ',
          'dh': 'دھ',
          'jh': 'جھ',
          'oo': 'و',
          'ee': 'ی',
          'aa': 'آ',
          'ai': 'ے',
          'ay': 'ے',
          'au': 'او',
        };
        if (digraphs.containsKey(pair)) {
          buf.write(digraphs[pair]);
          i += 2;
          continue;
        }
      }

      final ch = w[i];
      if (i == 0) {
        const startMap = {
          'a': 'ا',
          'e': 'ا',
          'i': 'ا',
          'o': 'او',
          'u': 'ا',
        };
        if (startMap.containsKey(ch)) {
          buf.write(startMap[ch]);
          i++;
          continue;
        }
      }

      const charMap = {
        'a': 'ا',
        'b': 'ب',
        'c': 'ک',
        'd': 'د',
        'e': 'ی',
        'f': 'ف',
        'g': 'گ',
        'h': 'ہ',
        'i': 'ی',
        'j': 'ج',
        'k': 'ک',
        'l': 'ل',
        'm': 'م',
        'n': 'ن',
        'o': 'و',
        'p': 'پ',
        'q': 'ق',
        'r': 'ر',
        's': 'س',
        't': 'ت',
        'u': 'و',
        'v': 'و',
        'w': 'و',
        'x': 'کس',
        'y': 'ی',
        'z': 'ز',
      };
      if (charMap.containsKey(ch)) {
        // Avoid trailing extra 'ا' when not needed? Keep phonetic clarity.
        buf.write(charMap[ch]);
      } else {
        buf.write(ch);
      }
      i++;
    }
    return buf.toString();
  }

  static String _urduWordToRoman(String word) {
    const map = {
      'آ': 'aa',
      'ا': 'a',
      'ب': 'b',
      'پ': 'p',
      'ت': 't',
      'ٹ': 't',
      'ث': 's',
      'ج': 'j',
      'چ': 'ch',
      'ح': 'h',
      'خ': 'kh',
      'د': 'd',
      'ڈ': 'd',
      'ذ': 'z',
      'ر': 'r',
      'ڑ': 'r',
      'ز': 'z',
      'ژ': 'zh',
      'س': 's',
      'ش': 'sh',
      'ص': 's',
      'ض': 'z',
      'ط': 't',
      'ظ': 'z',
      'ع': 'a',
      'غ': 'gh',
      'ف': 'f',
      'ق': 'q',
      'ک': 'k',
      'گ': 'g',
      'ل': 'l',
      'م': 'm',
      'ن': 'n',
      'ں': 'n',
      'و': 'o',
      'ہ': 'h',
      'ھ': 'h',
      'ی': 'i',
      'ے': 'e',
      'ئ': 'i',
      'ء': '',
    };
    final buf = StringBuffer();
    for (final rune in word.runes) {
      final ch = String.fromCharCode(rune);
      buf.write(map[ch] ?? ch);
    }
    final res = buf.toString().trim();
    return res.isEmpty ? word : _titleCase(res);
  }
}
