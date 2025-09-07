import '../constants.dart';
import 'dart:convert';
import 'package:http/http.dart';

class ItemService {
  Map<dynamic, dynamic> mapData = {};

  Future<Map> getAllItem() async {
    try {
      print('Making request to: $host/api/items');
      final response = await get(Uri.parse('$host/api/items'));
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        
        // Handle different response formats
        if (decoded is List) {
          // API returns array directly
          mapData = {'items': decoded};
        } else if (decoded is Map) {
          // API returns object with items array
          mapData = decoded;
        } else {
          throw Exception('Unexpected response format: ${decoded.runtimeType}');
        }
        
        print('Parsed response: $mapData');
        return mapData;
      } else {
        throw Exception('Failed to load data: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error in getAllItem: $e');
      throw Exception('Network error: $e');
    }
  }

  Future<Map> createItem(dynamic article) async {
    try {
      print('Creating item with payload: $article');
      final response = await post(
        Uri.parse('$host/api/items'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(article),
      );

      print('Create item response status: ${response.statusCode}');
      print('Create item response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        mapData = jsonDecode(response.body);
        print('Parsed create response: $mapData');
        return mapData;
      } else {
        throw Exception(
          'Failed to create article: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      print('Error in createItem: $e');
      throw Exception('Network error: $e');
    }
  }

  Future<Map> updateItem(String id, dynamic article) async {
    final response = await put(
      Uri.parse('$host/api/items/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(article),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      mapData = jsonDecode(response.body);
      return mapData;
    } else {
      throw Exception(
        'Failed to update article: ${response.statusCode} ${response.body}',
      );
    }
  }

  Future<Map> deleteItem(String id, dynamic article) async {
    final response = await delete(
      Uri.parse('$host/api/items/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(article),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      mapData = jsonDecode(response.body);
      return mapData;
    } else {
      throw Exception(
        'Failed to delete article: ${response.statusCode} ${response.body}',
      );
    }
  }
}