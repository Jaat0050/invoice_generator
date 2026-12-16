import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../AppData/remote/api_value.dart';
import '../AppWidgets/dialogs/show_api_server_error_dialog.dart';
import '../AppWidgets/dialogs/show_invalid_token_dialog.dart';

Future<dynamic> apiRequestFunction(
  BuildContext context, {
  required String apiURL,
  required dynamic payloadData,
  bool isNoPayload = false,
  Map<String, dynamic>? headers,
  bool sendAsJson = false,
}) async {
  final Dio dio = Dio();
  try {
    final dynamic payload = isNoPayload
        ? null
        : sendAsJson
            ? payloadData
            : FormData.fromMap(Map<String, dynamic>.from(payloadData as Map));

    final Response<dynamic> response = await dio.post<dynamic>(
      apiURL,
      data: payload,
      options: Options(
        headers: headers,
        contentType: sendAsJson ? Headers.jsonContentType : null,
      ),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return _parseResponseData(response.data);
    } else {
      if (context.mounted) showStatusFalse(context);
      return null;
    }
  } on DioException catch (e) {
    if (e.response?.statusCode == 401) {
      if (context.mounted) showInvalidTokenDialog(context);
      return null;
    }
    if (sendAsJson && e.response?.data != null) {
      try {
        return _parseResponseData(e.response!.data);
      } catch (_) {
        if (context.mounted) showStatusFalse(context);
        return null;
      }
    }
    if (context.mounted) showStatusFalse(context);
    return null;
  } catch (_) {
    return null;
  }
}

Future<void> logOutApiRequestFunction() async {
  await apiValue.signOutUser();
}

dynamic _parseResponseData(dynamic data) {
  if (data == null) return null;
  if (data is String) {
    if (data.isEmpty) return null;
    return jsonDecode(data);
  }
  return data;
}
