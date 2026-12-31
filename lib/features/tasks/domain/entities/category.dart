class Category {
  const Category({
    required this.id,
    required this.name,
    required this.colorArgb,
    required this.iconName,
    this.isArchived = false,
  });

  final String id;
  final String name;
  final int colorArgb;
  final String iconName;
  final bool isArchived;
}
