import 'package:flutter_test/flutter_test.dart';
import 'package:washnow/data/models/models.dart';

void main() {
  test('full addresses preserve the landmark without adding a second near', () {
    const address = Address(
      id: 'address-1',
      province: 'Cotabato',
      municipality: 'Tulunan',
      barangay: 'Poblacion',
      street: '10 Rizal St',
      landmark: 'near sarisari store',
    );

    expect(
      address.displayFull,
      '10 Rizal St, Landmark: near sarisari store, Brgy. Poblacion, Tulunan, Cotabato',
    );
    expect(address.displayFull, isNot(contains('near near')));
  });
}
