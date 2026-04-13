class CompletionStatusModel {
  final bool libraryFilled;
  final bool hallFilled;
  final bool planFilled;

  CompletionStatusModel({
    required this.libraryFilled,
    required this.hallFilled,
    required this.planFilled,
  });

  factory CompletionStatusModel.fromJson(Map<String, dynamic> json) {
    return CompletionStatusModel(
      libraryFilled: json['library_filled'] ?? false,
      hallFilled: json['hall_filled'] ?? false,
      planFilled: json['plan_filled'] ?? false,
    );
  }
}
