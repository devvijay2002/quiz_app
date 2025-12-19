import 'package:cio_instructions/constants/api_routes.dart';

class QuestionsModel {
  final int id;
  final String type;
  final String question;
  String answer;
  String? image;
  final List<String> choices;

  QuestionsModel({
    required this.id,
    required this.type,
    required this.question,
    required this.answer,
    required this.choices,
    this.image,
  });


  QuestionsModel copyWith({
    int? id,
    String? type,
    String? question,
    String? answer,
    List<String>? choices,
    String? image,
  }) {
    return QuestionsModel(
      id: id ?? this.id,
      type: type ?? this.type,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      image: image ?? this.image,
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
      image:json['image'] !=null && json['image']!.isNotEmpty ?"$baseUrl/${json['image']}":"",
      choices: List<String>.from(json['choices'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "type": type,
      "question": question,
      "answer": answer,
      "image": image,
      "choices": choices,
    };
  }

  @override
  String toString() {
    return 'QuestionsModel(id: $id, type: $type, question: $question, answer: $answer, image: $image, choices: $choices)';
  }
}