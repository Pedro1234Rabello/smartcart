import "dart:convert";

import "package:http/http.dart" as http;

class OpenFoodFactsApi {
  static const String _baseUrl = "https://world.openfoodfacts.org";

  final http.Client _client;

  OpenFoodFactsApi({http.Client? client}) : _client = client ?? http.Client();

  // Pesquisar produto pelo código de barras
  Future<Map<String, dynamic>?> searchByBarcode(String barcode) async {
    final uri = Uri.parse("$_baseUrl/api/v2/product/$barcode.json");

    final response = await _client.get(
      uri,
      headers: {"User-Agent": "Smartcart - Flutter App"},
    );

    if (response.statusCode != 200) {
      throw Exception("Erro ao consultar o produto.");
    }

    final data = jsonDecode(response.body);

    if (data["status"] != 1 || data["product"] == null) {
      return null;
    }

    return _mapProduct(data["product"], barcode);
  }

  // Pesquisar produtos pelo nome
  Future<List<Map<String, dynamic>>> searchByName(String name) async {
    final uri = Uri.parse("$_baseUrl/api/v2/search").replace(
      queryParameters: {
        "search_terms": name,
        "fields":
            "code,product_name,brands,image_url,"
            "categories,quantity,ingredients_text,"
            "nutriments",
        "page_size": "20",
      },
    );

    final response = await _client.get(
      uri,
      headers: {"User-Agent": "Smartcart - Flutter App"},
    );

    if (response.statusCode != 200) {
      throw Exception("Erro ao pesquisar produtos.");
    }

    final data = jsonDecode(response.body);
    final products = data["products"] as List? ?? [];

    return products
        .whereType<Map<String, dynamic>>()
        .map((product) {
          return _mapProduct(product, product["code"]?.toString() ?? "");
        })
        .where((product) {
          return product["name"].toString().isNotEmpty;
        })
        .toList();
  }

  // Organizar os dados recebidos da API
  Map<String, dynamic> _mapProduct(
    Map<String, dynamic> product,
    String barcode,
  ) {
    final nutriments = product["nutriments"];

    final nutritionInfo = <String, dynamic>{};

    if (nutriments is Map) {
      final fields = {
        "energy-kcal_100g": "Calorias (kcal/100g)",
        "proteins_100g": "Proteínas (g/100g)",
        "carbohydrates_100g": "Carboidratos (g/100g)",
        "fat_100g": "Gorduras (g/100g)",
        "sugars_100g": "Açúcares (g/100g)",
        "salt_100g": "Sal (g/100g)",
      };

      for (final entry in fields.entries) {
        final value = nutriments[entry.key];

        if (value != null) {
          nutritionInfo[entry.value] = value;
        }
      }
    }

    return {
      "name": product["product_name"] ?? "",
      "brand": product["brands"],
      "barcode": barcode,
      "imageUrl": product["image_url"],
      "category": product["categories"] ?? "Outros",
      "defaultUnit": "un",
      "ingredients": product["ingredients_text"],
      "nutritionInfo": nutritionInfo.isEmpty ? null : nutritionInfo,
    };
  }

  void dispose() {
    _client.close();
  }
}
