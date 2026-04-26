class ApiSession {
  String? userId;

  bool get isLoggedIn => userId != null && userId!.isNotEmpty;

  void clear() {
    userId = null;
  }
}
