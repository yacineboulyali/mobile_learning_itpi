import 'package:flutter/material.dart';

class ImageTestScreen extends StatelessWidget {
  const ImageTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Test Images')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildImageTest('assets/images/developers/dev1.png'),
          _buildImageTest('assets/images/developers/dev2.png'),
          _buildImageTest('assets/images/developers/dev3.png'),
          _buildImageTest('assets/images/developers/dev4.png'),
          _buildImageTest('assets/images/developers/dev5.png'),
          _buildImageTest('assets/images/developers/dev6.png'),
        ],
      ),
    );
  }

  Widget _buildImageTest(String path) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(path, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 8),
            Image.asset(
              path,
              height: 100,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 100,
                  color: Colors.red[100],
                  child: Center(child: Text('Error: $error')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
