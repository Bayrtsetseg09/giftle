import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../widgets/giftly_wordmark.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.onAuthChanged});

  final VoidCallback onAuthChanged;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool isRegistering = false;
  bool isLoading = false;
  bool hidePassword = true;
  String? errorMessage;

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      if (isRegistering) {
        await ApiService.register(
          username: _username.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
        );
      } else {
        await ApiService.login(
          username: _username.text.trim(),
          password: _password.text,
        );
      }
      if (mounted) {
        setState(() {});
        widget.onAuthChanged();
      }
    } catch (error) {
      if (mounted) setState(() => errorMessage = _friendlyError(error));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString().toLowerCase();
    if (message.contains('нэвтрэх нэр эсвэл нууц үг')) {
      return 'Нэвтрэх нэр эсвэл нууц үг буруу байна.';
    }
    if (message.contains('email') && (message.contains('already') || message.contains('exists') || message.contains('бүртгэл'))) {
      return 'Энэ и-мэйлээр бүртгэл үүссэн байна.';
    }
    if (message.contains('password') || message.contains('нууц үг')) {
      return 'Нууц үгээ шалгаад дахин оролдоно уу. Бүртгүүлэх бол өөрийн хүчтэй нууц үг сонгоорой.';
    }
    if (message.contains('socket') || message.contains('connection') || message.contains('timed out')) {
      return 'Сервертэй холбогдож чадсангүй. Серверээ асаагаад дахин оролдоно уу.';
    }
    return 'Бүртгэл эсвэл нэвтрэх мэдээллээ шалгаад дахин оролдоно уу.';
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ApiService.currentUser;
    return Scaffold(
      appBar: AppBar(title: const GiftlyAppBarTitle(title: 'Миний бүртгэл')),
      body: currentUser != null
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Card(
                  margin: const EdgeInsets.all(24),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircleAvatar(
                        radius: 32,
                        child: Icon(Icons.person, size: 34),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        currentUser.username,
                        style: const TextStyle(
                          fontFamily: 'serif',
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (currentUser.email.isNotEmpty) Text(currentUser.email),
                      const SizedBox(height: 8),
                      const Text('Амжилттай нэвтэрлээ.'),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            await ApiService.logout();
                          } catch (error) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Серверээс гарах үед алдаа гарлаа: $error',
                                  ),
                                ),
                              );
                            }
                          } finally {
                            if (mounted) {
                              setState(() {});
                              widget.onAuthChanged();
                            }
                          }
                        },
                        icon: const Icon(Icons.logout),
                        label: const Text('Гарах'),
                      ),
                    ],
                    ),
                  ),
                ),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                const SizedBox(height: 16),
                const Icon(
                  Icons.card_giftcard,
                  size: 44,
                  color: Color(0xFF941D27),
                ),
                const SizedBox(height: 8),
                Text(
                  isRegistering ? 'Giftly-д нэгдээрэй' : 'Giftly-д тавтай морил',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'serif',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 20),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('Нэвтрэх'),
                      icon: Icon(Icons.login),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('Бүртгүүлэх'),
                      icon: Icon(Icons.person_add_alt_1),
                    ),
                  ],
                  selected: {isRegistering},
                  onSelectionChanged: (selection) => setState(() {
                    isRegistering = selection.first;
                    errorMessage = null;
                  }),
                ),
                const SizedBox(height: 18),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _username,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Нэвтрэх нэр',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'Нэвтрэх нэрээ оруулна уу.'
                            : null,
                      ),
                      if (isRegistering) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'И-мэйл (заавал биш)',
                            prefixIcon: Icon(Icons.email_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty)
                              return null;
                            return value.contains('@')
                                ? null
                                : 'И-мэйл хаягаа шалгана уу.';
                          },
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password,
                        obscureText: hidePassword,
                        textInputAction: isRegistering
                            ? TextInputAction.next
                            : TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: 'Нууц үг',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => hidePassword = !hidePassword),
                            icon: Icon(
                              hidePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                          ),
                          border: const OutlineInputBorder(),
                        ),
                        onFieldSubmitted: (_) {
                          if (!isRegistering) _submit();
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Нууц үгээ оруулна уу.';
                          if (isRegistering && value.length < 8)
                            return 'Нууц үг 8-аас доошгүй тэмдэгт байна.';
                          return null;
                        },
                      ),
                      if (isRegistering) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _confirmPassword,
                          obscureText: hidePassword,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: const InputDecoration(
                            labelText: 'Нууц үг давтах',
                            prefixIcon: Icon(Icons.lock_reset),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) => value != _password.text
                              ? 'Нууц үг таарахгүй байна.'
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCE9E6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      errorMessage!,
                      style: const TextStyle(color: Color(0xFF941D27)),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: isLoading ? null : _submit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(isRegistering ? 'Бүртгүүлэх' : 'Нэвтрэх'),
                  ),
                ),
                  ],
                ),
              ),
            ),
    );
  }
}
