class RepositoryModel {
  int statusCode;
  bool success;
  dynamic data;
  dynamic meta;
  String? message;
  PaginationModel? paginationModel;

  RepositoryModel(
      {required this.statusCode,
      required this.success,
      this.data,
      this.message,
      this.meta,
      this.paginationModel});
}

class PaginationModel {
  int currentPage = 1;
  int lastPage = 1;

  PaginationModel({required this.currentPage, required this.lastPage});

  PaginationModel.fromJson(Map<String, dynamic> json) {
    currentPage = json['current_page'];
    lastPage = json['last_page'];
  }
}
