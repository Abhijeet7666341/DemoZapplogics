import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/profile/profile_bloc.dart';
import '../blocs/profile/profile_state.dart';
import '../blocs/profile/profile_event.dart';
import '../widgets/profile_form.dart';
import '../widgets/network_status_banner.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          return Column(
            children: [
              if (state is ProfileLoaded && state.isOffline)
                const NetworkStatusBanner(message: 'Offline - Changes will sync when connected'),

              Expanded(child: _buildContent(context, state)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, ProfileState state) {
    if (state is ProfileLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is ProfileError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: ${state.message}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            if (state.canRetry)
              ElevatedButton(
                onPressed: () => context.read<ProfileBloc>().add(RetryProfileLoad()),
                child: const Text('Retry'),
              ),
          ],
        ),
      );
    }

    if (state is ProfileLoaded || state is ProfileUpdating) {
      final user = state is ProfileLoaded ? (state as ProfileLoaded).user : (state as ProfileUpdating).user;
      final isUpdating = state is ProfileUpdating;

      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ProfileForm(user: user, isUpdating: isUpdating),
      );
    }

    return Container();
  }
}
