// models/monthly_wrapped_data.dart

/// El backend pot retornar números com a String (p. ex. SUM -> DECIMAL),
/// així que ho llegim de forma tolerant.
num _num(dynamic v) => v is num ? v : num.parse(v.toString());

List<T> _list<T>(dynamic raw, T Function(Map<String, dynamic>) parse) =>
    (raw as List? ?? const [])
        .map((e) => parse(e as Map<String, dynamic>))
        .toList();

class MonthlyPeriod {
  final int year;
  final int month; // 1-12
  final int daysInMonth;
  final String start;
  final String end;

  const MonthlyPeriod({
    required this.year,
    required this.month,
    required this.daysInMonth,
    required this.start,
    required this.end,
  });

  static const _monthNames = [
    'gener',
    'febrer',
    'març',
    'abril',
    'maig',
    'juny',
    'juliol',
    'agost',
    'setembre',
    'octubre',
    'novembre',
    'desembre',
  ];

  String get monthName => _monthNames[month - 1];

  /// "de novembre" / "d'abril" (amb elisió davant de vocal)
  String get deMonth =>
      'aeiou'.contains(monthName[0]) ? "d'$monthName" : 'de $monthName';

  static String nameOf(int month) => _monthNames[month - 1];

  factory MonthlyPeriod.fromJson(Map<String, dynamic> json) => MonthlyPeriod(
        year: _num(json['year']).toInt(),
        month: _num(json['month']).toInt(),
        daysInMonth: _num(json['daysInMonth']).toInt(),
        start: json['start'] as String,
        end: json['end'] as String,
      );
}

class DayCount {
  final String date; // 'YYYY-MM-DD'
  final int count;
  const DayCount({required this.date, required this.count});

  /// Número del dia dins del mes (1-31)
  int get dayOfMonth => int.parse(date.substring(8, 10));

  factory DayCount.fromJson(Map<String, dynamic> json) => DayCount(
        date: json['date'] as String,
        count: _num(json['count']).toInt(),
      );
}

class WeekdayCount {
  final String day; // 'Dilluns', 'Dimarts'...
  final int count;
  const WeekdayCount({required this.day, required this.count});

  factory WeekdayCount.fromJson(Map<String, dynamic> json) => WeekdayCount(
        day: json['day'] as String,
        count: _num(json['count']).toInt(),
      );
}

class HourCount {
  final int hour; // 0-23
  final int count;
  const HourCount({required this.hour, required this.count});

  factory HourCount.fromJson(Map<String, dynamic> json) => HourCount(
        hour: _num(json['hour']).toInt(),
        count: _num(json['count']).toInt(),
      );
}

class TypeCount {
  final String name;
  final int count;
  const TypeCount({required this.name, required this.count});

  factory TypeCount.fromJson(Map<String, dynamic> json) => TypeCount(
        name: json['name'] as String,
        count: _num(json['count']).toInt(),
      );
}

class TypeSeries {
  final int id;
  final String name;
  final int total;
  final List<int> data; // birres per dia
  final List<int> cumulative; // birres acumulades

  const TypeSeries({
    required this.id,
    required this.name,
    required this.total,
    required this.data,
    required this.cumulative,
  });

  factory TypeSeries.fromJson(Map<String, dynamic> json) => TypeSeries(
        id: _num(json['id']).toInt(),
        name: json['name'] as String,
        total: _num(json['total']).toInt(),
        data: (json['data'] as List).map((e) => _num(e).toInt()).toList(),
        cumulative:
            (json['cumulative'] as List).map((e) => _num(e).toInt()).toList(),
      );
}

class TypeEvolution {
  final List<String> labels; // un per dia
  final List<TypeSeries> series; // fins a 3 tipus

  const TypeEvolution({required this.labels, required this.series});

  factory TypeEvolution.fromJson(Map<String, dynamic> json) => TypeEvolution(
        labels: (json['labels'] as List).map((e) => e as String).toList(),
        series: _list(json['series'], TypeSeries.fromJson),
      );
}

class ComparisonItem {
  final double current;
  final double previous;
  final double diff;

  /// null si el mes anterior és 0 (no es pot calcular un percentatge)
  final double? percentage;

  const ComparisonItem({
    required this.current,
    required this.previous,
    required this.diff,
    required this.percentage,
  });

  bool get isUp => diff > 0;
  bool get isDown => diff < 0;

  factory ComparisonItem.fromJson(Map<String, dynamic> json) => ComparisonItem(
        current: _num(json['current']).toDouble(),
        previous: _num(json['previous']).toDouble(),
        diff: _num(json['diff']).toDouble(),
        percentage: json['percentage'] == null
            ? null
            : _num(json['percentage']).toDouble(),
      );
}

class MonthComparison {
  final int previousYear;
  final int previousMonth;
  final ComparisonItem beers;
  final ComparisonItem liters;
  final ComparisonItem activeDays;

  const MonthComparison({
    required this.previousYear,
    required this.previousMonth,
    required this.beers,
    required this.liters,
    required this.activeDays,
  });

  String get previousMonthName => MonthlyPeriod.nameOf(previousMonth);

  factory MonthComparison.fromJson(Map<String, dynamic> json) {
    final prev = json['previousPeriod'] as Map<String, dynamic>;
    return MonthComparison(
      previousYear: _num(prev['year']).toInt(),
      previousMonth: _num(prev['month']).toInt(),
      beers: ComparisonItem.fromJson(json['beers'] as Map<String, dynamic>),
      liters: ComparisonItem.fromJson(json['liters'] as Map<String, dynamic>),
      activeDays:
          ComparisonItem.fromJson(json['activeDays'] as Map<String, dynamic>),
    );
  }
}

class MonthlyWrappedData {
  final MonthlyPeriod period;
  final bool hasData;
  final int totalBeers;
  final int totalMl;
  final double totalLiters;
  final List<DayCount> beersByDay;
  final List<WeekdayCount> beersByDayOfWeek;
  final List<HourCount> beersByHour;
  final List<TypeCount> beersByType;
  final TypeEvolution typeEvolution;
  final MonthComparison comparison;

  const MonthlyWrappedData({
    required this.period,
    required this.hasData,
    required this.totalBeers,
    required this.totalMl,
    required this.totalLiters,
    required this.beersByDay,
    required this.beersByDayOfWeek,
    required this.beersByHour,
    required this.beersByType,
    required this.typeEvolution,
    required this.comparison,
  });

  factory MonthlyWrappedData.fromJson(Map<String, dynamic> json) {
    final totals = json['totals'] as Map<String, dynamic>;
    final charts = json['charts'] as Map<String, dynamic>;

    return MonthlyWrappedData(
      period: MonthlyPeriod.fromJson(json['period'] as Map<String, dynamic>),
      hasData: json['hasData'] as bool? ?? false,
      totalBeers: _num(totals['totalBeers']).toInt(),
      totalMl: _num(totals['totalMl']).toInt(),
      totalLiters: _num(totals['totalLiters']).toDouble(),
      beersByDay: _list(charts['beersByDay'], DayCount.fromJson),
      beersByDayOfWeek:
          _list(charts['beersByDayOfWeek'], WeekdayCount.fromJson),
      beersByHour: _list(charts['beersByHour'], HourCount.fromJson),
      beersByType: _list(charts['beersByType'], TypeCount.fromJson),
      typeEvolution: TypeEvolution.fromJson(
          charts['typeEvolution'] as Map<String, dynamic>),
      comparison:
          MonthComparison.fromJson(json['comparison'] as Map<String, dynamic>),
    );
  }
}
