import 'package:flutter/material.dart';

class TransportDetailsScreen extends StatelessWidget {
  const TransportDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transport Details'),
      ),
      body: const Center(
        child: Text(
          'Coming Soon',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
