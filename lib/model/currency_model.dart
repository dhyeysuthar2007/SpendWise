class CurrencyModel {
  final String code;
  final String name;
  final String symbol;
  final String country;
  final String flag;

  const CurrencyModel({
    required this.code,
    required this.name,
    required this.symbol,
    required this.country,
    required this.flag,
  });

  factory CurrencyModel.fromJson(Map<String, dynamic> json) {
    return CurrencyModel(
      code: json['code'],
      name: json['name'],
      symbol: json['symbol'],
      country: json['country'],
      flag: json['flag'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'symbol': symbol,
      'country': country,
      'flag': flag,
    };
  }

  @override
  String toString() {
    return "$flag $name ($symbol)";
  }
}