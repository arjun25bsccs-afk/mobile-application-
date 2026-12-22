import '../models/negotiation_models.dart';

const List<NegotiationScript> kNegotiationScripts = <NegotiationScript>[
  NegotiationScript(
    id: 'appraisal',
    title: 'Appraisal / increment conversation',
    context: 'Use when asking for a market correction during a performance review.',
    body: 'Thanks for the review. I have taken on [scope / deliverable] this year and delivered [measurable outcome]. '
        'I benchmarked total compensation for [role] in [city] at [experience] years, where the market median is [P50] and the upper quartile is [P75]. '
        'My current package is [current], so I would like to discuss moving my base to [target] to align with the market and my current scope. '
        'I am happy to walk through the impact data and agree on clear milestones for the next review.',
  ),
  NegotiationScript(
    id: 'offer',
    title: 'Counter-offer on a new job',
    context: 'Use after receiving an offer and before signing.',
    body: 'I am excited about the role and the team. Based on anonymized market data for [role] in [city] at [experience] years, '
        'the median total compensation is [P50] and the 75th percentile is [P75]. '
        'Given [my experience / scope / competing offer], I was hoping for a base of [target] with a bonus target of [bonus%] and [equity / sign-on]. '
        'If base flexibility is limited, we could also review a written 6-month compensation check-in. '
        'Could you share what is possible?',
  ),
  NegotiationScript(
    id: 'market-gap',
    title: 'Closing a below-market gap',
    context: 'Use when your pay is below the 25th percentile for your cohort.',
    body: 'I want to stay and grow here, and I have reviewed market compensation for my role and city. '
        'My total compensation is currently below the 25th percentile for comparable professionals, while my responsibilities have expanded to [scope]. '
        'Could we work toward the market median of [P50] — either immediately or over a agreed two-step timeline with a written review date? '
        'I would like to align on the specific outcomes that would trigger each step.',
  ),
];

List<ChecklistItem> buildChecklist() => const <ChecklistItem>[
      ChecklistItem(
        id: 'benchmark',
        title: 'Benchmark your exact cohort',
        description: 'Check P25 / P50 / P75 / P90 for your role, city and experience band.',
        isDone: false,
      ),
      ChecklistItem(
        id: 'impact',
        title: 'Write down 3 measurable wins',
        description: 'Revenue, cost savings, delivery speed, quality or team impact with numbers.',
        isDone: false,
      ),
      ChecklistItem(
        id: 'target',
        title: 'Set a target and a floor',
        description: 'Pick a market-anchored ask (P60–P75) and the minimum acceptable package.',
        isDone: false,
      ),
      ChecklistItem(
        id: 'total-comp',
        title: 'Compare total compensation',
        description: 'Include base, variable bonus, equity, sign-on and review cadence.',
        isDone: false,
      ),
      ChecklistItem(
        id: 'practice',
        title: 'Rehearse your script out loud',
        description: 'Practice the opening, your evidence, and how you respond to a "no" or "not now".',
        isDone: false,
      ),
      ChecklistItem(
        id: 'follow-up',
        title: 'Confirm next steps in writing',
        description: 'If deferred, get a specific review date and written criteria for the increase.',
        isDone: false,
      ),
    ];
