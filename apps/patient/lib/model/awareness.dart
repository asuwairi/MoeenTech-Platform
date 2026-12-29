import '../l10n/app_localizations.dart';

enum EventKind { forum, conference, course }

/// Sample awareness listings for the diabetic-foot events page.
/// Dates/venues are placeholders until real listings are wired to the platform.
class AwarenessEvent {
  final String id;
  final EventKind kind;
  final String titleEn;
  final String titleAr;
  final String descEn;
  final String descAr;
  final DateTime date;
  final bool online;

  const AwarenessEvent({
    required this.id,
    required this.kind,
    required this.titleEn,
    required this.titleAr,
    required this.descEn,
    required this.descAr,
    required this.date,
    required this.online,
  });

  String get title => AppLocale.isArabic ? titleAr : titleEn;
  String get description => AppLocale.isArabic ? descAr : descEn;
}

class AwarenessTip {
  final String en;
  final String ar;
  const AwarenessTip(this.en, this.ar);
  String get text => AppLocale.isArabic ? ar : en;
}

class AwarenessData {
  static const tips = <AwarenessTip>[
    AwarenessTip(
      'Check both feet every day — tops, soles, heels and between the toes.',
      'افحص قدميك كل يوم — الأعلى والأسفل والكعب وما بين الأصابع.',
    ),
    AwarenessTip(
      'Wash with lukewarm water and dry well, especially between the toes.',
      'اغسل قدميك بماء فاتر وجففهما جيدًا خاصة بين الأصابع.',
    ),
    AwarenessTip(
      'Never walk barefoot, indoors or outdoors. Wear soft, well-fitting shoes and clean socks.',
      'لا تمشِ حافيًا أبدًا، داخل المنزل أو خارجه. ارتدِ حذاءً مريحًا مناسبًا وجوارب نظيفة.',
    ),
    AwarenessTip(
      'Do not cut calluses or corns yourself and avoid hot-water bottles or heaters on your feet.',
      'لا تقصّ الجسأة أو الثآليل بنفسك وتجنب قِرب الماء الساخن والمدافئ على قدميك.',
    ),
    AwarenessTip(
      'Keep your blood sugar within the target your doctor gave you.',
      'حافظ على سكر الدم ضمن الهدف الذي حدده لك طبيبك.',
    ),
    AwarenessTip(
      'A cut, blister, redness, swelling or a wound that is not healing? Contact your doctor the same day.',
      'جرح أو فقاعة أو احمرار أو تورّم أو قرحة لا تلتئم؟ تواصل مع طبيبك في اليوم نفسه.',
    ),
  ];

  static final events = <AwarenessEvent>[
    AwarenessEvent(
      id: 'f1',
      kind: EventKind.forum,
      titleEn: 'Living well with diabetic foot — patient forum',
      titleAr: 'منتدى: العيش بصحة مع القدم السكرية',
      descEn:
          'An open online discussion where patients and care teams share daily routines, questions and experiences.',
      descAr:
          'نقاش مفتوح عبر الإنترنت يتبادل فيه المرضى وفرق الرعاية الروتين اليومي والأسئلة والتجارب.',
      date: DateTime(2027, 1, 16, 18, 0),
      online: true,
    ),
    AwarenessEvent(
      id: 'f2',
      kind: EventKind.forum,
      titleEn: 'Ask the specialist — community Q&A',
      titleAr: 'منتدى: اسأل المختص',
      descEn:
          'Submit your questions about foot wounds, dressings and prevention and hear answers from a specialist.',
      descAr:
          'أرسل أسئلتك عن جروح القدم والضمادات والوقاية واستمع لإجابات المختصين.',
      date: DateTime(2027, 2, 20, 19, 0),
      online: true,
    ),
    AwarenessEvent(
      id: 'c1',
      kind: EventKind.conference,
      titleEn: 'Diabetic Foot Care Conference',
      titleAr: 'مؤتمر العناية بالقدم السكرية',
      descEn:
          'Sessions on prevention, early detection and modern wound care for patients and families. Venue to be announced.',
      descAr:
          'جلسات عن الوقاية والكشف المبكر والعناية الحديثة بالجروح للمرضى وأسرهم. يُعلن المكان لاحقًا.',
      date: DateTime(2027, 3, 12, 9, 0),
      online: false,
    ),
    AwarenessEvent(
      id: 'c2',
      kind: EventKind.conference,
      titleEn: 'Diabetes & Wound Healing Symposium',
      titleAr: 'ندوة السكري والتئام الجروح',
      descEn:
          'A one-day symposium on how blood sugar control, nutrition and footwear affect healing. Hybrid attendance.',
      descAr:
          'ندوة ليوم واحد عن تأثير ضبط السكر والتغذية والأحذية على التئام الجروح. الحضور حضوري وعن بُعد.',
      date: DateTime(2027, 4, 24, 10, 0),
      online: true,
    ),
    AwarenessEvent(
      id: 'k1',
      kind: EventKind.course,
      titleEn: 'Daily foot care basics (4-session course)',
      titleAr: 'دورة أساسيات العناية اليومية بالقدم (٤ جلسات)',
      descEn:
          'Learn how to inspect, clean and protect your feet every day, step by step.',
      descAr: 'تعلّم خطوة بخطوة كيف تفحص قدميك وتنظفهما وتحميهما كل يوم.',
      date: DateTime(2027, 1, 25, 17, 0),
      online: true,
    ),
    AwarenessEvent(
      id: 'k2',
      kind: EventKind.course,
      titleEn: 'Choosing the right footwear — workshop',
      titleAr: 'ورشة: اختيار الحذاء المناسب',
      descEn:
          'Practical guidance on fitting, materials and socks for people with diabetes.',
      descAr: 'إرشادات عملية حول المقاس والخامات والجوارب لمرضى السكري.',
      date: DateTime(2027, 2, 6, 11, 0),
      online: false,
    ),
    AwarenessEvent(
      id: 'k3',
      kind: EventKind.course,
      titleEn: 'Managing blood sugar to protect your feet',
      titleAr: 'دورة: ضبط السكر لحماية قدميك',
      descEn:
          'Understand targets, monitoring and nutrition and how they relate to foot health.',
      descAr: 'افهم الأهداف والمتابعة والتغذية وعلاقتها بصحة القدم.',
      date: DateTime(2027, 3, 3, 18, 30),
      online: true,
    ),
  ];
}
