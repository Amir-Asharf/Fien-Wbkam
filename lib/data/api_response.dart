class ApiResponse {
  int? statusCode;
  String? status;
  String? message;
  dynamic body;
  dynamic meta;
  dynamic categories;

  ApiResponse(
      {this.statusCode,
      this.status,
      this.body,
      this.message,
      this.meta,
      this.categories});
}
