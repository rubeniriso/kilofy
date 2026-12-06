/// Which sound a rest alert plays.
enum RestAlertKind {
  /// Short heads-up a few seconds before the rest ends.
  warning,

  /// The rest is over.
  end,
}

class RestAlertTime {
  const RestAlertTime(this.kind, this.at);

  final RestAlertKind kind;
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      other is RestAlertTime && other.kind == kind && other.at == at;

  @override
  int get hashCode => Object.hash(kind, at);

  @override
  String toString() => 'RestAlertTime($kind, $at)';
}

/// The alerts to schedule for a rest that ends at [endsAt].
///
/// The warning only goes out when it is still in the future, so a rest that
/// was cut below [warning] only gets the end alert. A rest that is already
/// over gets none.
List<RestAlertTime> restAlertSchedule({
  required DateTime endsAt,
  required DateTime now,
  Duration warning = const Duration(seconds: 5),
}) {
  if (!endsAt.isAfter(now)) {
    return const [];
  }
  final warnAt = endsAt.subtract(warning);
  return [
    if (warnAt.isAfter(now)) RestAlertTime(RestAlertKind.warning, warnAt),
    RestAlertTime(RestAlertKind.end, endsAt),
  ];
}
