import 'package:flutter_test/flutter_test.dart';
import 'package:gemstore/app.dart';
import 'package:gemstore/injection.dart';

import 'helpers.dart';

void main() {
  testWidgets('shows the Error state when the API is unreachable',
      (tester) async {
    await tester.pumpWidget(GemStoreApp(
      dependencies: AppDependencies.fromRepository(failingRepository()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong'), findsWidgets);
    expect(find.text('No internet connection.'), findsWidgets);
    expect(find.text('Try again'), findsWidgets);
  });
}
