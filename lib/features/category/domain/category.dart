enum CategoryType { expenses, income }

typedef CategoryDetails = ({String name, String iconKey, String colorKey});

class Category {
  const Category({
    required this.id,
    required this.type,
    required this.name,
    required this.iconKey,
    required this.colorKey,
  });

  final String id;
  final CategoryType type;
  final String name;
  final String iconKey;
  final String colorKey;
}
