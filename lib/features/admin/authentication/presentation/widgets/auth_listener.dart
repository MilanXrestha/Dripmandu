import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quick_cart/features/admin/authentication/presentation/bloc/auth_state.dart';

import '../../../main/presentation/bloc/admin_data_bloc.dart';
import '../bloc/auth_bloc.dart';

/// Listens to authentication state changes and triggers data preloading.
class AuthListener extends StatelessWidget {
  final Widget child;

  const AuthListener({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Preload essential admin data when user authenticates
        if (state.status == AuthStatus.authenticated) {
          context.read<AdminDataBloc>().add(PreloadEssentialDataEvent());
        }
      },
      child: child,
    );
  }
}
