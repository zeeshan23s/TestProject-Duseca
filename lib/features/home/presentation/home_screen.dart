import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/application/authentication_notifier.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),

        /// 🔴 Logout button (right corner)
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: authState.isLoading
                ? null
                : () async {
                    await ref.read(authProvider.notifier).signOut();

                    if (context.mounted) {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/sign-in',
                        (_) => false,
                      );
                    }
                  },
          ),
        ],
      ),

      body: authState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (user) => Center(
          child: Text(
            'Welcome ${user?.username ?? ''} 🎉',
            style: const TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }
}
