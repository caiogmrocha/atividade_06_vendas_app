import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/models/product_model.dart';
import 'product_local_datasource.dart';

class ProductSqliteLocalDatasource implements ProductLocalDatasource {
  final Database _database;

  ProductSqliteLocalDatasource(this._database);

  @override
  Future<List<ProductModel>> getAll() async {
    final rows = await _database.query('products', orderBy: 'name');
    return rows.map(ProductModel.fromMap).toList();
  }

  @override
  Future<void> add(ProductModel product) async {
    await _database.insert('products', product.toMap());
  }

  @override
  Future<void> update(ProductModel product) async {
    await _database.update('products', product.toMap(), where: 'id = ?', whereArgs: [product.id]);
  }

  @override
  Future<void> delete(String id) async {
    await _database.delete('products', where: 'id = ?', whereArgs: [id]);
  }
}
