import 'package:bank_app/features/users/data/mappers/user_mapper.dart';
import 'package:bank_app/features/users/data/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UserModel.toEntity copia los campos y arma el nombre completo', () {
    const model = UserModel(
      username: 'kmerida',
      email: 'kylie.merida7747@gmail.com',
      firstName: 'Kylie',
      lastName: 'Merida',
      gender: 'female',
      image: null,
      accessToken: 'token-que-no-debe-pasar',
      newId: null,
    );

    final user = model.toEntity();

    expect(user.email, 'kylie.merida7747@gmail.com');
    expect(user.fullName, 'Kylie Merida');
    expect(user.gender, 'female');
  });
}
