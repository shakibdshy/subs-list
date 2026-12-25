class Rational {
  factory Rational(BigInt numerator, BigInt denominator) {
    if (denominator == BigInt.zero) {
      throw ArgumentError.value(denominator, 'denominator', 'Must not be zero.');
    }
    if (denominator.isNegative) {
      numerator = -numerator;
      denominator = -denominator;
    }
    final divisor = numerator.abs().gcd(denominator);
    return Rational._(numerator ~/ divisor, denominator ~/ divisor);
  }

  const Rational._(this.numerator, this.denominator);

  factory Rational.fromInt(int value) {
    return Rational(BigInt.from(value), BigInt.one);
  }

  final BigInt numerator;
  final BigInt denominator;

  Rational operator +(Rational other) {
    return Rational(
      numerator * other.denominator + other.numerator * denominator,
      denominator * other.denominator,
    );
  }

  Rational divide(BigInt divisor) {
    return Rational(numerator, denominator * divisor);
  }

  int compareTo(Rational other) {
    return (numerator * other.denominator).compareTo(
      other.numerator * denominator,
    );
  }

  int roundToInt() {
    final isNegative = numerator.isNegative;
    final absolute = numerator.abs();
    final quotient = absolute ~/ denominator;
    final remainder = absolute.remainder(denominator);
    final rounded = remainder * BigInt.two >= denominator
        ? quotient + BigInt.one
        : quotient;
    final signed = isNegative ? -rounded : rounded;
    return signed.toInt();
  }
}
