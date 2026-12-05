
import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About Recipe Explorer'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 65,
                backgroundColor: Colors.orange,
                // ignore: unnecessary_const
                backgroundImage: const AssetImage(
                  'assets/images/student_photo.jpg',
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Recipe Explorer',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Developed by: Bhusal Prabin',
                style: TextStyle(fontSize: 17),
              ),

              const SizedBox(height: 10),

              const Text(
                'Student ID: 2024891036',
                style: TextStyle(fontSize: 17),
              ),

              const SizedBox(height: 10),

              const Text(
                'Department: Global IT Engineering',
                style: TextStyle(fontSize: 17),
              ),

              const SizedBox(height: 10),

              const Text(
                'University: Kyungsung University',
                style: TextStyle(fontSize: 17),
              ),

              const SizedBox(height: 25),

              const Text(
                'A mobile application for discovering '
                'recipes from around the world.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
