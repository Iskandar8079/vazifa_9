import 'dart:isolate';
import 'dart:math';
import 'package:flutter/material.dart';

class SortScreen extends StatefulWidget {
  const SortScreen({super.key});

  @override
  State<SortScreen> createState() => _SortScreenState();
}

class _SortScreenState extends State<SortScreen> {
  String result = "";

  Future<void> _sortNumbers(int count) async {
    final receivePort = ReceivePort();
    final stopwatch = Stopwatch()..start();
    await Isolate.spawn(_isolateEntry, [count, receivePort.sendPort]);
    final data = await receivePort.first as List;
    stopwatch.stop();
    setState(() {
      result =
          "Saralash vaqti: ${(stopwatch.elapsedMilliseconds / 1000).toStringAsFixed(2)} sekund\nDastlabki 10 son: $data";
    });
  }

  static void _isolateEntry(List args) {
    int count = args[0];
    SendPort sendPort = args[1];
    final rand = Random();
    List<int> numbers =
        List.generate(count, (_) => rand.nextInt(1000000));
    numbers.sort();
    sendPort.send(numbers.take(10).toList());
  }

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();
    return Scaffold(
      appBar: AppBar(title: const Text("Katta Sonlarni Saralash")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: "Nechta son yaratilsin?"),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
              onPressed: () {
                final count = int.tryParse(controller.text) ?? 0;
                if (count > 0) {
                  _sortNumbers(count);
                }
              },
              child: const Text("Saralash")),
          const SizedBox(height: 20),
          Text(result),
        ]),
      ),
    );
  }
}
