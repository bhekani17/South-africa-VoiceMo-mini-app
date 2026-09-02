import re

def patch_login():
    with open('frontend/lib/screens/auth/login_screen.dart', 'r') as f:
        content = f.read()

    pattern = r"    final success = await appState\.login\(_phoneController\.text, _pinController\.text\);\n\n    if \(success\) \{"
    replacement = """    final errorMsg = await appState.login(_phoneController.text, _pinController.text);

    if (errorMsg == null) {"""
    content = re.sub(pattern, replacement, content)
    
    content = content.replace("_errorMessage = 'Invalid South African phone number or 4-digit PIN.';", "_errorMessage = errorMsg ?? 'Login failed.';")
    
    with open('frontend/lib/screens/auth/login_screen.dart', 'w') as f:
        f.write(content)

def patch_register():
    with open('frontend/lib/screens/auth/register_screen.dart', 'r') as f:
        content = f.read()

    pattern = r"    final success = await appState\.register\([\s\S]*?pin: pin,\n    \);\n\n    if \(success\) \{"
    replacement = """    final errorMsg = await appState.register(
      fullName: name,
      saId: id,
      phone: phone,
      pin: pin,
    );

    if (errorMsg == null) {"""
    content = re.sub(pattern, replacement, content)
    
    content = content.replace("_errorMessage = 'Registration failed. Please check your information.';", "_errorMessage = errorMsg ?? 'Registration failed.';")
    
    with open('frontend/lib/screens/auth/register_screen.dart', 'w') as f:
        f.write(content)

patch_login()
patch_register()
