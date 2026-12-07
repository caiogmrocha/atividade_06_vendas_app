import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'client_local_datasource.dart';

class ClientSqliteLocalDatasource implements ClientLocalDatasource {
  final Database _database;

  ClientSqliteLocalDatasource(this._database);

  @override
  Future<List<ClientModel>> getAll() async {
    final rows = await _database.query('clients', orderBy: 'name');
    return rows.map(ClientModel.fromMap).toList();
  }

  @override
  Future<void> add(ClientModel client) async {
    await _database.insert('clients', client.toMap());
  }

  @override
  Future<void> update(ClientModel client) async {
    await _database.update('clients', client.toMap(), where: 'id = ?', whereArgs: [client.id]);
  }

  @override
  Future<void> delete(String id) async {
    await _database.delete('clients', where: 'id = ?', whereArgs: [id]);
  }
}
