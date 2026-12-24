import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/location.dart';
import 'models/item.dart';
import 'models/count_line.dart';
import 'models/count_session.dart';
import 'screens/location_picker_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(LocationAdapter());
  Hive.registerAdapter(ItemAdapter());
  Hive.registerAdapter(CountLineAdapter());
  Hive.registerAdapter(CountSessionAdapter());
  await Hive.openBox<Location>('locations');
  await Hive.openBox<Item>('items');
  await Hive.openBox<CountSession>('sessions');
  await Hive.openBox<CountLine>('count_lines');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Indus Weaves Stock Count',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const LocationPickerScreen(),
    );
  }
}