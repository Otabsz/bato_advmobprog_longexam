import 'dart:convert';
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';

class UserService {
  Map<String, dynamic> data = {};
 
  /// **Login User**
  Future<Map<String, dynamic>> loginUser(String email, String password) async {
    Response response = await post(
      Uri.parse('$host/api/users/login'),
      body: {"email": email, "password": password},
    );
 
    if (response.statusCode == 200) {
      data = jsonDecode(response.body);
      return data;
      //print(data);
    } else {
      throw Exception('Failed to load data');
    }
  }

  /// **Register User**
 Future<Map<String, dynamic>> registerUser({
    required String firstName,
    required String lastName,
    required String age,
    required String gender,
    required String contactNumber,
    required String email,
    required String username,
    required String password,
    required String address,
    String type = 'editor', 
  }) async {
    Response response = await post(
      Uri.parse('$host/api/users/register'), 
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'firstName': firstName,
        'lastName': lastName,
        'age': age,
        'gender': gender,
        'contactNumber': contactNumber,
        'email': email,
        'username': username,
        'password': password,
        'address': address,
        'type': type,
      }),
    );

    if (response.statusCode == 201) {
      data = jsonDecode(response.body);
      return data;
    } else {
      throw Exception('Failed to register user: ${response.statusCode}');
    }
  }
    /// **Save User Data to SharedPreferences*
 Future<void> saveUserData(Map<String, dynamic> userData) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();


    await prefs.setString('uid', userData['uid'] ?? '');
    await prefs.setString('firstName', userData['firstName'] ?? '');
    await prefs.setString('lastName', userData['lastName'] ?? '');
    await prefs.setString('age', userData['age'] ?? '');
    await prefs.setString('gender', userData['gender'] ?? '');
    await prefs.setString('contactNumber', userData['contactNumber'] ?? '');
    await prefs.setString('email', userData['email'] ?? '');
    await prefs.setString('username', userData['username'] ?? '');
    await prefs.setString('address', userData['address'] ?? '');
    await prefs.setBool('isActive', userData['isActive'] == true);
    await prefs.setString('type', userData['type'] ?? '');
    await prefs.setString('token', userData['token'] ?? '');
  }

  /// Retrieve User Data from SharedPreferences
  Future<Map<String, dynamic>> getUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userData = {
      'uid': prefs.getString('uid') ?? '',
      'firstName': prefs.getString('firstName') ?? '',
      'lastName': prefs.getString('lastName') ?? '',
      'age': prefs.getString('age') ?? '',
      'gender': prefs.getString('gender') ?? '',
      'contactNumber': prefs.getString('contactNumber') ?? '',
      'email': prefs.getString('email') ?? '',
      'username': prefs.getString('username') ?? '',
      'address': prefs.getString('address') ?? '',
      'isActive': prefs.getBool('isActive') ?? false,
      'type': prefs.getString('type') ?? '',
      'token': prefs.getString('token') ?? '',
    };

    // print("Retrieved User Data: $userData"); // DEBUG
    return userData;
  }
  /// **Check if User is Logged In**
  Future<bool> isLoggedIn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') != null;
  }
 
  /// **Logout and Clear User Data**
  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}