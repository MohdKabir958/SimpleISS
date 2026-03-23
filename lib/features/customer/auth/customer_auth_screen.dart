import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'customer_auth_provider.dart';
import '../../../core/theme/app_colors.dart';

class CustomerAuthScreen extends ConsumerStatefulWidget {
  final String? slug;
  final String? tableId;
  final bool isSignup;

  const CustomerAuthScreen({
    super.key,
    this.slug,
    this.tableId,
    required this.isSignup,
  });

  @override
  ConsumerState<CustomerAuthScreen> createState() => _CustomerAuthScreenState();
}

class _CustomerAuthScreenState extends ConsumerState<CustomerAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      if (widget.isSignup) {
        await ref.read(customerAuthStateProvider.notifier).signup(
              name: _nameCtrl.text.trim(),
              email: _emailCtrl.text.trim(),
              password: _passCtrl.text,
            );
      } else {
        await ref.read(customerAuthStateProvider.notifier).login(
              email: _emailCtrl.text.trim(),
              password: _passCtrl.text,
            );
      }
      if (!mounted) return;
      if (widget.slug != null && widget.tableId != null) {
        context.go('/r/${widget.slug}/t/${widget.tableId}');
      } else {
        context.go('/scan');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(customerAuthStateProvider).isLoading;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
        title: Text(widget.isSignup ? 'Customer Signup' : 'Customer Login'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.isSignup) ...[
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator: (v) => (v == null || v.trim().length < 2) ? 'Enter valid name' : null,
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) => (v == null || !v.contains('@')) ? 'Enter valid email' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                    validator: (v) => (v == null || v.length < 8) ? 'Min 8 chars' : null,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: loading ? null : _submit,
                      child: loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(widget.isSignup ? 'Sign up & continue' : 'Login & continue'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      final next = widget.isSignup ? 'login' : 'signup';
                      if (widget.slug != null && widget.tableId != null) {
                        context.go('/r/${widget.slug}/t/${widget.tableId}/auth/$next');
                      } else {
                        context.go('/customer/auth/$next');
                      }
                    },
                    child: Text(widget.isSignup
                        ? 'Already have an account? Login'
                        : 'New customer? Create account'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

