import 'dart:io';
import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  final File? profileImage;
  final VoidCallback onPickImage;
  
  // Parameter yang akan menerima data dari Dashboard
  final String username; 
  final String email;

  const ProfilePage({
    super.key, 
    required this.profileImage, 
    required this.onPickImage,
    required this.username,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildProfilePicture(),
          const SizedBox(height: 35),
          // Menampilkan Username Dinamis
          Text(
            username,
            style: const TextStyle(
              fontFamily: 'Poppins', 
              fontSize: 26, 
              fontWeight: FontWeight.w900, 
              color: Color(0xFF4A2C2A)
            ),
          ),
          // Menampilkan Email Dinamis
          Text(
            email,
            style: const TextStyle(
              fontFamily: 'Poppins', 
              fontSize: 16, 
              color: Colors.blueGrey, 
              fontWeight: FontWeight.w500
            ),
          ),
          const SizedBox(height: 100), 
        ],
      ),
    );
  }

  Widget _buildProfilePicture() {
    return Stack(
      children: [
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFFF8C00), width: 4),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withAlpha(30), 
                blurRadius: 15, 
                offset: const Offset(0, 8)
              )
            ],
          ),
          child: CircleAvatar(
            backgroundColor: const Color(0xFFFFFBF8),
            backgroundImage: profileImage != null ? FileImage(profileImage!) : null,
            child: profileImage == null 
                ? const Icon(Icons.person, size: 90, color: Color(0xFFFF8C00)) 
                : null,
          ),
        ),
        Positioned(
          bottom: 2,
          right: 2,
          child: GestureDetector(
            onTap: onPickImage,
            child: const CircleAvatar(
              backgroundColor: Color(0xFFFF8C00),
              radius: 22,
              child: Icon(Icons.camera_alt, color: Colors.white, size: 22),
            ),
          ),
        ),
      ],
    );
  }
}