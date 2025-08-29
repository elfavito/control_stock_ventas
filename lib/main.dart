// lib/main.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:proyecto_control_stock/screens/product_list_screen.dart';
import 'package:proyecto_control_stock/screens/sale_history_screen.dart';
import 'package:proyecto_control_stock/screens/sale_screen.dart';
import 'services/sqlite_service.dart';
import 'screens/home_screen.dart';
import 'controllers/product_controller.dart';
import 'controllers/sale_controller.dart';
import '../services/data_storage_service.dart';

import 'package:path/path.dart';
import 'dart:io'; // Necesario para Directory.current
import 'services/notification_service.dart'; // Import the new service

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Get.putAsync<IDataStorageService>(() async {
    IDataStorageService service;

    // Usar SQLiteService
    final String currentDir = Directory.current.path;
    final String databasePath = join(currentDir, 'database');
    final Directory databaseDir = Directory(databasePath);

    if (!await databaseDir.exists()) {
      await databaseDir.create(recursive: true);
    }
    final String finalDbPath = join(databasePath, 'proyecto_control_stock.db');
    service = SQLiteService(customDatabasePath: finalDbPath);
    await service.init(); // Inicializa el servicio seleccionado
    return service; // Devuelve la instancia inicializada a GetX
  }, permanent: true);
  Get.put(NotificationService()); // Register NotificationService
  Get.put(ProductController(
      storageService: Get.find<IDataStorageService>(),
      notificationService: Get.find<NotificationService>()));
  Get.put(SaleController(
      storageService: Get.find<IDataStorageService>(),
      notificationService: Get.find<NotificationService>()));
//todo: buscar beneficios del get.page y el lazy-loading
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      initialRoute: '/',
  getPages: [
    GetPage(name: '/', page: () => const HomeScreen()),
    GetPage(name: '/sales', page: () => SaleScreen()),
    GetPage(name: '/products', page: () => ProductListScreen()),
    GetPage(name: '/history', page: () => SaleHistoryScreen()),
  ],
      color: Colors.amber,
      debugShowCheckedModeBanner: false,
      title: 'Stock Manager',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
    );
  }
}
