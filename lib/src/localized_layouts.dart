part of 'keyboard_layout.dart';

// Built-in localized layouts. Each follows the common mobile layout for its
// language; less common letters are offered by holding a key.

final FloatingKeyboardLayout _french = FloatingKeyboardLayout.fromCharacters(
  name: 'Français',
  locale: const Locale('fr'),
  rows: const ['azertyuiop', 'qsdfghjklm', "wxcvbn'"],
  alternates: const {
    'a': ['à', 'â', 'æ', 'ä'],
    'c': ['ç'],
    'e': ['é', 'è', 'ê', 'ë'],
    'i': ['î', 'ï'],
    'o': ['ô', 'œ', 'ö'],
    'u': ['ù', 'û', 'ü'],
    'y': ['ÿ'],
  },
);

final FloatingKeyboardLayout _german = FloatingKeyboardLayout.fromCharacters(
  name: 'Deutsch',
  locale: const Locale('de'),
  rows: const ['qwertzuiopü', 'asdfghjklöä', 'yxcvbnm'],
  alternates: const {
    'a': ['à', 'á', 'â', 'æ'],
    'c': ['ç'],
    'e': ['é', 'è', 'ê', 'ë'],
    'i': ['í', 'ì', 'î'],
    'n': ['ñ'],
    'o': ['ó', 'ò', 'ô', 'œ', 'ø'],
    's': ['ß', 'ś', 'š'],
    'u': ['ú', 'ù', 'û'],
  },
);

final FloatingKeyboardLayout _spanish = FloatingKeyboardLayout.fromCharacters(
  name: 'Español',
  locale: const Locale('es'),
  rows: const ['qwertyuiop', 'asdfghjklñ', 'zxcvbnm'],
  alternates: const {
    'a': ['á', 'à'],
    'c': ['ç'],
    'e': ['é', 'è'],
    'i': ['í', 'ï'],
    'o': ['ó', 'ò'],
    'u': ['ú', 'ü'],
    '.': ['¿', '¡'],
  },
);

final FloatingKeyboardLayout _swedish = FloatingKeyboardLayout.fromCharacters(
  name: 'Svenska',
  locale: const Locale('sv'),
  rows: const ['qwertyuiopå', 'asdfghjklöä', 'zxcvbnm'],
  alternates: const {
    'a': ['à', 'á'],
    'e': ['é', 'è'],
    'o': ['ø', 'ó'],
    'u': ['ü'],
  },
);

final FloatingKeyboardLayout _norwegian = FloatingKeyboardLayout.fromCharacters(
  name: 'Norsk',
  locale: const Locale('nb'),
  rows: const ['qwertyuiopå', 'asdfghjkløæ', 'zxcvbnm'],
  alternates: const {
    'a': ['à', 'á', 'ä'],
    'e': ['é', 'è', 'ê'],
    'o': ['ó', 'ò', 'ô', 'ö'],
    'u': ['ü'],
  },
);

final FloatingKeyboardLayout _danish = FloatingKeyboardLayout.fromCharacters(
  name: 'Dansk',
  locale: const Locale('da'),
  rows: const ['qwertyuiopå', 'asdfghjklæø', 'zxcvbnm'],
  alternates: const {
    'a': ['á', 'ä'],
    'e': ['é'],
    'o': ['ó', 'ö'],
    'u': ['ü'],
  },
);

final FloatingKeyboardLayout _russian = FloatingKeyboardLayout.fromCharacters(
  name: 'Русский',
  locale: const Locale('ru'),
  rows: const ['йцукенгшщзх', 'фывапролджэ', 'ячсмитьбю'],
  alternates: const {
    'е': ['ё'],
    'ь': ['ъ'],
  },
);

final FloatingKeyboardLayout _greek = FloatingKeyboardLayout.fromCharacters(
  name: 'Ελληνικά',
  locale: const Locale('el'),
  rows: const ['ςερτυθιοπ', 'ασδφγηξκλ', 'ζχψωβνμ'],
  alternates: const {
    'α': ['ά'],
    'ε': ['έ'],
    'η': ['ή'],
    'ι': ['ί', 'ϊ', 'ΐ'],
    'ο': ['ό'],
    'υ': ['ύ', 'ϋ', 'ΰ'],
    'ω': ['ώ'],
  },
);

