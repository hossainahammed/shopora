import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shopora/app.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('Home screen renders Shopora branding, search bar, and categories',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ShoporaApp());
    await tester.pumpAndSettle();

    expect(find.text('Shopora'), findsOneWidget);
    expect(find.text('Search products...'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Essence Mascara Lash Princess'), findsOneWidget);
  });
}
