/// Supersets and circuits: exercises next to each other with the same
/// group are done in rounds, one set of each, with no rest between them.
library;

/// A letter for each group, in workout order: A, B, C…
Map<int, String> groupLetters(List<int?> groupIds) {
  final letters = <int, String>{};
  for (final group in groupIds) {
    if (group != null && !letters.containsKey(group)) {
      letters[group] = String.fromCharCode(65 + letters.length % 26);
    }
  }
  return letters;
}

/// One set in the order the workout is done.
typedef SetSlot = ({
  int exercise,
  int set,

  /// 1-based round, and how many the group has. 1 of 1 outside a group.
  int round,
  int rounds,

  /// The last set of its round: the group rests after it.
  bool endsRound,
});

/// The sets of each exercise, in the order they are done. Exercises outside
/// a group go set by set. A group alternates A1, A2, A1, A2…; when its
/// members have different set counts, the ones with sets left keep going.
List<SetSlot> interleavedSets(List<int?> groupIds, List<int> setCounts) {
  assert(groupIds.length == setCounts.length);
  final slots = <SetSlot>[];
  var start = 0;
  while (start < groupIds.length) {
    final group = groupIds[start];
    var end = start + 1;
    if (group != null) {
      while (end < groupIds.length && groupIds[end] == group) {
        end++;
      }
    }
    if (end - start == 1) {
      for (var set = 0; set < setCounts[start]; set++) {
        slots.add((
          exercise: start,
          set: set,
          round: 1,
          rounds: 1,
          endsRound: true,
        ));
      }
    } else {
      var rounds = 0;
      for (var i = start; i < end; i++) {
        if (setCounts[i] > rounds) {
          rounds = setCounts[i];
        }
      }
      for (var round = 0; round < rounds; round++) {
        final members = [
          for (var i = start; i < end; i++)
            if (round < setCounts[i]) i,
        ];
        for (var k = 0; k < members.length; k++) {
          slots.add((
            exercise: members[k],
            set: round,
            round: round + 1,
            rounds: rounds,
            endsRound: k == members.length - 1,
          ));
        }
      }
    }
    start = end;
  }
  return slots;
}
