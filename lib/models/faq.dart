class Faq {
  const Faq({
    this.id,
    required this.question,
    required this.answer,
    this.order = 0,
    this.isActive = true,
  });

  final int? id;
  final String question;
  final String answer;
  final int order;
  final bool isActive;

  factory Faq.fromJson(Map<String, dynamic> json) => Faq(
        id: json['id'] as int?,
        question: json['question'] as String? ?? '',
        answer: json['answer'] as String? ?? '',
        order: json['order'] as int? ?? 0,
        isActive: json['is_active'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'question': question,
        'answer': answer,
        'order': order,
        'is_active': isActive,
      };
}