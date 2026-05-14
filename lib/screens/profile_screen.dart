import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 56,
                  backgroundColor: Color(0xFF2E7D32),
                  child: Text(
                    'ASK',
                    style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text('ACHANKENG SYLVIA KENU', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Student ID: LMUI-24SWE281', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 4),
              const Text('Programme: Software Engineering', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 24),
              const Text('About Me', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              const Text(
                'I’m Called ACHANKENG SYLVIA KENU and level 400 student in the school of Engineering and Technology specifically in software engineering. I enjoy building functional apps and I am working hard to make this semester strong.',
                style: TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 24),
              const Text('My Top 3 Goals', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              _goalTile('1. Attain a 3.8 GPA this semester'),
              const SizedBox(height: 12),
              _goalTile('2. Master programming languages and practical tools'),
              const SizedBox(height: 12),
              _goalTile('3. Build meaningful connections before graduating'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _goalTile(String text) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF2E7D32)),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}
