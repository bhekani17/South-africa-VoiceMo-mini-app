import re

with open('frontend/lib/services/api_client.dart', 'r') as f:
    content = f.read()

new_login = """  static Future<Map<String, dynamic>> login(String phone, String pin) async {
    final response = await http.post(
      Uri.parse('$baseUrl/v1/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone_number': phone, 'pin': pin}),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to login: ${response.body}');
  }

  static Future<Map<String, dynamic>> register(String fullName, String saId, String phone, String pin) async {
    final response = await http.post(
      Uri.parse('$baseUrl/v1/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'full_name': fullName,
        'sa_id': saId,
        'phone_number': phone,
        'pin': pin
      }),
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    throw Exception('Failed to register: ${response.body}');
  }"""

pattern = r"static Future<Map<String, dynamic>> login\(String phone\) async \{.*?\}"
content = re.sub(pattern, new_login, content, flags=re.DOTALL)

with open('frontend/lib/services/api_client.dart', 'w') as f:
    f.write(content)
