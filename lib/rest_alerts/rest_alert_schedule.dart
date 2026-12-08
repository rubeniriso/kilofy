/// Which sound a rest alert plays.
enum RestAlertKind {
  /// Short heads-up a few seconds before the rest ends.
  warning,

  /// The rest is over.
  end,
}

/// Heads-ups the lifter can pick, in seconds before the end of the rest.
const restWarningChoices = [60, 30, 15, 10, 5];

class RestAlertTime {
  const RestAlertTime(this.kind, this.at, {this.secondsLeft = 0});

  final RestAlertKind kind;
  final DateTime at;

  /// Seconds left in the rest when a warning goes off. Zero at the end.
  final int secondsLeft;

  @override
  bool operator ==(Object other) =>
      other is RestAlertTime &&
      other.kind == kind &&
      other.at == at &&
      other.secondsLeft == secondsLeft;

  @override
  int get hashCode => Object.hash(kind, at, secondsLeft);

  @override
  String toString() => 'RestAlertTime($kind, $at, $secondsLeft)';
}

/// The alerts to schedule for a rest that ends at [endsAt].
///
/// There is one warning for each of [warnings], in seconds before the end,
/// earliest first. A warning only goes out when it is still in the future,
/// so a rest that was cut short skips the ones already past. A rest that is
/// already over gets none.
List<RestAlertTime> restAlertSchedule({
  required DateTime endsAt,
  required DateTime now,
  Iterable<int> warnings = const [5],
}) {
  if (!endsAt.isAfter(now)) {
    return const [];
  }
  final seconds = {...warnings.where((value) => value > 0)}.toList()
    ..sort((a, b) => b.compareTo(a));
  return [
    for (final left in seconds)
      if (endsAt.subtract(Duration(seconds: left)).isAfter(now))
        RestAlertTime(
          RestAlertKind.warning,
          endsAt.subtract(Duration(seconds: left)),
          secondsLeft: left,
        ),
    RestAlertTime(RestAlertKind.end, endsAt),
  ];
}
