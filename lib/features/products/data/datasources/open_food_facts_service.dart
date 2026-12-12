import "dart:convert";

import "package:http/http.dart" as http;

class OpenFoodFactsService {
  Future<Map<String, dynamic>?> getProductByBarcode(String barcode) async {
    final uri = Uri.https(
      "world.openfoodfacts.org",
      "/api/v2/product/$barcode",
      {
        "fields": [
          "code",
          "product_name",
          "brands",
          "categories",
          "quantity",
          "ingredients_text",
          "nutriments",
          "image_url",
        ].join(","),
      },
    );

    try {
      final response = await http.get(
        uri,
        headers: {"User-Agent": "SmartCart/1.0"},
      );

      if (response.statusCode != 200) {
        throw Exception("Erro ao consultar o produto.");
      }

      final data = jsonDecode(response.body);

      if (data["status"] != 1 || data["product"] == null) {
        return null;
      }

      final product = Map<String, dynamic>.from(data["product"]);

      return {
        "barcode": product["code"] ?? barcode,
        "name": product["product_name"] ?? "",
        "brand": product["brands"] ?? "",
        "category": _getCategory(product["categories"]?.toString() ?? ""),
        "defaultUnit": _getUnit(product["quantity"]?.toString() ?? ""),
        "ingredients": product["ingredients_text"] ?? "",
        "imageUrl": product["image_url"] ?? "",
        "nutritionInfo": _getNutrition(product["nutriments"]),
      };
    } catch (e) {
      throw Exception("Não foi possível consultar o produto: $e");
    }
  }

  String _getCategory(String categories) {
    final value = categories.toLowerCase();

    if (value.contains("beverage") ||
        value.contains("drink") ||
        value.contains("bebida")) {
      return "Bebidas";
    }

    if (value.contains("meat") ||
        value.contains("carn") ||
        value.contains("fish")) {
      return "Carnes";
    }

    if (value.contains("dairy") ||
        value.contains("milk") ||
        value.contains("latic")) {
      return "Laticínios";
    }

    if (value.contains("fruit") ||
        value.contains("vegetable") ||
        value.contains("hort")) {
      return "Hortifruti";
    }

    if (value.contains("cleaning")) {
      return "Limpeza";
    }

    if (value.contains("hygiene")) {
      return "Higiene";
    }

    return "Alimentos";
  }

  String _getUnit(String quantity) {
    final value = quantity.toLowerCase();

    if (value.contains("kg")) return "kg";
    if (value.contains("mg")) return "g";
    if (value.contains(" g")) return "g";
    if (value.contains("ml")) return "ml";
    if (value.contains(" l")) return "L";

    return "un";
  }

  Map<String, dynamic> _getNutrition(dynamic nutriments) {
    if (nutriments is! Map) return {};

    const fields = [
      "energy-kcal_100g",
      "proteins_100g",
      "carbohydrates_100g",
      "sugars_100g",
      "fat_100g",
      "saturated-fat_100g",
      "fiber_100g",
      "salt_100g",
    ];

    final result = <String, dynamic>{};

    for (final field in fields) {
      final value = nutriments[field];

      if (value != null) {
        result[field] = value;
      }
    }

    return result;
  }
}
