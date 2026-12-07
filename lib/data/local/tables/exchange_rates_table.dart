import 'package:drift/drift.dart';

/// A currency pair: 1 [baseCurrency] = [rate] [quoteCurrency].
/// Example: base USD, quote INR, rate 83.2  ->  1 USD = 83.2 INR.
class ExchangeRates extends Table {
  TextColumn get id => text()(); // '<BASE>_<QUOTE>', e.g. 'USD_INR'
  TextColumn get baseCurrency => text()();
  TextColumn get quoteCurrency => text()();
  RealColumn get rate => real()();
  TextColumn get source => text().withDefault(const Constant('manual'))(); // manual, online
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
