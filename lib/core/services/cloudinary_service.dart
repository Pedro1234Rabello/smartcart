import "dart:convert";
import "dart:typed_data";

import "package:http/http.dart" as http;

class CloudinaryService {
  static const String cloudName = "pfduqm8u";
  static const String uploadPreset = "smartcart_profiles";

  Future<String> uploadProfileImage({
    required Uint8List imageBytes,
    required String contentType,
  }) async {
    final uri = Uri.parse(
      "https://api.cloudinary.com/v1_1/$cloudName/image/upload",
    );

    final request = http.MultipartRequest("POST", uri);

    request.fields["upload_preset"] = uploadPreset;
    request.fields["folder"] = "smartcart/profiles";

    request.files.add(
      http.MultipartFile.fromBytes(
        "file",
        imageBytes,
        filename: "profile_image",
        contentType: _parseContentType(contentType),
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    final responseData = jsonDecode(response.body);

    if (response.statusCode != 200) {
      final message =
          responseData["error"]?["message"] ??
          "Não foi possível enviar a foto.";

      throw Exception(message);
    }

    final imageUrl = responseData["secure_url"];

    if (imageUrl == null) {
      throw Exception("O Cloudinary não retornou o endereço da imagem.");
    }

    return imageUrl as String;
  }

  http.MediaType _parseContentType(String contentType) {
    final parts = contentType.split("/");

    if (parts.length != 2) {
      return http.MediaType("image", "jpeg");
    }

    return http.MediaType(parts[0], parts[1]);
  }
}
