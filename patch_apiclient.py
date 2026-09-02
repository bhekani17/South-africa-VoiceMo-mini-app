import re

with open('frontend/lib/services/api_client.dart', 'r') as f:
    content = f.read()

# Add import
content = content.replace("import 'package:http/http.dart' as http;", "import 'package:http/http.dart' as http;\nimport '../models/api_exception.dart';")

# Change throws to handle json responses
def replace_throws(content):
    def replacer(match):
        return """    if (response.statusCode >= 200 && response.statusCode < 300) return jsonDecode(response.body);
    try {
      final errorData = jsonDecode(response.body);
      throw ApiException(errorData['message'] ?? 'Unknown error', errorData['error']);
    } catch (e) {
      if (e is ApiException) throw e;
      throw ApiException('Network error or invalid response');
    }"""
    
    # We will replace all occurrences of `if (response.statusCode == 200) return jsonDecode(response.body); \n throw Exception(...);`
    pattern = r"    if \(response\.statusCode == 20[01]\) return jsonDecode\(response\.body\);\n    throw Exception\('.*?'\);"
    return re.sub(pattern, replacer, content)

content = replace_throws(content)

with open('frontend/lib/services/api_client.dart', 'w') as f:
    f.write(content)
