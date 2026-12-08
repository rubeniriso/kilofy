import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gym_app/l10n/app_strings.dart';
import 'package:gym_app/providers.dart';

/// Months reachable before and after the current one.
const _monthsBack = 120;
const _monthsAhead = 24;

/// One month at a time, starting on the current month. Swipe up or down, or
/// use the arrows, to move between months.
class MonthPager extends ConsumerStatefulWidget {
  const MonthPager({super.key, required this.monthBuilder, this.height});

  final Widget Function(BuildContext context, DateTime month) monthBuilder;

  /// Height of the month pages. Null fills the space the parent gives.
  final double? height;

  @override
  ConsumerState<MonthPager> createState() => _MonthPagerState();
}

class _MonthPagerState extends ConsumerState<MonthPager> {
  final _pages = PageController(initialPage: _monthsBack);
  late final DateTime _thisMonth;
  int _page = _monthsBack;

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)();
    _thisMonth = DateTime(now.year, now.month);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  DateTime _monthAt(int page) =>
      DateTime(_thisMonth.year, _thisMonth.month + page - _monthsBack);

  void _goTo(int page) {
    _pages.animateToPage(
      page,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final pages = PageView.builder(
      key: const Key('calendar-months'),
      controller: _pages,
      scrollDirection: Axis.vertical,
      itemCount: _monthsBack + _monthsAhead + 1,
      onPageChanged: (page) => setState(() => _page = page),
      itemBuilder: (context, page) =>
          widget.monthBuilder(context, _monthAt(page)),
    );
    final height = widget.height;
    return Column(
      mainAxisSize: height == null ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              key: const Key('calendar-previous-month'),
              tooltip: s.text('Previous month'),
              onPressed: _page > 0 ? () => _goTo(_page - 1) : null,
              icon: const Icon(Icons.keyboard_arrow_up),
            ),
            Expanded(
              child: Text(
                s.monthYear(_monthAt(_page)),
                key: const Key('calendar-month'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (_page != _monthsBack)
              TextButton(
                key: const Key('calendar-today'),
                onPressed: () => _goTo(_monthsBack),
                child: Text(s.text('Today')),
              ),
            IconButton(
              key: const Key('calendar-next-month'),
              tooltip: s.text('Next month'),
              onPressed: _page < _monthsBack + _monthsAhead
                  ? () => _goTo(_page + 1)
                  : null,
              icon: const Icon(Icons.keyboard_arrow_down),
            ),
          ],
        ),
        if (height == null)
          Expanded(child: pages)
        else
          SizedBox(height: height, child: pages),
      ],
    );
  }
}

/// Splits whole weeks into rows of seven.
List<List<T>> weeksOf<T>(List<T> days) => [
  for (var index = 0; index < days.length; index += 7)
    days.sublist(index, index + 7 > days.length ? days.length : index + 7),
];
