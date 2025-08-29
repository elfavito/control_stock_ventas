import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Control de Stock - Menú Principal'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 280, // Increased width
              height: 80, // Increased height
              child: ElevatedButton.icon(
                onPressed: () => Get.toNamed('/sales'),
                icon: const Icon(Icons.point_of_sale, size: 30), // Increased icon size
                label: const Text('Realizar Venta',
                    style: TextStyle(fontSize: 22)), // Increased font size
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 25), // Increased spacing
            SizedBox(
              width: 280, // Increased width
              height: 80, // Increased height
              child: ElevatedButton.icon(
                onPressed: () => Get.toNamed('/products'),
                icon: const Icon(Icons.category, size: 30), // Increased icon size
                label: const Text('Gestión de Productos',
                    style: TextStyle(fontSize: 22)), // Increased font size
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 25), // Increased spacing
            SizedBox(
              width: 280, // Increased width
              height: 80, // Increased height
              child: ElevatedButton.icon(
                onPressed: () => Get.toNamed('/history'),
                icon: const Icon(Icons.history, size: 30), // Increased icon size
                label: const Text('Historial de Ventas',
                    style: TextStyle(fontSize: 22)), // Increased font size
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
