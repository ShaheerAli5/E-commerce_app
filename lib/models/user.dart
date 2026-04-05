import 'package:hive/hive.dart';

class User extends HiveObject {
  String id;
  String username;
  String passwordHash;
  String salt;

  User(
      {required this.id,
      required this.username,
      required this.passwordHash,
      required this.salt});
}

class UserAdapter extends TypeAdapter<User> {
  @override
  final int typeId = 0;

  @override
  User read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return User(
      id: fields[0] as String,
      username: fields[1] as String,
      passwordHash: fields[2] as String,
      salt: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, User obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.username)
      ..writeByte(2)
      ..write(obj.passwordHash)
      ..writeByte(3)
      ..write(obj.salt);
  }
}
