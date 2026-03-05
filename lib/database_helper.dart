import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'cart_item.dart';
import 'checkout_record.dart';
import 'payment_data.dart';
import 'saved_card.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = join(await getDatabasesPath(), 'checkout.db');

    return openDatabase(
      dbPath,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
        await db.rawQuery('PRAGMA journal_mode = DELETE');
      },
      onOpen: (db) async {
        await _ensureSchema(db);
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await _ensureSchema(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await _ensureSchema(db);
    await db.rawQuery('PRAGMA journal_mode = DELETE');
  }

  Future<void> _ensureSchema(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS payment_data(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        total_price REAL,
        payment_method TEXT,
        card_number TEXT,
        expiry_date TEXT,
        cvv TEXT,
        card_holder TEXT,
        save_card INTEGER,
        promo_code TEXT,
        updated_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS order_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        payment_id INTEGER NOT NULL,
        product_id TEXT,
        product_name TEXT,
        unit_price REAL,
        quantity INTEGER,
        FOREIGN KEY(payment_id) REFERENCES payment_data(id) ON DELETE CASCADE
      )
    ''');

    await _addColumnIfMissing(db, 'payment_data', 'total_price', 'REAL');
    await _addColumnIfMissing(db, 'payment_data', 'payment_method', 'TEXT');
    await _addColumnIfMissing(db, 'payment_data', 'card_number', 'TEXT');
    await _addColumnIfMissing(db, 'payment_data', 'expiry_date', 'TEXT');
    await _addColumnIfMissing(db, 'payment_data', 'cvv', 'TEXT');
    await _addColumnIfMissing(db, 'payment_data', 'card_holder', 'TEXT');
    await _addColumnIfMissing(db, 'payment_data', 'save_card', 'INTEGER');
    await _addColumnIfMissing(db, 'payment_data', 'promo_code', 'TEXT');
    await _addColumnIfMissing(db, 'payment_data', 'updated_at', 'TEXT');
  }

  Future<void> _addColumnIfMissing(
    Database db,
    String table,
    String column,
    String type,
  ) async {
    final info = await db.rawQuery('PRAGMA table_info($table)');
    final exists = info.any((row) => row['name'] == column);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $type');
    }
  }

  Future<PaymentData?> getLatestPaymentData() async {
    final db = await database;
    final rows = await db.query(
      'payment_data',
      orderBy: 'id DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return PaymentData.fromMap(rows.first);
  }

  Future<CheckoutRecord?> getLatestCheckout() async {
    final db = await database;
    final paymentRows = await db.query(
      'payment_data',
      orderBy: 'id DESC',
      limit: 1,
    );

    if (paymentRows.isEmpty) return null;
    final paymentData = PaymentData.fromMap(paymentRows.first);
    final paymentId = paymentData.id;

    if (paymentId == null) return null;

    final itemRows = await db.query(
      'order_items',
      where: 'payment_id = ?',
      whereArgs: <Object>[paymentId],
      orderBy: 'id ASC',
    );

    return CheckoutRecord(
      paymentData: paymentData,
      items: itemRows.map(CartItem.fromMap).toList(),
    );
  }

  Future<List<CheckoutRecord>> getAllCheckouts() async {
    final db = await database;
    final paymentRows = await db.query(
      'payment_data',
      orderBy: 'id DESC',
    );

    final List<CheckoutRecord> result = <CheckoutRecord>[];

    for (final row in paymentRows) {
      final payment = PaymentData.fromMap(row);
      if (payment.id == null) continue;

      final itemRows = await db.query(
        'order_items',
        where: 'payment_id = ?',
        whereArgs: <Object>[payment.id!],
        orderBy: 'id ASC',
      );

      result.add(
        CheckoutRecord(
          paymentData: payment,
          items: itemRows.map(CartItem.fromMap).toList(),
        ),
      );
    }

    return result;
  }

  Future<List<SavedCard>> getSavedCards() async {
    final db = await database;
    final rows = await db.query(
      'payment_data',
      where: 'save_card = ?',
      whereArgs: <Object>[1],
      orderBy: 'id DESC',
    );

    final List<SavedCard> cards = <SavedCard>[];
    final Set<String> seenNumbers = <String>{};

    for (final row in rows) {
      final number = (row['card_number'] as String?) ?? '';
      if (seenNumbers.contains(number)) continue;
      seenNumbers.add(number);
      cards.add(SavedCard.fromMap(row));
    }

    return cards;
  }

  Future<void> saveCheckout({
    required PaymentData paymentData,
    required List<CartItem> items,
  }) async {
    final db = await database;

    await db.transaction((txn) async {
      final paymentId = await txn.insert(
        'payment_data',
        paymentData.toMap()..remove('id'),
      );

      for (final item in items) {
        await txn.insert(
          'order_items',
          item.toMap(paymentId: paymentId),
        );
      }
    });
  }
}
