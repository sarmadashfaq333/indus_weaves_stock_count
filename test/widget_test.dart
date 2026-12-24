import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:indus_weaves_stock_count/models/item.dart';
import 'package:indus_weaves_stock_count/screens/count_entry_form.dart';

void main() {
  setUpAll(() async {
    Hive.init('./test_hive');
    Hive.registerAdapter(ItemAdapter());
    await Hive.openBox<Item>('items');
  });

  testWidgets('CountEntryForm shows validation errors on empty submit',
          (WidgetTester tester) async {
        await tester.pumpWidget(
          const MaterialApp(home: CountEntryForm(sessionId: 'TEST-SESSION')),
        );

        await tester.tap(find.text('Save Line'));
        await tester.pump();

        expect(find.text('Please select an item'), findsOneWidget);
        expect(find.text('Please enter quantity'), findsOneWidget);
      });
}