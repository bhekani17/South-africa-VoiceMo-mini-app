import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';
import '../../state/app_state.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _idController = TextEditingController();
  final _phoneController = TextEditingController();
  final _pinController = TextEditingController();
  final _confirmPinController = TextEditingController();

  bool _agreeToTerms = true;
  bool _agreeToCreditScoring = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _phoneController.dispose();
    _pinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    setState(() {
      _errorMessage = null;
    });

    final name = _nameController.text.trim();
    final id = _idController.text.trim();
    final phone = _phoneController.text.trim();
    final pin = _pinController.text.trim();
    final confirmPin = _confirmPinController.text.trim();

    if (name.isEmpty) {
      setState(() => _errorMessage = 'Please enter your full legal name.');
      return;
    }

    if (id.length != 13 || int.tryParse(id) == null) {
      setState(() => _errorMessage = 'Please enter a valid 13-digit South African ID number.');
      return;
    }

    if (phone.isEmpty) {
      setState(() => _errorMessage = 'Please enter your mobile phone number.');
      return;
    }

    if (pin.length != 4 || int.tryParse(pin) == null) {
      setState(() => _errorMessage = 'Your PIN must be exactly 4 digits.');
      return;
    }

    if (pin != confirmPin) {
      setState(() => _errorMessage = 'PINs do not match.');
      return;
    }

    if (!_agreeToTerms || !_agreeToCreditScoring) {
      setState(() => _errorMessage = 'Please agree to the Terms & Credit Scoring consent.');
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;

    final appState = AppScope.of(context);
    final success = await appState.register(
      fullName: name,
      saId: id,
      phone: phone,
      pin: pin,
    );

    if (success) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Registration failed. Please check your information.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoMoColors.navyBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: MoMoColors.textPrimary, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: MoMoColors.yellow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'FICA REGISTRATION',
                  style: TextStyle(
                    color: MoMoColors.textDark,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Create MoMo Account',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: MoMoColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Register with your South African identity to unlock transparent credit scoring and pre-approved personal loans.',
                style: TextStyle(
                  fontSize: 13,
                  color: MoMoColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: MoMoColors.error.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: MoMoColors.error.withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: MoMoColors.error, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: MoMoColors.error, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Full Legal Name
              _buildInputLabel('Full Legal Name (as on ID)'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _nameController,
                hintText: 'e.g. Nandi Khumalo',
                icon: Icons.person_outline_rounded,
                keyboardType: TextInputType.name,
              ),
              const SizedBox(height: 16),

              // SA ID Number
              _buildInputLabel('South African ID Number (13 Digits)'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _idController,
                hintText: 'e.g. 9406125829081',
                icon: Icons.badge_outlined,
                keyboardType: TextInputType.number,
                maxLength: 13,
              ),
              const SizedBox(height: 16),

              // Mobile Phone Number
              _buildInputLabel('Mobile Phone Number'),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  color: MoMoColors.cardNavy,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: MoMoColors.borderSubtle),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: const BoxDecoration(
                        border: Border(
                          right: BorderSide(color: MoMoColors.borderSubtle),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.flag_rounded, color: MoMoColors.yellow, size: 18),
                          SizedBox(width: 6),
                          Text(
                            '+27',
                            style: TextStyle(
                              color: MoMoColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(color: MoMoColors.textPrimary, fontWeight: FontWeight.w700),
                        decoration: const InputDecoration(
                          hintText: '83 912 3442',
                          hintStyle: TextStyle(color: MoMoColors.textSecondary),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Create PIN
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInputLabel('Create 4-Digit PIN'),
                        const SizedBox(height: 6),
                        _buildTextField(
                          controller: _pinController,
                          hintText: '••••',
                          icon: Icons.lock_outline_rounded,
                          keyboardType: TextInputType.number,
                          maxLength: 4,
                          obscureText: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInputLabel('Confirm PIN'),
                        const SizedBox(height: 6),
                        _buildTextField(
                          controller: _confirmPinController,
                          hintText: '••••',
                          icon: Icons.lock_outline_rounded,
                          keyboardType: TextInputType.number,
                          maxLength: 4,
                          obscureText: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Consent Checkboxes
              _buildCheckboxTile(
                value: _agreeToTerms,
                onChanged: (val) => setState(() => _agreeToTerms = val ?? false),
                text: 'I accept MTN MoMo Terms of Service & FICA Customer Due Diligence.',
              ),
              const SizedBox(height: 10),
              _buildCheckboxTile(
                value: _agreeToCreditScoring,
                onChanged: (val) => setState(() => _agreeToCreditScoring = val ?? false),
                text: 'I consent to automated behavioral credit scoring and credit bureau checks for loan eligibility.',
              ),
              const SizedBox(height: 24),

              // Register CTA Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MoMoColors.yellow,
                    foregroundColor: MoMoColors.textDark,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: MoMoColors.textDark, strokeWidth: 2.5),
                        )
                      : const Text(
                          'Create Account & Get Score',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),

              // Already have account
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Already registered? ',
                      style: TextStyle(color: MoMoColors.textSecondary, fontSize: 13),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        );
                      },
                      child: const Text(
                        'Sign In',
                        style: TextStyle(
                          color: MoMoColors.yellow,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: MoMoColors.textSecondary,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    required TextInputType keyboardType,
    int? maxLength,
    bool obscureText = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: MoMoColors.cardNavy,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MoMoColors.borderSubtle),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        obscureText: obscureText,
        style: const TextStyle(color: MoMoColors.textPrimary, fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          counterText: '',
          hintText: hintText,
          hintStyle: const TextStyle(color: MoMoColors.textSecondary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          prefixIcon: Icon(icon, color: MoMoColors.yellow, size: 20),
        ),
      ),
    );
  }

  Widget _buildCheckboxTile({
    required bool value,
    required ValueChanged<bool?> onChanged,
    required String text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: MoMoColors.yellow,
            checkColor: MoMoColors.textDark,
            side: const BorderSide(color: MoMoColors.borderSubtle),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: MoMoColors.textSecondary,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}
