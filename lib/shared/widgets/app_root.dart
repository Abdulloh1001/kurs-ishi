import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:my_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:my_app/features/auth/presentation/pages/login_page.dart';
import 'package:my_app/features/auth/presentation/pages/splash_page.dart';
import 'package:my_app/shared/widgets/app_shell.dart';

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) {
        return;
      }
      context.read<AuthCubit>().bootstrap();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.splash:
            return const SplashPage();
          case AuthStatus.unauthenticated:
          case AuthStatus.failure:
          case AuthStatus.registrationSuccess:
            return const LoginPage();
          case AuthStatus.loading:
            return const SplashPage();
          case AuthStatus.authenticated:
            return const AppShell();
        }
      },
    );
  }
}
