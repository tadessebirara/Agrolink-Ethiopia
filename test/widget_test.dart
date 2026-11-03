import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile_app/app.dart';

void main() {
  testWidgets('AgroLink app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const AgroLinkApp());
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
