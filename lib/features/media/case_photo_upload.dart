import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class PhotoUploadException implements Exception {
  const PhotoUploadException(this.message);
  final String message;
}

Future<String> uploadCasePhoto(XFile image) async {
  if (await image.length() > 5 * 1024 * 1024) {
    throw const PhotoUploadException('Elige una foto de hasta 5 MB.');
  }
  final client = http.Client();
  try {
    final upload =
        http.MultipartRequest(
            'POST',
            Uri.https('api.cloudinary.com', '/v1_1/dlh6pnnd9/image/upload'),
          )
          ..fields['upload_preset'] = 'pawhelp'
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              await image.readAsBytes(),
              filename: image.name,
            ),
          );
    final reply = await client
        .send(upload)
        .timeout(const Duration(seconds: 40));
    final body = await http.Response.fromStream(reply)
        .timeout(const Duration(seconds: 20));
    if (body.statusCode != 200) {
      throw const PhotoUploadException(
        'Cloudinary rechazó la foto. Prueba con otra imagen.',
      );
    }
    final result = jsonDecode(body.body) as Map<String, dynamic>;
    final url = Uri.tryParse(result['secure_url'] as String? ?? '');
    if (url == null ||
        url.scheme != 'https' ||
        url.host != 'res.cloudinary.com' ||
        !url.path.startsWith('/dlh6pnnd9/image/upload/') ||
        url.hasQuery ||
        url.hasFragment) {
      throw const PhotoUploadException(
        'Cloudinary devolvió un enlace de imagen inválido.',
      );
    }
    return url.toString();
  } on PhotoUploadException {
    rethrow;
  } catch (_) {
    throw const PhotoUploadException(
      'No pudimos subir la foto. Revisa la conexión y vuelve a intentar.',
    );
  } finally {
    client.close();
  }
}
