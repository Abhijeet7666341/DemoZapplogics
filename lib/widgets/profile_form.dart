import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';

import '../models/user.dart';
import '../blocs/profile/profile_bloc.dart';
import '../blocs/profile/profile_event.dart';

class ProfileForm extends StatefulWidget {
  final User user;
  final bool isUpdating;

  const ProfileForm({super.key, required this.user, required this.isUpdating});

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);
    _phoneController = TextEditingController(text: widget.user.phone);
    _bioController = TextEditingController(text: widget.user.bio ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Avatar Section
        Center(
          child: Stack(
            children: [
              CircleAvatar(
                radius: 60,
                backgroundImage: widget.user.avatar != null ? _getImageProvider(widget.user.avatar!) : null,
                child: widget.user.avatar == null ? const Icon(Icons.person, size: 60) : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                  child: IconButton(
                    icon: const Icon(Icons.camera_alt, color: Colors.white),
                    onPressed: widget.isUpdating ? null : _pickImage,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Form Fields
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: 'Name',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
            prefixIcon: Icon(Icons.person, color: Colors.grey),
          ),
          enabled: !widget.isUpdating,
        ),
        const SizedBox(height: 16),

        TextField(
          controller: _emailController,
          decoration: InputDecoration(
            labelText: 'Email',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
            prefixIcon: Icon(Icons.email, color: Colors.grey),
          ),
          keyboardType: TextInputType.emailAddress,
          enabled: !widget.isUpdating,
        ),
        const SizedBox(height: 16),

        TextField(
          controller: _phoneController,
          decoration: InputDecoration(
            labelText: 'Phone',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
            prefixIcon: Icon(Icons.phone, color: Colors.grey),
          ),
          keyboardType: TextInputType.phone,
          enabled: !widget.isUpdating,
        ),
        const SizedBox(height: 16),

        TextField(
          controller: _bioController,
          decoration: InputDecoration(
            labelText: 'Bio',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
            prefixIcon: Icon(Icons.description, color: Colors.grey),
          ),
          maxLines: 3,
          enabled: !widget.isUpdating,
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ButtonStyle(backgroundColor: WidgetStatePropertyAll(Colors.blue)),
            onPressed: widget.isUpdating ? null : _updateProfile,
            child: widget.isUpdating
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                      SizedBox(width: 12),
                      Text('Updating...'),
                    ],
                  )
                : const Text('Update Profile', style: TextStyle(color: Colors.white)),
          ),
        ),
      ],
    );
  }

  void _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null && context.mounted) {
      context.read<ProfileBloc>().add(UpdateAvatar(pickedFile.path));
    }
  }

  void _updateProfile() {
    final updatedUser = widget.user.copyWith(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      bio: _bioController.text.trim().isEmpty ? null : _bioController.text.trim(),
    );

    context.read<ProfileBloc>().add(UpdateProfile(updatedUser));
  }

  ImageProvider? _getImageProvider(String imagePath) {
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      // Network image
      return CachedNetworkImageProvider(imagePath);
    } else {
      // Local file image
      return FileImage(File(imagePath));
    }
  }
}