final FloatingKeyboardLayout _arabic = FloatingKeyboardLayout.fromCharacters(
  name: 'العربية',
  locale: const Locale('ar'),
  rows: const ['ضصثقفغعهخحج', 'شسيبلاتنمكط', 'ذءؤرىةوزظد'],
  includeShift: false,
  alternates: const {
    'ا': ['أ', 'إ', 'آ'],
    'ي': ['ئ'],
    'ى': ['ئ'],
    'و': ['ؤ'],
    'ه': ['ة'],
    'ل': ['لا'],
    ',': ['،', '؛', '؟'],
  },
);

final FloatingKeyboardLayout _hebrew = FloatingKeyboardLayout.fromCharacters(
  name: 'עברית',
  locale: const Locale('he'),
  rows: const ['קראטוןםפ', 'שדגכעיחלךף', 'זסבהנמצתץ'],
  includeShift: false,
);

// Hindi and Malayalam follow InScript key positions: the same key gives the
// equivalent sound in each script, and shift gives the second layer.

final FloatingKeyboardLayout _hindi = FloatingKeyboardLayout.fromCharacters(
  name: 'हिन्दी',
  locale: const Locale('hi'),
  rows: const [
    'ौ ै ा ी ू ब ह ग द ज ड',
    'ो े ् ि ु प र क त च ट',
    'ृ ं म न व ल स ष य',
  ],
  shiftedValues: const {
    'ौ': 'औ', 'ै': 'ऐ', 'ा': 'आ', 'ी': 'ई', 'ू': 'ऊ', 'ब': 'भ', //
    'ह': 'ङ', 'ग': 'घ', 'द': 'ध', 'ज': 'झ', 'ड': 'ढ', //
    'ो': 'ओ', 'े': 'ए', '्': 'अ', 'ि': 'इ', 'ु': 'उ', 'प': 'फ', //
    'र': 'ऱ', 'क': 'ख', 'त': 'थ', 'च': 'छ', 'ट': 'ठ', //
    'ृ': 'ऋ', 'ं': 'ँ', 'म': 'ण', 'न': 'ञ', 'ल': 'ळ', 'स': 'श', //
  },
  alternates: const {
    'ं': ['ः'],
    'ो': ['ॉ'],
    'ओ': ['ऑ'],
    'क': ['क़', 'क्ष'],
    'ख': ['ख़'],
    'ग': ['ग़'],
    'ज': ['ज़', 'ज्ञ'],
    'ड': ['ड़'],
    'ढ': ['ढ़'],
    'फ': ['फ़'],
    'त': ['त्र'],
    'श': ['श्र'],
    '.': ['।', '॥'],
  },
);

final FloatingKeyboardLayout _malayalam = FloatingKeyboardLayout.fromCharacters(
  name: 'മലയാളം',
  locale: const Locale('ml'),
  rows: const [
    'ൌ ൈ ാ ീ ൂ ബ ഹ ഗ ദ ജ ഡ',
    'ോ േ ് ി ു പ ര ക ത ച ട',
    'െ ം മ ന വ ല സ ഷ യ',
  ],
  shiftedValues: const {
    'ൌ': 'ഔ', 'ൈ': 'ഐ', 'ാ': 'ആ', 'ീ': 'ഈ', 'ൂ': 'ഊ', 'ബ': 'ഭ', //
    'ഹ': 'ങ', 'ഗ': 'ഘ', 'ദ': 'ധ', 'ജ': 'ഝ', 'ഡ': 'ഢ', //
    'ോ': 'ഓ', 'േ': 'ഏ', '്': 'അ', 'ി': 'ഇ', 'ു': 'ഉ', 'പ': 'ഫ', //
    'ര': 'റ', 'ക': 'ഖ', 'ത': 'ഥ', 'ച': 'ഛ', 'ട': 'ഠ', //
    'െ': 'എ', 'ം': 'ഃ', 'മ': 'ണ', 'ന': 'ഞ', 'വ': 'ഴ', 'ല': 'ള', //
    'സ': 'ശ', //
  },
  alternates: const {
    'ൌ': ['ൗ'],
    'ോ': ['ൊ'],
    'ഓ': ['ഒ'],
    'ണ': ['ൺ'],
    'ന': ['ൻ'],
    'ര': ['ർ', 'ൃ'],
    'ക': ['ക്ഷ'],
    'ശ': ['ശ്ര'],
    'റ': ['ഋ'],
    'ല': ['ൽ'],
    'ള': ['ൾ'],
  },
);
