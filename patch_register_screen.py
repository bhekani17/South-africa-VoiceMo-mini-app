import re

with open('frontend/lib/screens/auth/register_screen.dart', 'r') as f:
    content = f.read()

content = content.replace("final success = appState.register(", "final success = await appState.register(")

with open('frontend/lib/screens/auth/register_screen.dart', 'w') as f:
    f.write(content)
