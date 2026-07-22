import '../model/user.dart';

/// Mirrors `packages/shared/src/horizons.ts` for offline Results display.
class HorizonMath {
  static const _riskBase = {
    'low': 12.0,
    'medium': 32.0,
    'moderate': 32.0,
    'high': 58.0,
    'emergency': 82.0,
    'critical': 82.0,
  };

  static int _clamp(num n, [int min = 1, int max = 99]) {
    final r = n.round();
    if (r < min) return min;
    if (r > max) return max;
    return r;
  }

  static String _toRisk(int p) {
    if (p >= 75) return 'emergency';
    if (p >= 55) return 'high';
    if (p >= 30) return 'medium';
    return 'low';
  }

  static HorizonForecast _forecast(num probability) {
    final p = _clamp(probability);
    return HorizonForecast(probability: p, riskLevel: _toRisk(p));
  }

  static HorizonPredictions build({
    required String riskKey,
    required int painLevel,
    required List<String> symptoms,
    double confidence = 0.85,
  }) {
    final highSignals = symptoms
        .where((s) =>
            s == 'fever' ||
            s == 'open_wound' ||
            s == 'redness' ||
            s == 'swelling')
        .length;

    final base = _riskBase[riskKey] ?? 12.0;
    final adj = painLevel * 1.2 + highSignals * 4;
    final confBoost = (confidence - 0.75) * 20;

    return HorizonPredictions(
      h24: _forecast(base * 0.75 + adj * 0.35 + confBoost * 0.2),
      h48: _forecast(base * 0.95 + adj * 0.55 + confBoost * 0.35),
      d7: _forecast(base * 1.15 + adj * 0.85 + confBoost * 0.5 + 6),
    );
  }
}
