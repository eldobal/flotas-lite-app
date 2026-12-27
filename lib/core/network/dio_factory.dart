import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../config.dart';

/// Las instancias que comparten [adapter] comparten también las conexiones abiertas.
Dio createDio({HttpClientAdapter? adapter}) =>
    Dio(
        BaseOptions(
          baseUrl: apiUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
          // Spring traduce los mensajes de validación según este idioma.
          headers: {'Accept-Language': 'es'},
        ),
      )
      // Dio cierra las conexiones a los 3 segundos sin uso y cada pantalla pagaría abrir otra. Con el
      // HttpClient tal cual duran 15.
      ..httpClientAdapter = adapter ?? IOHttpClientAdapter(createHttpClient: HttpClient.new);
