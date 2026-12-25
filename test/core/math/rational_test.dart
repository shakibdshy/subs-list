import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/core/math/rational.dart';

void main() {
  test('compares fractions with different denominators by cross-multiplying', () {
    final oneThird = Rational(BigInt.one, BigInt.from(3));
    final oneHalf = Rational(BigInt.one, BigInt.two);

    expect(oneThird.compareTo(oneHalf), lessThan(0));
    expect(oneHalf.compareTo(oneThird), greaterThan(0));
    expect(oneThird.compareTo(oneThird), 0);
  });

  test('compares negative and positive rationals correctly', () {
    final negative = Rational(BigInt.from(-1), BigInt.two);
    final positive = Rational(BigInt.one, BigInt.from(4));

    expect(negative.compareTo(positive), lessThan(0));
    expect(positive.compareTo(negative), greaterThan(0));
    expect(
      Rational(BigInt.from(-3), BigInt.two).compareTo(
        Rational(BigInt.from(-5), BigInt.from(4)),
      ),
      lessThan(0),
    );
  });
}
