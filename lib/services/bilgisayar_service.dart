import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/bilgisayar.dart';

class BilgisayarService {
  BilgisayarService({String? baseUrl})
      : _baseUrl = baseUrl ?? 'http://localhost:5251';

  final String _baseUrl;

  Uri _uri(String path) => Uri.parse('$_baseUrl$path');

  Future<List<Bilgisayar>> getAll() async {
    final response = await http.get(_uri('/api/bilgisayar'));
    if (response.statusCode != 200) {
      throw Exception('Liste alınamadı (${response.statusCode})');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => Bilgisayar.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Bilgisayar> create(Bilgisayar bilgisayar) async {
    final response = await http.post(
      _uri('/api/bilgisayar'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(bilgisayar.toJson()),
    );

    if (response.statusCode != 201) {
      throw Exception('Kayıt eklenemedi (${response.statusCode})');
    }

    return Bilgisayar.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> update(Bilgisayar bilgisayar) async {
    final id = bilgisayar.id;
    if (id == null) {
      throw Exception('Güncelleme için id gerekli');
    }

    final response = await http.put(
      _uri('/api/bilgisayar/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(bilgisayar.toJson()),
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Kayıt güncellenemedi (${response.statusCode})');
    }
  }

  Future<void> delete(int id) async {
    final response = await http.delete(_uri('/api/bilgisayar/$id'));
    if (response.statusCode != 204) {
      throw Exception('Kayıt silinemedi (${response.statusCode})');
    }
  }
}
