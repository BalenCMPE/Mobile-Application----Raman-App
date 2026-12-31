import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../models/city.dart';
import '../utils/format.dart';
import '../utils/qibla.dart';

// Android gives magnetic north. In Kurdistan true north is about 6° less east.
const double _declination = 6;

// A compass with an arrow that points to the qibla.
class QiblaScreen extends StatelessWidget {
  final City city;

  const QiblaScreen({super.key, required this.city});

  // The heading from true north, or null when the phone cannot tell.
  double? _trueHeading(double? heading) {
    if (heading == null) return null;
    if (defaultTargetPlatform == TargetPlatform.android) {
      return heading + _declination;
    }
    // iPhone already uses true north, and gives -1 without location access.
    return heading < 0 ? null : heading;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final qibla = qiblaBearing(city.latitude, city.longitude);
    return StreamBuilder<CompassEvent>(
      stream: FlutterCompass.events,
      builder: (context, snapshot) {
        final heading = _trueHeading(snapshot.data?.heading);
        // How far to turn, from -180 to 180.
        final turn = heading == null
            ? null
            : (qibla - heading + 540) % 360 - 180;
        final facing = turn != null && turn.abs() < 3;
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  'قیبلە لە ${city.name}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  kurdishDigits('${qibla.round()}° لە باکوورەوە'),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                if (turn == null)
                  const Text(
                    'قیبلەنما ئامادە نییە.',
                    textAlign: TextAlign.center,
                  )
                else ...[
                  Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: scheme.primaryContainer,
                      border: facing
                          ? Border.all(color: scheme.primary, width: 10)
                          : null,
                    ),
                    child: Transform.rotate(
                      angle: turn * (3.14159265 / 180),
                      child: Icon(
                        Icons.navigation,
                        size: 120,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    facing
                        ? 'ڕووت لە قیبلەیە'
                        : 'مۆبایلەکە بە تەختی ڕابگرە و بسووڕێ',
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
