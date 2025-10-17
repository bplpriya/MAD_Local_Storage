import 'package:flutter/material.dart';
import 'database_helper.dart';

final dbHelper = DatabaseHelper();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dbHelper.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SQFlite Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MyHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController idController = TextEditingController();

  void _insert() async {
    Map<String, dynamic> row = {
      DatabaseHelper.columnName: 'Bob',
      DatabaseHelper.columnAge: 23
    };
    final id = await dbHelper.insert(row);
    debugPrint('Inserted row id: $id');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Inserted row id: $id')),
    );
  }

  void _query() async {
    final allRows = await dbHelper.queryAllRows();
    debugPrint('Query all rows:');
    for (final row in allRows) {
      debugPrint(row.toString());
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Queried ${allRows.length} rows')),
    );
  }

  void _update() async {
    Map<String, dynamic> row = {
      DatabaseHelper.columnId: 1,
      DatabaseHelper.columnName: 'Mary',
      DatabaseHelper.columnAge: 32
    };
    final rowsAffected = await dbHelper.update(row);
    debugPrint('Updated $rowsAffected row(s)');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Updated $rowsAffected row(s)')),
    );
  }

  void _delete() async {
    final id = await dbHelper.queryRowCount();
    final rowsDeleted = await dbHelper.delete(id);
    debugPrint('Deleted row $id');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted $rowsDeleted row(s): row $id')),
    );
  }

  // ✅ New function: Query by ID
  void _queryById() async {
    final id = int.tryParse(idController.text);
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid ID')),
      );
      return;
    }

    final row = await dbHelper.queryById(id);
    if (row != null) {
      debugPrint('Found row: $row');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Found row: $row')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No record found with ID $id')),
      );
    }
  }

  // ✅ New function: Delete All
  void _deleteAll() async {
    final deletedCount = await dbHelper.deleteAll();
    debugPrint('Deleted $deletedCount rows');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted $deletedCount rows')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SQLite Example')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: idController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Enter ID (for query/delete)',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _insert, child: const Text('Insert')),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _query, child: const Text('Query All')),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _update, child: const Text('Update')),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _delete, child: const Text('Delete Last')),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _queryById, child: const Text('Query by ID')),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _deleteAll,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              child: const Text('Delete All Records'),
            ),
          ],
        ),
      ),
    );
  }
}
