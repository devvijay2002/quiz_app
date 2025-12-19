class CIOModel {
  String name;
  String companyName;
  String mobile;
  List<AssessmentItem>? assessment;

  CIOModel({
    this.name = "",
    this.companyName = "",
    this.mobile = "",
    this.assessment = const [],
  });

  factory CIOModel.fromJson(Map<String, dynamic> json) => CIOModel(
    name: json['name']??'',
    companyName: json['company_name']??'',
    mobile: json['mobile']??'',
    assessment: json['assessment'] !=null?json['assessment']
        ?.map<AssessmentItem>((e) => AssessmentItem.fromJson(e))
        .toList():[]
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'company_name': companyName,
    'mobile': mobile,
    'assessment': assessment?.map((e) => e.toJson()).toList(),
  };

  @override
  String toString() {
    return 'CIOModel('
        'name: $name, '
        'companyName: $companyName, '
        'mobile: $mobile, '
        'assessment: $assessment'
        ')';
  }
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
    id: json['id']??1,
    type: json['type'],
    question: json['question'],
    answer: json['answer'],
    choices: json['choices']?.map<String>((e) => e.toString()).toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'question': question,
    'answer': answer,
    'choices': choices?.toList(),
  };

  @override
  String toString() {
    return 'AssessmentItem('
        'id: $id, '
        'type: $type, '
        'question: $question, '
        'answer: $answer, '
        'choices: $choices'
        ')';
  }
}
