import 'package:expences_tracker/src/app/app.dart';
import 'package:expences_tracker/src/bootstrap.dart';

Future<void> main() async {
  await bootstrap(() => const ExpenseTrackerApp());
}
