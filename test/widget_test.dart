import 'package:daily_expense_track/main.dart';
import 'package:daily_expense_track/services/local_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App opens to the login screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await LocalStorageService.instance.init();

    await tester.pumpWidget(const DailyExpenseTrackApp());

    expect(find.text('Daily Expense Track'), findsOneWidget);
    expect(find.text('Login'), findsWidgets);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });
}
