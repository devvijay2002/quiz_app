class QuestionsModel {
  final int id;
  final String type;
  final String question;
  String answer;
  final List<String> choices;

  QuestionsModel({
    required this.id,
    required this.type,
    required this.question,
    required this.answer,
    required this.choices,
  });

  factory QuestionsModel.fromJson(Map<String, dynamic> json) {
    return QuestionsModel(
      id: json['id'],
      type: json['type'],
      question: json['question'],
      answer: json['answer'] ?? "",
      choices: List<String>.from(json['choices'] ?? []),
    );
  }

  @override
  String toString() {
    return 'QuestionsModel('
        'id: $id, '
        'type: $type, '
        'question: $question, '
        'answer: $answer, '
        'choices: $choices'
        ')';
  }
}
