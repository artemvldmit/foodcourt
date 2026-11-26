import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:foodcourt_bacalov/state/food_state.dart';
import 'package:foodcourt_bacalov/theme/colors.dart';
import 'package:foodcourt_bacalov/theme/theme.dart';
import 'package:foodcourt_bacalov/widgets/fade_in_up.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController(text: 'bacalov@demo.md');
  final pass = TextEditingController(text: 'demo123');
  bool reg = false, hide = true;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    pass.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final s = context.read<FoodState>();
    await s.login(email.text.trim(), pass.text, name: name.text, register: reg);
    if (mounted && s.error == null) context.go('/menu');
  }

  Widget segment(String label, bool selected, VoidCallback onTap) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
          boxShadow: selected ? cardShadow : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: selected ? ink : muted,
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext c) {
    final s = c.watch<FoodState>();
    void setMode(bool r) {
      if (r == reg) return;
      s.clearError();
      setState(() => reg = r);
    }

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 330,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [greenDark, green, Color(0xff4b9670)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(40),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    children: [
                      FadeInUp(
                        child: Container(
                          width: 84,
                          height: 84,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Text(
                            '🍱',
                            style: TextStyle(fontSize: 44),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'FoodCourt',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Обед из столовой кампуса — без очереди',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.82),
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 28),
                      FadeInUp(
                        index: 2,
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 30,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Form(
                            key: form,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xfff1eee6),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    children: [
                                      segment(
                                        'Вход',
                                        !reg,
                                        () => setMode(false),
                                      ),
                                      segment(
                                        'Регистрация',
                                        reg,
                                        () => setMode(true),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 260),
                                  curve: Curves.easeOutCubic,
                                  child:
                                      reg
                                          ? Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 12,
                                            ),
                                            child: TextFormField(
                                              controller: name,
                                              textCapitalization:
                                                  TextCapitalization.words,
                                              textInputAction:
                                                  TextInputAction.next,
                                              decoration: const InputDecoration(
                                                labelText: 'Имя',
                                                prefixIcon: Icon(
                                                  Icons.person_outline,
                                                ),
                                              ),
                                              validator:
                                                  (v) =>
                                                      (v ?? '').trim().isEmpty
                                                          ? 'Введите имя'
                                                          : null,
                                            ),
                                          )
                                          : const SizedBox(
                                            width: double.infinity,
                                          ),
                                ),
                                TextFormField(
                                  controller: email,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: Icon(Icons.mail_outline),
                                  ),
                                  validator:
                                      (v) =>
                                          RegExp(
                                                r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                              ).hasMatch((v ?? '').trim())
                                              ? null
                                              : 'Введите корректный email',
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: pass,
                                  obscureText: hide,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => submit(),
                                  decoration: InputDecoration(
                                    labelText: 'Пароль',
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    suffixIcon: IconButton(
                                      onPressed:
                                          () => setState(() => hide = !hide),
                                      icon: Icon(
                                        hide
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  validator:
                                      (v) =>
                                          (v ?? '').length < 6
                                              ? 'Минимум 6 символов'
                                              : null,
                                ),
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 220),
                                  child:
                                      s.error == null
                                          ? const SizedBox(
                                            width: double.infinity,
                                          )
                                          : Container(
                                            margin: const EdgeInsets.only(
                                              top: 14,
                                            ),
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: const Color(0xffffeceb),
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.error_outline,
                                                  color: Color(0xffc23b3b),
                                                  size: 20,
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    s.error!,
                                                    style: const TextStyle(
                                                      color: Color(0xff9b2c2c),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                ),
                                const SizedBox(height: 20),
                                FilledButton(
                                  onPressed: s.loading ? null : submit,
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 200),
                                    child:
                                        s.loading
                                            ? const SizedBox(
                                              key: ValueKey('loading'),
                                              width: 22,
                                              height: 22,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.5,
                                                color: Colors.white,
                                              ),
                                            )
                                            : Text(
                                              reg ? 'Создать аккаунт' : 'Войти',
                                              key: ValueKey(reg),
                                            ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.circle,
                            size: 8,
                            color: s.usesServer ? green : accent,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              s.usesServer
                                  ? 'Подключено к серверу'
                                  : 'Демо-режим: подойдут любые данные',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
