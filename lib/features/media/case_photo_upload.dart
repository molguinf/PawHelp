import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class PhotoUploadException implements Exception {
  const PhotoUploadException(this.message);
  final String message;
}

Future<({String url, String id})> uploadCasePhoto(
  User user,
  XFile image,
) async {
  const endpoint = String.fromEnvironment('PAWHELP_PHOTO_SIGNER');
  final signer = Uri.tryParse(endpoint);
  if (signer == null || signer.scheme != 'https' || !signer.hasAuthority) {
    throw const PhotoUploadException(
      'La carga de fotos todavía no está configurada.',
    );
  }
  if (await image.length() > 5 * 1024 * 1024) {
    throw const PhotoUploadException('Elige una foto de hasta 5 MB.');
  }
  final client = http.Client();
  try {
    final token = await user.getIdToken();
    if (token == null) {
      throw const PhotoUploadException('Vuelve a iniciar sesión.');
    }
    final authorization = await client
        .post(signer, headers: {'Authorization': 'Bearer $token'})
        .timeout(const Duration(seconds: 20));
    if (authorization.statusCode != 200) {
      throw const PhotoUploadException(
        'No pudimos autorizar la carga de la foto.',
      );
    }
    final signed = jsonDecode(authorization.body) as Map<String, dynamic>;
    final upload =
        http.MultipartRequest(
            'POST',
            Uri.https('api.cloudinary.com', '/v1_1/dlh6pnnd9/image/upload'),
          )
          ..fields.addAll({
            for (final key in [
              'api_key',
              'timestamp',
              'signature',
              'public_id',
              'upload_preset',
            ])
              key: signed[key].toString(),
          })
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
      throw const PhotoUploadException('Cloudinary rechazó la foto.');
    }
    final photo = jsonDecode(body.body) as Map<String, dynamic>;
    return (
      url: photo['secure_url'] as String,
      id: photo['public_id'] as String,
    );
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
