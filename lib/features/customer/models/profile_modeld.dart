class ProfileModel {
  String? email;
  String? firstName;
  String? lastName;
  String? fullName;
  String? userName;
  String? phoneNumber;
  String? profilePhoto;

  ProfileModel(
      {this.email,
      this.firstName,
      this.lastName,
      this.fullName,
      this.userName,
      this.profilePhoto});

  ProfileModel.fromJson(Map<String, dynamic> json) {
    email = json['email'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    fullName = json['fullName'];
    userName = json['userName'];
    phoneNumber = json['phoneNumber'];

    // Fix profile photo URL if it uses localhost
    String? photoUrl =
        json['profilePhoto'] ?? json['profilePicture'] ?? json['ProfilePhoto'];
    if (photoUrl != null && photoUrl.isNotEmpty) {
      profilePhoto = _fixImageUrl(photoUrl);
    }
  }

  /// Fixes image URLs that use localhost to use the correct API base URL
  static String _fixImageUrl(String url) {
    if (url.contains('localhost:7151')) {
      return url.replaceAll(
        RegExp(r'https?://localhost:7151'),
        'http://fenwbkam.runasp.net',
      );
    }
    return url;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['email'] = email;
    data['firstName'] = firstName;
    data['lastName'] = lastName;
    data['fullName'] = fullName;
    data['userName'] = userName;
    data['profilePhoto'] = profilePhoto;
    return data;
  }
}
