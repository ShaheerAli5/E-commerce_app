import 'package:hive/hive.dart';

@HiveType(typeId: 2)
class Order extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String productId;

  @HiveField(2)
  String buyerId;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  double amount;

  Order({
    required this.id,
    required this.productId,
    required this.buyerId,
    required this.createdAt,
    required this.amount,
  });
}

class OrderAdapter extends TypeAdapter<Order> {
  @override
  final int typeId = 2;

  @override
  Order read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return Order(
      id: fields[0] as String,
      productId: fields[1] as String,
      buyerId: fields[2] as String,
      createdAt: fields[3] as DateTime,
      amount: fields[4] as double,
    );
  }

  @override
  void write(BinaryWriter writer, Order obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.productId)
      ..writeByte(2)
      ..write(obj.buyerId)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.amount);
  }
}
