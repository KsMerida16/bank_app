import 'package:bank_app/core/users/data/models/user_model.dart';
import 'package:bank_app/core/users/domain/entities/user.dart';

extension UserModelMapper on UserModel {
  User toEntity() => User(
    email: email,
    name: firstName,
    surname: lastName,
    gender: gender,
    image: image,
  );
}
