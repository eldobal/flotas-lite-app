import 'package:dio/dio.dart';

import '../config.dart';

Dio createDio() => Dio(
  BaseOptions(
    baseUrl: apiUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    // Spring traduce los mensajes de validación según este idioma.
    headers: {'Accept-Language': 'es'},
  ),
);
