import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'package:vendas_app/src/models/order_model.dart';
import 'package:vendas_app/src/models/product_model.dart';
import 'order_local_datasource.dart';

class OrderSqliteLocalDatasource implements OrderLocalDatasource {
  final Database _database;

  OrderSqliteLocalDatasource(this._database);

  @override
  Future<List<OrderModel>> getAll() async {
    final orderRows = await _database.query('orders', orderBy: 'date DESC');
    final itemRows = await _database.query('order_items', orderBy: 'id');

    final itemsByOrder = <String, List<OrderItem>>{};
    for (final row in itemRows) {
      itemsByOrder.putIfAbsent(row['order_id'] as String, () => []).add(_itemFromRow(row));
    }

    return orderRows.map((row) {
      final id = row['id'] as String;
      return OrderModel(
        id: id,
        date: DateTime.parse(row['date'] as String),
        client: ClientModel(
          id: row['client_id'] as String,
          name: row['client_name'] as String,
          email: row['client_email'] as String,
          phone: row['client_phone'] as String,
        ),
        items: itemsByOrder[id] ?? [],
      );
    }).toList();
  }

  @override
  Future<void> add(OrderModel order) async {
    await _database.transaction((txn) async {
      await txn.insert('orders', _orderToRow(order));
      await _insertItems(txn, order);
    });
  }

  @override
  Future<void> update(OrderModel order) async {
    await _database.transaction((txn) async {
      await txn.update('orders', _orderToRow(order), where: 'id = ?', whereArgs: [order.id]);
      await txn.delete('order_items', where: 'order_id = ?', whereArgs: [order.id]);
      await _insertItems(txn, order);
    });
  }

  @override
  Future<void> delete(String id) async {
    await _database.delete('orders', where: 'id = ?', whereArgs: [id]);
  }

  Map<String, Object?> _orderToRow(OrderModel order) {
    return {
      'id': order.id,
      'date': order.date.toIso8601String(),
      'client_id': order.client.id,
      'client_name': order.client.name,
      'client_email': order.client.email,
      'client_phone': order.client.phone,
    };
  }

  Future<void> _insertItems(Transaction txn, OrderModel order) async {
    for (final item in order.items) {
      await txn.insert('order_items', {
        'order_id': order.id,
        'product_id': item.product.id,
        'product_name': item.product.name,
        'product_image_url': item.product.imageUrl,
        'product_category': item.product.category,
        'unit_price': item.product.price,
        'quantity': item.quantity,
      });
    }
  }

  OrderItem _itemFromRow(Map<String, Object?> row) {
    return OrderItem(
      product: ProductModel(
        id: row['product_id'] as String,
        name: row['product_name'] as String,
        price: (row['unit_price'] as num).toDouble(),
        imageUrl: row['product_image_url'] as String,
        category: row['product_category'] as String,
      ),
      quantity: row['quantity'] as int,
    );
  }
}
