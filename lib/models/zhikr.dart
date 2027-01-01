// A zhikr and how many times it is said.
class Zhikr {
  final String text;
  final int repeat;
  final bool fajrOnly;

  // When or how to say it, in Kurdish.
  final String? note;

  // The book and number the text comes from.
  final String? source;

  const Zhikr({
    required this.text,
    required this.repeat,
    this.fajrOnly = false,
    this.note,
    this.source,
  });
}

const List<Zhikr> bangWords = [
  Zhikr(text: 'اللهُ أَكْبَرُ', repeat: 4),
  Zhikr(text: 'أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللهُ', repeat: 2),
  Zhikr(text: 'أَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ اللهِ', repeat: 2),
  Zhikr(text: 'حَيَّ عَلَى الصَّلَاةِ', repeat: 2),
  Zhikr(text: 'حَيَّ عَلَى الْفَلَاحِ', repeat: 2),
  Zhikr(text: 'الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ', repeat: 2, fajrOnly: true),
  Zhikr(text: 'اللهُ أَكْبَرُ', repeat: 2),
  Zhikr(text: 'لَا إِلَهَ إِلَّا اللهُ', repeat: 1),
];

const String duaAfterBang =
    'اللَّهُمَّ رَبَّ هَذِهِ الدَّعْوَةِ التَّامَّةِ، وَالصَّلَاةِ الْقَائِمَةِ، '
    'آتِ مُحَمَّدًا الْوَسِيلَةَ وَالْفَضِيلَةَ، '
    'وَابْعَثْهُ مَقَامًا مَحْمُودًا الَّذِي وَعَدْتَهُ';

const List<Zhikr> afterPrayerZhikrs = [
  Zhikr(text: 'أَسْتَغْفِرُ اللهَ', repeat: 3, source: 'مسلم 591'),
  Zhikr(
    text:
        'اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، '
        'تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ',
    repeat: 1,
    source: 'مسلم 591',
  ),
  Zhikr(text: 'سُبْحَانَ اللهِ', repeat: 33, source: 'مسلم 597'),
  Zhikr(text: 'الْحَمْدُ لِلَّهِ', repeat: 33, source: 'مسلم 597'),
  Zhikr(text: 'اللهُ أَكْبَرُ', repeat: 33, source: 'مسلم 597'),
  Zhikr(
    text:
        'لَا إِلَهَ إِلَّا اللهُ وَحْدَهُ لَا شَرِيكَ لَهُ، '
        'لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، '
        'وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    repeat: 1,
    source: 'مسلم 597',
  ),
];
