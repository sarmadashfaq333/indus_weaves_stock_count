import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:indus_weaves_stock_count/models/item.dart';
import 'package:indus_weaves_stock_count/models/count_line.dart';
import 'package:indus_weaves_stock_count/models/count_session.dart';
import 'package:indus_weaves_stock_count/screens/count_entry_form.dart';

void main() {
  setUpAll(() async {
    Hive.init('./test_hive_run');
    Hive.registerAdapter(ItemAdapter());
    Hive.registerAdapter(CountLineAdapter());
    Hive.registerAdapter(CountSessionAdapter());
    await Hive.openBox<Item>('items');
    await Hive.openBox<CountLine>('count_lines');
  });

  tearDownAll(() async {
    await Hive.close();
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

  testWidgets('CountEntryForm saves a valid line to Hive',
          (WidgetTester tester) async {
        final itemBox = Hive.box<Item>('items');
        await itemBox.add(
          Item(id: 'ITEM-1', sku: 'SKU-1000', name: 'Cotton Yarn 30s', unit: 'kg'),
        );

        await tester.pumpWidget(
          const MaterialApp(home: CountEntryForm(sessionId: 'TEST-SESSION')),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cotton Yarn 30s (kg)').last);
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextFormField), '10');
        await tester.tap(find.text('Save Line'));
        await tester.pumpAndSettle();

        final lineBox = Hive.box<CountLine>('count_lines');
        expect(lineBox.length, greaterThan(0));
        expect(lineBox.values.first.countedQty, 10);
      });
}