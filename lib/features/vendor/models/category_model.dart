class CategoryModel {
  int? id;
  String? categoryName;
  String? image;
  String? description;

  CategoryModel({this.id, this.categoryName, this.image, this.description});

  CategoryModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryName = json['categoryName'];
    image = json['imageUrl'];
    description = json['description'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['categoryName'] = categoryName;
    data['imageUrl'] = image;
    data['description'] = description;
    return data;
  }
}
