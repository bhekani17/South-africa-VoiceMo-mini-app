import 'package:flutter/material.dart';
import '../../theme/momo_theme.dart';
import '../../state/app_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController(text: '27761000001');
  bool _isLoading = false;
  String? _errorMessage;

  final List<Map<String, String>> _demoAccounts = [
    {'name': '1. Thabo Nkosi (PRIME 870 • R15,000 Cap)', 'phone': '27788033288'},
    {'name': '2. Nomsa Dlamini (THRIVE 660 • R3,000 Cap)', 'phone': '27761000001'},
    {'name': '3. Sipho Mahlangu (START 310 • Health Mode)', 'phone': '27834000001'},
    {'name': '4. Zanele Mokoena (New MoMo Account)', 'phone': '27726000001'},
  ];

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final appState = AppScope.of(context);
    final errorMsg = await appState.momoSSOLogin(_phoneController.text.trim());

    if (!mounted) return;

    if (errorMsg == null) {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = errorMsg;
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
                  'MOCREDIT',
                  style: TextStyle(
                    color: MoMoColors.textDark,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Connect with MoMo',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: MoMoColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Enter your MTN mobile number. Your MoMo account is your identity — no PIN or password needed.',
                style: TextStyle(
                  fontSize: 13,
                  color: MoMoColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 28),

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
                const SizedBox(height: 20),
              ],

              // Dropdown for demo accounts
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: MoMoColors.cardNavy,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: MoMoColors.yellow.withOpacity(0.5)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    hint: const Text('Select a Demo Account', style: TextStyle(color: MoMoColors.yellow)),
                    dropdownColor: MoMoColors.cardNavy,
                    icon: const Icon(Icons.arrow_drop_down, color: MoMoColors.yellow),
                    value: _demoAccounts.any((a) => a['phone'] == _phoneController.text) ? _phoneController.text : null,
                    items: _demoAccounts.map((account) {
                      return DropdownMenuItem<String>(
                        value: account['phone'],
                        child: Text(
                          account['name']!,
                          style: const TextStyle(color: MoMoColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _phoneController.text = val;
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Mobile Phone Number',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: MoMoColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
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
                        border: Border(right: BorderSide(color: MoMoColors.borderSubtle)),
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
                        onSubmitted: (_) => _handleLogin(),
                        decoration: const InputDecoration(
                          hintText: '82 123 4567',
                          hintStyle: TextStyle(color: MoMoColors.textSecondary),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MoMoColors.yellow,
                    foregroundColor: MoMoColors.textDark,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: MoMoColors.textDark, strokeWidth: 2.5),
                        )
                      : const Text(
                          'Connect with MoMo',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 0.3),
                        ),
                ),
              ),
              const SizedBox(height: 24),

              Center(
                child: Text(
                  'No registration needed — your MTN MoMo account is your identity.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: MoMoColors.textSecondary.withOpacity(0.7),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

