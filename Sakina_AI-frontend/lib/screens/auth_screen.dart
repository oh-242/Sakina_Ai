import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../services/app_state.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _showServerSettings = false;
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _urlController = TextEditingController();

  DateTime? _birthdate;
  String _sex = 'MALE';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appState = context.read<AppState>();
      if (_urlController.text.isEmpty) {
        _urlController.text = appState.baseUrl;
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_isLogin && _birthdate == null) {
      _showError(AppLocalizations.of(context).get('pleaseSelectBirthdate'));
      return;
    }

    final appState = context.read<AppState>();
    await appState.setBaseUrl(_urlController.text.trim());

    String? error;

    if (_isLogin) {
      error = await appState.login(
        _usernameController.text.trim(),
        _passwordController.text,
      );
    } else {
      error = await appState.register(
        name: _nameController.text.trim(),
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        birthdate: DateFormat('yyyy-MM-dd').format(_birthdate!),
        sex: _sex,
      );
    }

    if (error != null && mounted) {
      _showError(error);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _pickBirthdate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1950),
      lastDate: now.subtract(const Duration(days: 365 * 16)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme,
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _birthdate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appState = context.watch<AppState>();
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 40),
                  Icon(
                    Icons.auto_awesome,
                    size: 48,
                    color: primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.get('sakinaAi'),
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.get('yourDigitalTwinForMentalWellness'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                   const SizedBox(height: 40),

                   // Server URL settings
                   _buildServerSettings(appState.baseUrl, isDark, primary),

                   if (_isLogin) ..._buildLoginFields(isDark, primary),
                  if (!_isLogin) ..._buildRegisterFields(isDark, primary),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: appState.busy ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Theme.of(context).colorScheme.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                        shadowColor: primary.withValues(alpha: 0.3),
                      ),
                      child: appState.busy
                          ? SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Theme.of(context).colorScheme.surface,
                              ),
                            )
                          : Text(
                              _isLogin ? l10n.get('signIn') : l10n.get('createAccount'),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isLogin = !_isLogin;
                        _formKey.currentState?.reset();
                      });
                    },
                    child: Text(
                      _isLogin
                          ? l10n.get('dontHaveAccount')
                          : l10n.get('alreadyHaveAccount'),
                      style: TextStyle(color: primary),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildLoginFields(bool isDark, Color primary) {
    final l10n = AppLocalizations.of(context);
    return [
      _buildTextField(
        controller: _usernameController,
        label: l10n.get('username'),
        icon: Icons.person_outline,
        validator: (v) => (v == null || v.trim().isEmpty) ? l10n.get('required') : null,
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _passwordController,
        label: l10n.get('password'),
        icon: Icons.lock_outline,
        obscure: _obscurePassword,
        validator: (v) => (v == null || v.isEmpty) ? l10n.get('required') : null,
        suffix: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_off : Icons.visibility,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            size: 20,
          ),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
      ),
    ];
  }

  List<Widget> _buildRegisterFields(bool isDark, Color primary) {
    final l10n = AppLocalizations.of(context);
    return [
      _buildTextField(
        controller: _nameController,
        label: l10n.get('fullName'),
        icon: Icons.person_outline,
        validator: (v) {
          if (v == null || v.trim().isEmpty) return l10n.get('required');
          if (v.trim().length < 2) return l10n.get('atLeast2Chars');
          return null;
        },
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _usernameController,
        label: l10n.get('username'),
        icon: Icons.alternate_email,
        validator: (v) {
          if (v == null || v.trim().isEmpty) return l10n.get('required');
          if (v.trim().length < 3) return l10n.get('atLeast3Chars');
          if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(v.trim())) return l10n.get('alphanumericOnly');
          return null;
        },
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _emailController,
        label: l10n.get('email'),
        icon: Icons.email_outlined,
        keyboardType: TextInputType.emailAddress,
        validator: (v) {
          if (v == null || v.trim().isEmpty) return l10n.get('required');
          if (!v.contains('@') || !v.contains('.')) return l10n.get('invalidEmail');
          return null;
        },
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _passwordController,
        label: l10n.get('password'),
        icon: Icons.lock_outline,
        obscure: _obscurePassword,
        validator: (v) {
          if (v == null || v.isEmpty) return l10n.get('required');
          if (v.length < 8) return l10n.get('atLeast8Chars');
          return null;
        },
        suffix: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_off : Icons.visibility,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            size: 20,
          ),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _confirmPasswordController,
        label: l10n.get('confirmPassword'),
        icon: Icons.lock_outline,
        obscure: true,
        validator: (v) {
          if (v == null || v.isEmpty) return l10n.get('required');
          if (v != _passwordController.text) return l10n.get('passwordsDontMatch');
          return null;
        },
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: _buildDatePickerField(primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildSexDropdown(isDark),
          ),
        ],
      ),
    ];
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    bool obscure = false,
    TextInputType? keyboardType,
    Widget? suffix,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        ),
        prefixIcon: Icon(icon, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
        suffixIcon: suffix,
        filled: true,
        fillColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
        ),
      ),
    );
  }

  Widget _buildDatePickerField(Color primary) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    return InkWell(
      onTap: _pickBirthdate,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.get('birthdate'),
          labelStyle: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
          prefixIcon: Icon(Icons.cake_outlined, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
          filled: true,
          fillColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1),
            ),
          ),
        ),
          child: Text(
          _birthdate != null ? DateFormat('yyyy-MM-dd').format(_birthdate!) : l10n.get('select'),
          style: TextStyle(
            color: _birthdate != null ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }

  Widget _buildSexDropdown(bool isDark) {
    final l10n = AppLocalizations.of(context);
    return DropdownButtonFormField<String>(
      initialValue: _sex,
      decoration: InputDecoration(
        labelText: l10n.get('sex'),
        labelStyle: TextStyle(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        ),
        prefixIcon: Icon(Icons.people_outline, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
        filled: true,
        fillColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1),
          ),
        ),
      ),
      dropdownColor: Theme.of(context).scaffoldBackgroundColor,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      items: [
        DropdownMenuItem(value: 'MALE', child: Text(l10n.get('male'))),
        DropdownMenuItem(value: 'FEMALE', child: Text(l10n.get('female'))),
      ],
      onChanged: (v) {
        if (v != null) setState(() => _sex = v);
      },
    );
  }

  Widget _buildServerSettings(String currentUrl, bool isDark, Color primary) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        InkWell(
          onTap: () => setState(() => _showServerSettings = !_showServerSettings),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.dns_outlined,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.get('server'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  _showServerSettings ? Icons.expand_less : Icons.expand_more,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ),
        if (_showServerSettings) ...[
          const SizedBox(height: 8),
          _buildTextField(
            controller: _urlController,
            label: l10n.get('serverUrl'),
            icon: Icons.link,
            keyboardType: TextInputType.url,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return l10n.get('required');
              final trimmed = v.trim();
              if (!trimmed.contains(':')) return l10n.get('includePort');
              return null;
            },
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
