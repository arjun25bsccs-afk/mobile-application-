/// Standing band relative to market percentiles.
enum StandingBand {
  belowP25,
  p25ToP50,
  p50ToP75,
  aboveP75;

  String get label {
    switch (this) {
      case StandingBand.belowP25:
        return 'Below market';
      case StandingBand.p25ToP50:
        return 'Below median';
      case StandingBand.p50ToP75:
        return 'Above median';
      case StandingBand.aboveP75:
        return 'Top quartile';
    }
  }

  String get shortLabel {
    switch (this) {
      case StandingBand.belowP25:
        return 'Bottom 25%';
      case StandingBand.p25ToP50:
        return '25th–50th';
      case StandingBand.p50ToP75:
        return '50th–75th';
      case StandingBand.aboveP75:
        return 'Top 25%';
    }
  }
}

/// Percentile distribution plus the user's relative standing.
class MarketStats {
  const MarketStats({
    required this.sampleSize,
    required this.min,
    required this.p25,
    required this.median,
    required this.p75,
    required this.p90,
    required this.max,
    required this.userCompensation,
    required this.userPercentile,
    required this.deltaFromMedian,
    required this.deltaPercent,
  });

  final int sampleSize;
  final double min;
  final double p25;
  final double median;
  final double p75;
  final double p90;
  final double max;
  final double userCompensation;
  final double userPercentile;
  final double deltaFromMedian;
  final double deltaPercent;

  StandingBand get standingBand {
    if (userPercentile < 25) return StandingBand.belowP25;
    if (userPercentile < 50) return StandingBand.p25ToP50;
    if (userPercentile < 75) return StandingBand.p50ToP75;
    return StandingBand.aboveP75;
  }

  double get spread => max - min;
}
