import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

InputDecoration authDecoration(String label, IconData icon) {
  return InputDecoration(labelText: label, prefixIcon: Icon(icon, size: 20));
}

class AuthScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? footer;
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 800;
    return Scaffold(
      backgroundColor: compact ? Colors.white : AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 20 : 32,
              vertical: compact ? 28 : 40,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: compact
                  ? _AuthForm(
                      title: title,
                      subtitle: subtitle,
                      compact: true,
                      child: child,
                      footer: footer,
                    )
                  : SizedBox(
                      height: MediaQuery.sizeOf(context).height < 690
                          ? 610
                          : MediaQuery.sizeOf(context).height - 80,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 610),
                              padding: const EdgeInsets.all(48),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(16),
                                ),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const _AuthBrand(),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 3,
                                        decoration: BoxDecoration(
                                          color: AppColors.red,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 22),
                                      const Text(
                                        'Your academic journey,\nin one place.',
                                        style: TextStyle(
                                          color: AppColors.text,
                                          fontSize: 34,
                                          height: 1.2,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      const Text(
                                        'Access academic results and manage your portal account securely.',
                                        style: TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 16,
                                          height: 1.55,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Text(
                                    'HIBMAT  ·  Academic Results Portal',
                                    style: TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 610),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 48,
                                vertical: 38,
                              ),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.horizontal(
                                  right: Radius.circular(16),
                                ),
                                border: Border(
                                  top: BorderSide(color: AppColors.border),
                                  right: BorderSide(color: AppColors.border),
                                  bottom: BorderSide(color: AppColors.border),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Center(
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 390,
                                        ),
                                        child: _AuthForm(
                                          title: title,
                                          subtitle: subtitle,
                                          compact: false,
                                          child: child,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (footer != null)
                                    Center(
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 390,
                                        ),
                                        child: footer,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthForm extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final bool compact;
  final Widget? footer;

  const _AuthForm({
    required this.title,
    required this.subtitle,
    required this.child,
    required this.compact,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (compact) ...[const _AuthBrand(), const SizedBox(height: 34)],
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 7),
        Text(subtitle, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 26),
        child,
        if (footer != null) ...[const SizedBox(height: 12), footer!],
      ],
    );
  }
}

class _AuthBrand extends StatelessWidget {
  const _AuthBrand();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _AuthMark(),
        SizedBox(width: 11),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'HIBMAT',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
            Text(
              'ACADEMIC PORTAL',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AuthMark extends StatelessWidget {
  const _AuthMark();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/hibmat_logo.png',
      width: 42,
      height: 42,
      fit: BoxFit.contain,
    );
  }
}
