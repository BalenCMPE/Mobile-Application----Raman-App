import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/tasbih_record.dart';
import '../services/app_storage.dart';
import '../utils/format.dart';
import '../widgets/zhikr_text.dart';
import 'tasbihat_history_screen.dart';

const List<String> _words = [
  'سُبْحَانَ اللهِ',
  'الْحَمْدُ لِلَّهِ',
  'اللهُ أَكْبَرُ',
  'لَا إِلَهَ إِلَّا اللهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
  'لَا إِلَهَ إِلَّا اللهُ',
  'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللهِ',
];

// null means there is no end.
const List<int?> _targets = [33, 99, 100, null];

// A free tasbih: choose the words and the target, then tap to count.
class TasbihatScreen extends StatefulWidget {
  const TasbihatScreen({super.key});

  @override
  State<TasbihatScreen> createState() => _TasbihatScreenState();
}

class _TasbihatScreenState extends State<TasbihatScreen> {
  int _word = 0;
  int? _target = 33;
  int _count = 0;

  bool get _finished => _target != null && _count >= _target!;

  // Kept apart from the counts of the after-prayer zhikrs.
  int get _key => 100 + _word;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final word = _word;
    final count = await AppStorage().loadCount(_key);
    // If the user tapped or changed the words, keep what they see.
    if (mounted && word == _word && _count == 0) {
      setState(() => _count = count);
    }
  }

  void _setCount(int count) {
    setState(() => _count = count);
    AppStorage().saveCount(_key, count);
  }

  void _add() {
    if (_finished) return;
    _setCount(_count + 1);
    if (_finished) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    await AppStorage().addRecord(
      TasbihRecord(text: _words[_word], count: _count, time: DateTime.now()),
    );
    messenger.showSnackBar(const SnackBar(content: Text('پاشەکەوت کرا')));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('تەزبیحات'),
        actions: [
          IconButton(
            tooltip: 'پاشەکەوتکراوەکان',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => const TasbihatHistoryScreen(),
              ),
            ),
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Text('کام زیکر دەڵێیت؟'),
              DropdownButton<int>(
                value: _word,
                isExpanded: true,
                itemHeight: null,
                items: [
                  for (var i = 0; i < _words.length; i++)
                    DropdownMenuItem(
                      value: i,
                      child: ZhikrText(_words[i], size: 20),
                    ),
                ],
                onChanged: (word) {
                  setState(() {
                    _word = word!;
                    _count = 0;
                  });
                  _load();
                },
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final target in _targets)
                    ChoiceChip(
                      label: Text(kurdishDigits(target ?? '∞')),
                      selected: target == _target,
                      onSelected: (_) => setState(() => _target = target),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox.square(
                dimension: 220,
                child: Material(
                  color: scheme.primaryContainer,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _add,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: _target == null ? 0 : _count / _target!,
                          strokeWidth: 10,
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              kurdishDigits(_count),
                              style: const TextStyle(fontSize: 64),
                            ),
                            Text(
                              kurdishDigits('ئامانج: ${_target ?? '∞'}'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _setCount(0),
                    icon: const Icon(Icons.refresh),
                    label: const Text('سڕینەوە'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _count == 0 ? null : () => _setCount(_count - 1),
                    icon: const Icon(Icons.undo),
                    label: Text(kurdishDigits('-1')),
                  ),
                  FilledButton.icon(
                    onPressed: _count == 0 ? null : _save,
                    icon: const Icon(Icons.save),
                    label: const Text('پاشەکەوتکردن'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}