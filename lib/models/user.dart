class User {
  final int id;
  final String name;

  User({
    required this.id,
    required this.name,
  });

  String get initial => name.isNotEmpty ? name[0].toUpperCase() : "?";
}
