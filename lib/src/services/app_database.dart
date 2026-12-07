import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/data/datasources/local/category/category_memory_local_datasource.dart';
import 'package:vendas_app/src/data/datasources/local/client/client_memory_local_datasource.dart';
import 'package:vendas_app/src/data/datasources/local/product/product_memory_local_datasource.dart';

Future<Database> openAppDatabase({String? path}) async {
  return openDatabase(
    path ?? join(await getDatabasesPath(), 'vendas_app.db'),
    version: 1,
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: (db, version) async {
      await _createTables(db);
      await _insertSampleData(db);
    },
  );
}

Future<void> _createTables(Database db) async {
  await db.execute('''
    CREATE TABLE categories (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE clients (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      email TEXT NOT NULL,
      phone TEXT NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE products (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      price REAL NOT NULL,
      image_url TEXT NOT NULL,
      category TEXT NOT NULL,
      is_favorite INTEGER NOT NULL DEFAULT 0
    )
  ''');
  // O pedido guarda uma cópia do cliente e do preço de cada produto para que
  // vendas antigas não mudem quando o cadastro for editado ou excluído.
  await db.execute('''
    CREATE TABLE orders (
      id TEXT PRIMARY KEY,
      date TEXT NOT NULL,
      client_id TEXT NOT NULL,
      client_name TEXT NOT NULL,
      client_email TEXT NOT NULL,
      client_phone TEXT NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE order_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      order_id TEXT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
      product_id TEXT NOT NULL,
      product_name TEXT NOT NULL,
      product_image_url TEXT NOT NULL,
      product_category TEXT NOT NULL,
      unit_price REAL NOT NULL,
      quantity INTEGER NOT NULL
    )
  ''');
}

Future<void> _insertSampleData(Database db) async {
  final batch = db.batch();
  for (final category in await CategoryMemoryLocalDatasource().getAll()) {
    batch.insert('categories', category.toMap());
  }
  for (final client in await ClientMemoryLocalDatasource().getAll()) {
    batch.insert('clients', client.toMap());
  }
  for (final product in await ProductMemoryLocalDatasource().getAll()) {
    batch.insert('products', product.toMap());
  }
  await batch.commit(noResult: true);
}
