bool validateEmail(String email) {
  // Regular expression for validating email format
  String emailPattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  RegExp regExp = RegExp(emailPattern);

  return regExp.hasMatch(email);
}
