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

  // --- ADD THIS METHOD ---
  QuestionsModel copyWith({
    int? id,
    String? type,
    String? question,
    String? answer,
    List<String>? choices,
  }) {
    return QuestionsModel(
      id: id ?? this.id,
      type: type ?? this.type,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      // strictly copy the list so the new object doesn't reference the old list memory
      choices: choices ?? List.from(this.choices),
    );
  }
  // -----------------------

  factory QuestionsModel.fromJson(Map<String, dynamic> json) {
    return QuestionsModel(
      id: json['id'],
      type: json['type'],
      question: json['question'],
      answer: json['answer'] ?? "",
      choices: List<String>.from(json['choices'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "type": type,
      "question": question,
      "answer": answer,
      "choices": choices,
    };
  }

  @override
  String toString() {
    return 'QuestionsModel(id: $id, type: $type, question: $question, answer: $answer, choices: $choices)';
  }
}