import 'category.dart';

List<Category> defaultCategories() {
  return [
    Category(id: 'groceries', name: 'Groceries', iconName: 'groceries'),
    Category(
      id: 'entertainment',
      name: 'Entertainment',
      iconName: 'entertainment',
    ),
    Category(id: 'transport', name: 'Transport', iconName: 'transport'),
    Category(id: 'rent', name: 'Rent', iconName: 'rent'),
    Category(id: 'shopping', name: 'Shopping', iconName: 'shopping'),
    Category(id: 'gas', name: 'Gas', iconName: 'gas'),
    Category(id: 'bills', name: 'Bills', iconName: 'bills'),
  ];
}
