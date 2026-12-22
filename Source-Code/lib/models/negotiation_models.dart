import 'market_stats.dart';

class NegotiationTip {
  const NegotiationTip({
    required this.title,
    required this.body,
    required this.tag,
  });

  final String title;
  final String body;
  final String tag;
}

class NegotiationScript {
  const NegotiationScript({
    required this.id,
    required this.title,
    required this.context,
    required this.body,
  });

  final String id;
  final String title;
  final String context;
  final String body;
}

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.title,
    required this.description,
    required this.isDone,
  });

  final String id;
  final String title;
  final String description;
  final bool isDone;

  ChecklistItem copyWith({bool? isDone}) => ChecklistItem(
        id: id,
        title: title,
        description: description,
        isDone: isDone ?? this.isDone,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'isDone': isDone,
      };
}

/// Label + value pair used by the trend and comparison charts.
class ChartDatum {
  const ChartDatum(this.label, this.value);

  final String label;
  final double value;
}

List<NegotiationTip> tipsForBand(StandingBand band) {
  switch (band) {
    case StandingBand.belowP25:
      return const <NegotiationTip>[
        NegotiationTip(
          tag: 'Market gap',
          title: 'Anchor on the median, not your current pay',
          body: 'Your total compensation sits in the bottom quartile for this role, city and experience band. Ask for a market-median adjustment first, then discuss a staged path to P75 tied to measurable deliverables.',
        ),
        NegotiationTip(
          tag: 'Leverage',
          title: 'Bring comparable role evidence',
          body: 'Cite 3–4 anonymized market ranges for the same role band and seniority. Separate base, bonus and equity so the employer can adjust levers that fit their budget.',
        ),
        NegotiationTip(
          tag: 'Timeline',
          title: 'Request a written review date',
          body: 'If budget is constrained today, agree on a specific review month and written criteria for the adjustment rather than an open-ended promise.',
        ),
      ];
    case StandingBand.p25ToP50:
      return const <NegotiationTip>[
        NegotiationTip(
          tag: 'Close the gap',
          title: 'Aim for the P50–P75 band',
          body: 'You are below the market median. Use your impact metrics to request a correction toward the median before discussing any stretch target above it.',
        ),
        NegotiationTip(
          tag: 'Total rewards',
          title: 'Explore bonus and equity levers',
          body: 'When base salary is capped, a higher variable bonus, sign-on, or annual equity grant can close part of the gap without exhausting the base budget.',
        ),
        NegotiationTip(
          tag: 'Framing',
          title: 'Tie the ask to scope, not tenure',
          body: 'Show how your current responsibilities and outcomes match the next experience band; market ranges move with scope as well as years.',
        ),
      ];
    case StandingBand.p50ToP75:
      return const <NegotiationTip>[
        NegotiationTip(
          tag: 'Strong position',
          title: 'Negotiate toward P75 with evidence',
          body: 'You are already above the median. A well-documented case for scope growth or exceptional delivery supports an ask toward the upper quartile.',
        ),
        NegotiationTip(
          tag: 'Offer stage',
          title: 'Negotiate the full package',
          body: 'Compare base, bonus target, equity, and review cadence against P75. A single strong counter-anchored on total compensation usually lands better than several small asks.',
        ),
        NegotiationTip(
          tag: 'Appraisal',
          title: 'Protect your compounding',
          body: 'Ask for the adjustment to be reflected in base salary rather than a one-time bonus so future increments and offers build from the higher number.',
        ),
      ];
    case StandingBand.aboveP75:
      return const <NegotiationTip>[
        NegotiationTip(
          tag: 'Top quartile',
          title: 'Defend premium pay with outcomes',
          body: 'You are in the top quartile. Lead with business impact, leadership scope and retention risk; anchor on P75–P90 rather than the overall median.',
        ),
        NegotiationTip(
          tag: 'Equity & growth',
          title: 'Trade cash for upside carefully',
          body: 'At senior pay levels, equity refreshers, title scope and learning budget can matter more than a small base increase. Price any equity using realistic vesting and dilution assumptions.',
        ),
        NegotiationTip(
          tag: 'Next move',
          title: 'Compare total-comp bands, not titles',
          body: 'When evaluating offers, benchmark the whole package against the target role band and city; a title step with lower total compensation can set back future raises.',
        ),
      ];
  }
}
