import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_toolkit_example/main.dart';

void main() {
  testWidgets('renders Islamic Toolkit example tabs and switches language', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const IslamicToolkitExampleApp());

    expect(find.text('Islamic Toolkit'), findsOneWidget);
    expect(find.text('Prayer Times'), findsOneWidget);
    expect(find.text('Qibla'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Fajr'), findsWidgets);

    // Open language menu and switch to Bangla
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('বাংলা (Bangla)'));
    await tester.pumpAndSettle();

    expect(find.text('নামাজ'), findsOneWidget);
    expect(find.text('কিবলা'), findsOneWidget);
    expect(find.text('মাসিক সূচি'), findsOneWidget);
  });
}
