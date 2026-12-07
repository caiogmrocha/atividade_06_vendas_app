import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/models/category_model.dart';
import 'category_local_datasource.dart';

class CategorySqliteLocalDatasource implements CategoryLocalDatasource {
  final Database _database;

  CategorySqliteLocalDatasource(this._database);

  @override
  Future<List<CategoryModel>> getAll() async {
    final rows = await _database.query('categories', orderBy: 'name');
    return rows.map(CategoryModel.fromMap).toList();
  }

  @override
  Future<void> add(CategoryModel category) async {
    await _database.insert('categories', category.toMap());
  }

  @override
  Future<void> update(CategoryModel category) async {
    await _database.update('categories', category.toMap(), where: 'id = ?', whereArgs: [category.id]);
  }

  @override
  Future<void> delete(String id) async {
    await _database.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}
