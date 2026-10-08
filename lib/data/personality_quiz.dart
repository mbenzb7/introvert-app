/// แบบทดสอบ Introvert–Extrovert (แกนเดียว 12 ข้อ) — ข้อคำถามเขียนขึ้นเอง
/// ไม่ใช่ข้อสอบ MBTI® ทางการ และไม่ใช่การวินิจฉัยทางวิทยาศาสตร์ ใช้เพื่อสะท้อนตัวเอง
class QuizQuestion {
  final String text;

  /// true = ถ้าเห็นด้วยแปลว่าค่อนไปทาง Introvert, false = ค่อนไปทาง Extrovert
  final bool introvertKeyed;

  const QuizQuestion(this.text, {required this.introvertKeyed});
}

class QuizOutcome {
  /// เปอร์เซ็นต์ Introvert (0-100)
  final int percent;
  final QuizKind kind;
  final String title;
  final String message;
  final String detail;

  const QuizOutcome({
    required this.percent,
    required this.kind,
    required this.title,
    required this.message,
    required this.detail,
  });
}

enum QuizKind { introvert, ambivert, extrovert }

class PersonalityQuiz {
  PersonalityQuiz._();

  static const List<String> answerLabels = [
    'ไม่เห็นด้วยอย่างยิ่ง',
    'ไม่เห็นด้วย',
    'เฉยๆ / ไม่แน่ใจ',
    'เห็นด้วย',
    'เห็นด้วยอย่างยิ่ง',
  ];

  static const List<QuizQuestion> questions = [
    QuizQuestion('หลังอยู่ท่ามกลางผู้คนมากๆ ฉันรู้สึกเหนื่อยและต้องการเวลาอยู่คนเดียวเพื่อฟื้นพลัง',
        introvertKeyed: true),
    QuizQuestion('ฉันได้พลังงานเพิ่มขึ้นเมื่อได้อยู่ในงานปาร์ตี้หรือกิจกรรมที่มีคนเยอะ',
        introvertKeyed: false),
    QuizQuestion('ฉันชอบคุยลึกๆ กับคนไม่กี่คน มากกว่าคุยเล่นกับคนหลายคน', introvertKeyed: true),
    QuizQuestion('ฉันเริ่มทักทายและคุยกับคนแปลกหน้าได้ง่าย', introvertKeyed: false),
    QuizQuestion('ฉันมักคิดทบทวนให้ดีก่อนพูดหรือตัดสินใจ', introvertKeyed: true),
    QuizQuestion('ฉันชอบคิดออกเสียงและแลกเปลี่ยนไอเดียกับคนอื่นระหว่างที่คิดไปด้วย',
        introvertKeyed: false),
    QuizQuestion('เวลาว่างที่ดีที่สุดของฉันคือการอยู่บ้านทำสิ่งที่ชอบคนเดียว', introvertKeyed: true),
    QuizQuestion('ถ้าอยู่คนเดียวนานๆ ฉันจะเริ่มเบื่อหรืออยากหาใครคุยด้วย', introvertKeyed: false),
    QuizQuestion('ฉันรู้สึกอึดอัดเมื่อต้องเป็นศูนย์กลางของความสนใจ', introvertKeyed: true),
    QuizQuestion('ฉันมีเพื่อนหรือคนรู้จักหลายกลุ่มและชอบพบปะกันบ่อยๆ', introvertKeyed: false),
    QuizQuestion('ฉันชอบสื่อสารด้วยข้อความมากกว่าการโทรหรือคุยต่อหน้า', introvertKeyed: true),
    QuizQuestion('ฉันชอบวางแผนทำกิจกรรมกับคนอื่นในวันหยุด มากกว่าพักอยู่บ้านเฉยๆ',
        introvertKeyed: false),
  ];

  /// [answers] คือคะแนน 1-5 ของแต่ละข้อ (ตามลำดับ [questions]) -> เปอร์เซ็นต์ Introvert 0-100
  static int percentFor(List<int> answers) {
    assert(answers.length == questions.length);
    var sum = 0;
    for (var i = 0; i < questions.length; i++) {
      final a = answers[i];
      sum += questions[i].introvertKeyed ? a : 6 - a;
    }
    final min = questions.length; // ตอบ 1 ทุกข้อ (ฝั่ง Introvert ต่ำสุด)
    final range = questions.length * 4;
    return ((sum - min) / range * 100).round();
  }

  static QuizOutcome outcomeFor(int percent) {
    if (percent >= 60) {
      return QuizOutcome(
        percent: percent,
        kind: QuizKind.introvert,
        title: 'Introvert',
        message: 'ยินดีด้วย คุณยังเป็นชาว Introvert อยู่',
        detail: 'คุณได้พลังจากเวลาส่วนตัวและบทสนทนาที่มีความหมาย '
            'การเข้าสังคมเยอะๆ อาจทำให้เหนื่อยเร็ว ลองใช้ Social Energy Tracker '
            'ช่วยดูแลพลังงานของตัวเอง',
      );
    }
    if (percent >= 40) {
      return QuizOutcome(
        percent: percent,
        kind: QuizKind.ambivert,
        title: 'Ambivert',
        message: 'คุณอยู่กึ่งกลางระหว่าง Introvert กับ Extrovert',
        detail: 'คุณปรับตัวได้ตามสถานการณ์ บางวันอยากเจอผู้คน บางวันอยากอยู่เงียบๆ '
            'การสังเกตว่าวันนี้พลังงานเหลือเท่าไรจะช่วยให้เลือกได้ถูกว่าควรออกไปหรืออยู่พัก',
      );
    }
    return QuizOutcome(
      percent: percent,
      kind: QuizKind.extrovert,
      title: 'ค่อนไปทาง Extrovert',
      message: 'ผลออกมาค่อนไปทาง Extrovert',
      detail: 'คุณได้พลังจากการพบปะผู้คน แต่ทุกคนก็มีวันที่ต้องการพักเหมือนกัน '
          'แอปนี้ยังช่วยดูแลพลังงานและหาจังหวะพักให้คุณได้เหมือนกัน',
    );
  }

  static const String disclaimer =
      'แบบทดสอบนี้ใช้เพื่อสะท้อนตัวเองเท่านั้น ไม่ใช่การวินิจฉัยทางวิทยาศาสตร์ '
      'และไม่ใช่ข้อสอบ MBTI® ทางการ';
}
