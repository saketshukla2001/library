class StateModel {
  final int id;
  final String name;
  final String status;

  StateModel({
    required this.id,
    required this.name,
    required this.status,
  });

  factory StateModel.fromJson(Map<String, dynamic> json) {
    return StateModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }
}


class CityModel {
  final int id;
  final int stateId;
  final String name;
  final String status;
  final String? stateName;

  CityModel({
    required this.id,
    required this.stateId,
    required this.name,
    required this.status,
    this.stateName,
  });

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      stateId: int.tryParse(json['state_id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      stateName: json['state'] != null ? json['state']['name'] : null,
    );
  }
}
