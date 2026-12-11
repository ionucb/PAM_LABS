import 'package:flutter_test/flutter_test.dart';
import 'package:gemstore/app.dart';

import 'helpers.dart';

void main() {
  testWidgets('shows the Error state when data cannot be loaded',
      (tester) async {
    await tester.pumpWidget(GemStoreApp(repository: FailingStoreRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong'), findsWidgets);
    expect(find.text('Try again'), findsWidgets);
  });
}
