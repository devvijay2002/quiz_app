

class CIOModel {
  final String name;
  final String companyName;
  final String mobile;
  final List<AssessmentItem>? assessment;

  CIOModel({
    this.name = "",
    this.companyName = "",
    this.mobile = "",
    this.assessment = const [],
  });

  factory CIOModel.fromJson(Map<String, dynamic> json) => CIOModel(
    name: json['name'],
    companyName: json['company_name'],
    mobile: json['mobile'],
    assessment: json['assessment']?.map((e) => AssessmentItem.fromJson(e))?.toList(),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'company_name': companyName,
    'mobile': mobile,
    'assessment': assessment?.map((e) => e.toJson()).toList(),
  };
}

class AssessmentItem {
  final int? id;
  final String type;
  final String question;
  final String answer;
  final List<String>? choices;

  AssessmentItem({
    this.id = 0,
    this.type = "",
    this.question = "",
    this.answer = "",
    this.choices = const [],
  });

  factory AssessmentItem.fromJson(Map<String, dynamic> json) => AssessmentItem(
    id: json['id'],
    type: json['type'],
    question: json['question'],
    answer: json['answer'],
    choices: json['choices']?.map((e) => e)?.toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'question': question,
    'answer': answer,
    'choices': choices?.map((e) => e).toList(),
  };
}

