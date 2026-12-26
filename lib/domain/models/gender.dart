enum Gender {
  masculine('masculine'),
  feminine('feminine'),
  masculineOrFeminine('masculine_or_feminine');

  const Gender(this.code);

  final String code;

  static Gender fromCode(String code) => values.firstWhere(
    (value) => value.code == code,
    orElse: () => throw FormatException('Unknown gender', code),
  );
}
