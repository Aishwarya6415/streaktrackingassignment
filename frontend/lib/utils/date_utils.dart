String todayUtcYmd() => DateTime.now().toUtc().toIso8601String().substring(0, 10);
String ymdUtc(DateTime dt) => dt.toUtc().toIso8601String().substring(0, 10);
