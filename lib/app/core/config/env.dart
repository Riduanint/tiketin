import 'package:envied/envied.dart';

part 'env.g.dart';

// Konfigurasi environment — nilai diambil dari file .env
@Envied(path: '.env')
abstract class Env {
  @EnviedField(varName: 'BASE_URL', obfuscate: true)
  static String baseUrl = _Env.baseUrl;
}
