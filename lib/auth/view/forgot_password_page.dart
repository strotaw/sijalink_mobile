import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/responsive.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.customerBlue, AppColors.primary],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  context.rs(12),
                  context.rs(8),
                  context.rs(20),
                  context.rs(16),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'SijaLink',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SizedBox(width: context.rs(48)),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.customerPanel,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(context.rs(30)),
                      bottom: const Radius.circular(50),
                    ),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    context.rs(24),
                    context.rs(38),
                    context.rs(24),
                    context.rs(24),
                  ),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      children: [
                        Container(
                          width: context.rs(72),
                          height: context.rs(72),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(context.rs(24)),
                          ),
                          child: Icon(
                            Icons.lock_reset_rounded,
                            color: AppColors.customerNavy,
                            size: context.rs(36),
                          ),
                        ),
                        SizedBox(height: context.rs(24)),
                        Text(
                          'Lupa kata sandi?',
                          style: TextStyle(
                            color: AppColors.customerNavy,
                            fontSize: context.rs(26),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: context.rs(8)),
                        Text(
                          'Masukkan email akun Anda untuk memulai pemulihan kata sandi.',
                          style: TextStyle(
                            color: AppColors.textGrey,
                            fontSize: context.rs(14),
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: context.rs(28)),
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          autocorrect: false,
                          onChanged: (_) {
                            if (_submitted) setState(() => _submitted = false);
                          },
                          decoration: const InputDecoration(
                            hintText: 'Email terdaftar',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (value) {
                            final email = value?.trim() ?? '';
                            if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                .hasMatch(email)) {
                              return 'Masukkan alamat email yang valid';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: context.rs(18)),
                        if (_submitted) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.warningBg,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  color: AppColors.warning,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Email sudah diperiksa. Pengiriman tautan pemulihan akan aktif setelah layanan akun terhubung.',
                                    style: TextStyle(
                                      color: AppColors.textDark,
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: context.rs(14)),
                        ],
                        ElevatedButton(
                          onPressed: () {
                            if (!_formKey.currentState!.validate()) return;
                            FocusScope.of(context).unfocus();
                            setState(() => _submitted = true);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.customerNavy,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Kirim instruksi pemulihan'),
                        ),
                        SizedBox(height: context.rs(16)),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Kembali ke login'),
                        ),
                      ],
                    ),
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
