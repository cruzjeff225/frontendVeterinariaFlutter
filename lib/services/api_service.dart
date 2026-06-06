import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:3000/api';

  static Future<List<dynamic>> getPerros() async {
    final response = await http.get(Uri.parse('$baseUrl/perros'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Error al obtener perros');
  }

  static Future<Map<String, dynamic>> createPerro(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/perros'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Error al registrar perro');
  }

  static Future<List<dynamic>> getPropietarios() async {
    final response = await http.get(Uri.parse('$baseUrl/propietarios'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Error al obtener propietarios');
  }

  static Future<Map<String, dynamic>> createPropietario(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/propietarios'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Error al registrar propietario');
  }

  static Future<List<dynamic>> getHistorial(String perroId) async {
    final response = await http.get(Uri.parse('$baseUrl/historial/$perroId'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Error al obtener historial');
  }

  static Future<Map<String, dynamic>> createHistorial(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl/historial'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Error al registrar consulta');
  }
}
