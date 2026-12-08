import 'package:decimal/decimal.dart';
import 'package:json_annotation/json_annotation.dart';

/// Serializes [Decimal] values losslessly as strings for JSON compatibility.
class DecimalJsonConverter implements JsonConverter<Decimal, String> {
  const DecimalJsonConverter();

  @override
  Decimal fromJson(String json) => Decimal.parse(json);

  @override
  String toJson(Decimal object) => object.toString();
}

/// Serializes `Map<String, Decimal>` losslessly for JSON compatibility.
class DecimalMapJsonConverter
    implements JsonConverter<Map<String, Decimal>, Map<String, dynamic>> {
  const DecimalMapJsonConverter();

  @override
  Map<String, Decimal> fromJson(Map<String, dynamic> json) =>
      json.map((k, v) => MapEntry(k, Decimal.parse(v.toString())));

  @override
  Map<String, dynamic> toJson(Map<String, Decimal> object) =>
      object.map((k, v) => MapEntry(k, v.toString()));
}
