import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:shanix_vault/models/transaction.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DatabaseService {
  static Database? _db;
  static final DatabaseService instance = DatabaseService._constructor();
  static const String _balanceKey = "master_balance";

  final String _tableName = "transactions";
  final String _columnId = "id";
  final String _columnTitle = "title";
  final String _columnType = "type";
  final String _columnAmount = "amount";
  final String _columnCategory = "category";
  final String _columnCreatedAt = "createdAt";

  DatabaseService._constructor();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await getDatabase();
    return _db!;
  }

  Future<Database> getDatabase() async {
    final databaseDirPath = await getDatabasesPath();
    final databasePath = join(databaseDirPath, "vault_db.db");
    final database = openDatabase(
      databasePath,
      version: 1,
      onCreate: (db, version) {
        db.execute('''
          CREATE TABLE $_tableName (
            $_columnId INTEGER PRIMARY KEY,
            $_columnTitle TEXT NOT NULL,
            $_columnType TEXT NOT NULL,
            $_columnCategory TEXT NOT NULL,
            $_columnAmount INTEGER NOT NULL,
            $_columnCreatedAt INTEGER NOT NULL
          )
        ''');
      },
    );
    return database;
  }

  Future<void> resetDatabase() async {
    final db = await database;
    await db.delete(_tableName);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_balanceKey, 0);
  }

  Future<int> getMasterBalance() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_balanceKey) ?? 0;
  }

  Future<void> addTransaction(
    String titleVal,
    String typeVal,
    String catVal,
    int amountVal,
  ) async {
    final db = await database;
    await db.insert(_tableName, {
      _columnTitle: titleVal,
      _columnType: typeVal,
      _columnCategory: catVal,
      _columnAmount: amountVal,
      _columnCreatedAt: DateTime.now().millisecondsSinceEpoch,
    });

    final prefs = await SharedPreferences.getInstance();
    final currentBalance = prefs.getInt(_balanceKey) ?? 0;
    final newBalance = typeVal == 'income'
        ? currentBalance + amountVal
        : currentBalance - amountVal;

    await prefs.setInt(_balanceKey, newBalance);
  }

  Future<void> delTransaction(int id, String type, int amount) async {
    final db = await database;
    await db.delete(_tableName, where: '$_columnId = ?', whereArgs: [id]);

    final prefs = await SharedPreferences.getInstance();
    final prevBalance = prefs.getInt(_balanceKey) ?? 0;
    final updBalance = type == 'income'
        ? prevBalance - amount
        : prevBalance + amount;

    await prefs.setInt(_balanceKey, updBalance);
  }

  Future<List<TransactionModel>> fetchTransaction() async {
    final db = await getDatabase();
    final data = await db.query(_tableName);
    List<TransactionModel> transaction = data
        .map(
          (e) => TransactionModel(
            id: e["id"] as int,
            title: e["title"] as String,
            type: e["type"] as String,
            amount: e["amount"] as int,
            createdAt: DateTime.fromMillisecondsSinceEpoch(
              e["createdAt"] as int,
            ),
          ),
        )
        .toList();
    return transaction;
  }

  Future<List> topSpendCategory() async {
    final db = await getDatabase();
    final data = await db.rawQuery('''
      SELECT category, SUM(amount) AS total_spent, COUNT(*) AS tx_count
      FROM transactions
      WHERE type = 'expense'
      GROUP BY category
      ORDER BY total_spent DESC;
    ''');

    return data;
  }

  Future<List> monthlySpending() async {
    final db = await getDatabase();
    final data = await db.rawQuery('''
      SELECT strftime('%Y-%m', createdAt / 1000, 'unixepoch', 'localtime') AS month,
      SUM(amount) AS monthly_total
      FROM transactions
      WHERE type = 'expense'
      GROUP BY month
      ORDER BY month DESC;
    ''');

    return data;
  }

  Future<double> avgMonthlySpend() async {
    final db = await getDatabase();
    final data = await db.rawQuery('''
      SELECT AVG(monthly_total) AS avg_monthly_spend
      FROM (
        SELECT SUM(amount) AS monthly_total
        FROM transactions
        WHERE type = 'expense'
        GROUP BY strftime('%Y-%m', createdAt / 1000, 'unixepoch', 'localtime')
      );
    ''');

    final raw = data.first['avg_monthly_spend'] as num?;
    return raw?.toDouble() ?? 0.0;
  }

  Future<int> burnRateMonthly() async {
    final db = await getDatabase();
    final data = await db.rawQuery('''
      SELECT SUM(amount) AS this_month_spend
      FROM transactions
      WHERE type = 'expense'
        AND strftime('%Y-%m', createdAt / 1000, 'unixepoch', 'localtime') = strftime('%Y-%m', 'now', 'localtime');
    ''');

    final raw = data.first['this_month_spend'] as num?;
    return raw?.toInt() ?? 0;
  }
}
