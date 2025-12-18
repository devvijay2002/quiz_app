class AssessmentModel {
  // Section 1: Demographics
  DateTime? dob;
  String? gender;

  // Section 2: Physical
  String? height;
  String? weight;
  String? waist;
  String? hip;
  String? sysBp;
  String? diaBp;
  String? heartRate;
  String? o2Sat;
  String? glucose;

  // Section 3: Lifestyle
  String? fruitVegFreq;
  String? fastFoodFreq;
  String? sugarDrinkFreq;
  String? saltIntake;
  String? exerciseWeekly;
  double exerciseIntensity = 5.0;
  List<String> activityTypes = [];

  String? tobaccoStatus;
  num? tobaccoPerday;
  String? tobaccoMode;
  num? tobaccoDuration;

  String? alcoholStatus;
  num? alcoholPerweek;
  num? alcoholConsumptionDuration;
  String? sleepDuration;
  String? sleepQuality;

  // Section 4: Medical
  Map<String, Map<String,dynamic>> conditions = {
    'Hypertension': {
      'status':false,
      "duration":""
    },
    'Diabetes': {
      'status':false,
      "duration":""
    },
    'Prediabetes': {
      'status':false,
      "duration":""
    },
    'Hypothyroidism': {
      'status':false,
      "duration":""
    },
    'Thyroid Disorder': {
      'status':false,
      "duration":""
    },
    'Heart Disease': {
      'status':false,
      "duration":""
    },
    'Kidney Disease': {
      'status':false,
      "duration":""
    },
    'Liver Disease': {
      'status':false,
      "duration":""
    },
    'Lung Disease': {
      'status':false,
      "duration":""
    },
    'Autoimmune Condition': {
      'status':false,
      "duration":""
    },
    'High BP during pregnancy/Pre eclampsia': {
      'status':false,
      "duration":""
    },
  };


  String? familyHeartHistory;
  String? familyDiabetesHistory;
  String? familyStrokeHistory;

  // Section 5: Mental
  String? stressLevel;
  String? depressionSymptoms;
  double mood = 7.0;

  // Serialization for GetStorage
  Map<String, dynamic> toJson() => {
    'dob': dob?.toIso8601String(),
    'gender': gender,
    'height': height,
    'weight': weight,
    'waist': waist,
    'hip': hip,
    'sysBp': sysBp,
    'diaBp': diaBp,
    'heartRate': heartRate,
    'o2Sat': o2Sat,
    'glucose': glucose,
    'fruitVegFreq': fruitVegFreq,
    'fastFoodFreq': fastFoodFreq,
    'sugarDrinkFreq': sugarDrinkFreq,
    'saltIntake': saltIntake,
    'exerciseWeekly': exerciseWeekly,
    'exerciseIntensity': exerciseIntensity,
    'activityTypes': activityTypes,
    'tobaccoStatus': tobaccoStatus,
    'tobaccoPerday': tobaccoPerday,
    'tobaccoMode': tobaccoMode,
    'tobaccoDuration': tobaccoDuration,
    'alcoholStatus': alcoholStatus,
    'alcoholPerweek': alcoholPerweek,
    'alcoholConsumptionDuration': alcoholConsumptionDuration,
    'sleepDuration': sleepDuration,
    'sleepQuality': sleepQuality,
    'conditions': conditions,
    'familyHeartHistory': familyHeartHistory,
    'familyDiabetesHistory': familyDiabetesHistory,
    'familyStrokeHistory': familyStrokeHistory,
    'stressLevel': stressLevel,
    'depressionSymptoms': depressionSymptoms,
    'mood': mood,
  };

  AssessmentModel.fromJson(Map<String, dynamic> json) {
    if (json['dob'] != null) dob = DateTime.parse(json['dob']);
    gender = json['gender'];
    height = json['height'];
    weight = json['weight'];
    waist = json['waist'];
    hip = json['hip'];
    sysBp = json['sysBp'];
    diaBp = json['diaBp'];
    heartRate = json['heartRate'];
    o2Sat = json['o2Sat'];
    glucose = json['glucose'];
    fruitVegFreq = json['fruitVegFreq'];
    fastFoodFreq = json['fastFoodFreq'];
    sugarDrinkFreq = json['sugarDrinkFreq'];
    saltIntake = json['saltIntake'];
    exerciseWeekly = json['exerciseWeekly'];
    exerciseIntensity = json['exerciseIntensity'] ?? 5.0;
    activityTypes = List<String>.from(json['activityTypes'] ?? []);
    tobaccoStatus = json['tobaccoStatus'];
    tobaccoPerday = json['tobaccoPerday'];
    tobaccoMode = json['tobaccoMode'];
    tobaccoDuration = json['tobaccoDuration'];
    alcoholStatus = json['alcoholStatus'];
    alcoholPerweek = json['alcoholPerweek'];
    alcoholConsumptionDuration = json['alcoholConsumptionDuration'];
    sleepDuration = json['sleepDuration'];
    sleepQuality = json['sleepQuality'];
    if (json['conditions'] != null) {
      conditions = Map<String, Map<String,dynamic>>.from(json['conditions']);
    }
    familyHeartHistory = json['familyHeartHistory'];
    familyDiabetesHistory = json['familyDiabetesHistory'];
    familyStrokeHistory = json['familyStrokeHistory'];
    stressLevel = json['stressLevel'];
    depressionSymptoms = json['depressionSymptoms'];
    mood = json['mood'] ?? 7.0;
  }

  @override
  String toString() {
    return '''HealthData(
      -- Section 1: Demographics --
      dob: $dob, 
      gender: $gender, 

      -- Section 2: Physical --
      height: $height, 
      weight: $weight, 
      waist: $waist, 
      hip: $hip, 
      sysBp: $sysBp, 
      diaBp: $diaBp, 
      heartRate: $heartRate, 
      o2Sat: $o2Sat, 
      glucose: $glucose, 

      -- Section 3: Lifestyle --
      fruitVegFreq: $fruitVegFreq, 
      fastFoodFreq: $fastFoodFreq, 
      sugarDrinkFreq: $sugarDrinkFreq, 
      saltIntake: $saltIntake, 
      exerciseWeekly: $exerciseWeekly, 
      exerciseIntensity: $exerciseIntensity, 
      activityTypes: $activityTypes, 
      tobaccoStatus: $tobaccoStatus, 
      tobaccoPerday: $tobaccoPerday, 
      tobaccoMode: $tobaccoMode, 
      tobaccoDuration: $tobaccoDuration, 
      alcoholStatus: $alcoholStatus, 
      alcoholPerweek: $alcoholPerweek, 
      alcoholConsumptionDuration: $alcoholConsumptionDuration, 
      sleepDuration: $sleepDuration, 
      sleepQuality: $sleepQuality, 

      -- Section 4: Medical --
      conditions: $conditions, 
      familyHeartHistory: $familyHeartHistory, 
      familyDiabetesHistory: $familyDiabetesHistory, 
      familyStrokeHistory: $familyStrokeHistory, 

      -- Section 5: Mental --
      stressLevel: $stressLevel, 
      depressionSymptoms: $depressionSymptoms, 
      mood: $mood
    )''';
  }

  AssessmentModel();



}