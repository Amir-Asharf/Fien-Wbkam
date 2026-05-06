class WheelModel {
  List<Prizes>? prizes;
  bool? isWinner;
  bool? isTry;
  bool? canSpin;
  int? orderOfSpin;
  String? prize;
  String? message;

  WheelModel(
      {this.prizes, this.isWinner, this.orderOfSpin, this.prize, this.message});

  WheelModel.fromJson(Map<String, dynamic> json) {
    if (json['prizes'] != null) {
      prizes = <Prizes>[];
      json['prizes'].forEach((v) {
        prizes!.add(Prizes.fromJson(v));
      });
    }
    isWinner = json['isWinner'];
    isTry = json['isTry'];
    canSpin = json['canSpin'];
    
    orderOfSpin = json['orderOfSpin'];
    prize = json['prize'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (prizes != null) {
      data['prizes'] = prizes!.map((v) => v.toJson()).toList();
    }
    data['isWinner'] = isWinner;
    data['orderOfSpin'] = orderOfSpin;
    data['prize'] = prize;
    data['message'] = message;
    return data;
  }
}

class Prizes {
  int? id;
  String? name;

  Prizes({this.id, this.name});

  Prizes.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['id'] = id;
    data['name'] = name;
    return data;
  }
}
