import 'package:flutter/material.dart';
import '../services/auth/auth_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final AuthService authService = AuthService();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthStateLoggedIn) {
          Navigator.pushReplacementNamed(context, '/notes');
        }

        if (state is AuthStateLoggedOut) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Login Failed")));
        }

        if (state is AuthStateLoading) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Loading...")));
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text("Login")),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: "Email"),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password"),
              ),
              const SizedBox(height: 20),

              // LOGIN CARA LAMA
              ElevatedButton(
                onPressed: () async {
                  try {
                    final user = await authService.login(
                      email: emailController.text.trim(),
                      password: passwordController.text.trim(),
                    );

                    if (user != null && user.emailVerified) {
                      Navigator.pushReplacementNamed(context, '/notes');
                    } else {
                      Navigator.pushReplacementNamed(context, '/verify-email');
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Login Failed")),
                    );
                  }
                },
                child: const Text("Login"),
              ),

              // LOGIN BLOC
              TextButton(
                onPressed: () {
                  context.read<AuthBloc>().add(
                    AuthEventLogin(
                      emailController.text.trim(),
                      passwordController.text.trim(),
                    ),
                  );
                },
                child: const Text("Login (Bloc)"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
