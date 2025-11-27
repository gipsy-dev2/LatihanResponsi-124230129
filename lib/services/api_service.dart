import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/amiibo.dart';

class ApiService {
  static const base = 'https://www.amiiboapi.com/api/amiibo';

  Future<List<Amiibo>> fetchAll() async {
    final uri = Uri.parse(base);
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final list = data['amiibo'] as List<dynamic>;
      return list.map((e) => Amiibo.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load amiibo');
    }
  }

  Future<List<Amiibo>> fetchByHead(String head) async {
    final uri = Uri.parse('$base/?head=$head');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      final list = data['amiibo'] as List<dynamic>;
      return list.map((e) => Amiibo.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load amiibo by head');
    }
  }
}
