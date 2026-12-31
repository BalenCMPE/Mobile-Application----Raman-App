import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/zhikr.dart';
import '../services/app_storage.dart';
import '../utils/format.dart';
import '../widgets/zhikr_text.dart';

// The tasbih: tap the circle to count.
class CounterScreen extends StatefulWidget {
  final int index;
  final Zhikr zhikr;

  const CounterScreen({super.key, required this.index, required this.zhikr});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  int _count = 0;

  bool get _finished => _count >= widget.zhikr.repeat;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final count = await AppStorage().loadCount(widget.index);
    // If the user tapped before loading finished, keep their taps.
    if (mounted && _count == 0) setState(() => _count = count);
  }

  void _add() {
    if (_finished) return;
    _setCount(_count + 1);
    // The phone vibrates a little, and more on the last one.
    if (_finished) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  void _setCount(int count) {
    setState(() => _count = count);
    AppStorage().saveCount(widget.index, count);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('تەسبیح')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              ZhikrText(widget.zhikr.text, size: 28, align: TextAlign.center),
              const SizedBox(height: 32),
              SizedBox.square(
                dimension: 220,
                child: Material(
                  color: scheme.primaryContainer,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: const Key('tasbih'),
                    onTap: _add,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: _count / widget.zhikr.repeat,
                          strokeWidth: 10,
                        ),
                        Center(
                          child: _finished
                              ? Icon(
                                  Icons.check,
                                  size: 80,
                                  color: scheme.primary,
                                )
                              : Text(
                                  kurdishDigits(_count),
                                  style: const TextStyle(fontSize: 72),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                kurdishDigits('$_count / ${widget.zhikr.repeat}'),
                textDirection: TextDirection.ltr,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => _setCount(0),
                icon: const Icon(Icons.refresh),
                label: const Text('سفرکردنەوە'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
