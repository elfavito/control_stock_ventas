import 'package:get/get.dart';
import 'package:flutter/material.dart'; // Importa Material para FocusNode
import 'package:intl/intl.dart';
// ignore: unused_import
import 'package:proyecto_control_stock/models/product_model.dart';
import '../models/sale_model.dart';
import 'product_controller.dart';
import 'package:uuid/uuid.dart';
import '../services/data_storage_service.dart'; // Importa la interfaz
import '../services/notification_service.dart'; // Import the new service

class SaleController extends GetxController {
  final ProductController productController = Get.find<ProductController>();
  final _uuid = const Uuid();

  late final IDataStorageService _storageService;
  late final NotificationService _notificationService;

  late FocusNode barcodeFocusNode; // Declarar FocusNode

  var currentSaleItems = <SaleItem>[].obs;
  var totalAmount = 0.0.obs;
  var receivedAmount = 0.0.obs;
  var changeAmount = 0.0.obs;

  var salesHistory = <Sale>[].obs;
  var groupedSales = <String, List<Sale>>{}.obs;
  var dailyTotals = <String, double>{}.obs;

  SaleController(
      {required IDataStorageService storageService,
      required NotificationService notificationService})
      : _storageService = storageService,
        _notificationService = notificationService;

  @override
  void onInit() {
    super.onInit();
    _loadSalesHistory();
    ever(currentSaleItems, (_) => _calculateTotal());
    barcodeFocusNode = FocusNode(); // Inicializar FocusNode
  }

  @override
  void onClose() {
    barcodeFocusNode.dispose(); // Desechar FocusNode
    super.onClose();
  }

  void requestBarcodeFocus() {
    barcodeFocusNode.requestFocus();
  }

  Future<void> _loadSalesHistory() async {
    final loadedSales = await _storageService.loadSales();
    salesHistory.assignAll(loadedSales);
    _groupSalesByDay();
  }

  Future<void> _saveSalesHistory() async {
    await _storageService.saveSales(salesHistory.toList());
  }

  void _groupSalesByDay() {
    final newGroupedSales = <String, List<Sale>>{};
    final newDailyTotals = <String, double>{};
    final sortedSales = List<Sale>.from(salesHistory);
    sortedSales.sort((a, b) => b.saleDate.compareTo(a.saleDate));

    for (var sale in sortedSales) {
      final dayKey = DateFormat('yyyy-MM-dd').format(sale.saleDate);
      if (newGroupedSales[dayKey] == null) {
        newGroupedSales[dayKey] = [];
        newDailyTotals[dayKey] = 0.0;
      }
      newGroupedSales[dayKey]!.add(sale);
      newDailyTotals[dayKey] = newDailyTotals[dayKey]! + sale.totalAmount;
    }
    groupedSales.assignAll(newGroupedSales);
    dailyTotals.assignAll(newDailyTotals);
  }

  void addProductToSale(String identifier) {
    Product? product = productController.findProductByBarcode(identifier);
    product ??= productController.findProductById(identifier);

    if (product == null) {
      _notificationService.showError(
          'Error', 'Producto no encontrado por código de barras ni por ID.');
      return;
    }

    // Verificar stock disponible
    final existingItemIndex = currentSaleItems
        .indexWhere((item) => item.productBarcode == product!.barcode);
    int currentQuantityInSale = 0;
    if (existingItemIndex != -1) {
      currentQuantityInSale = currentSaleItems[existingItemIndex].quantity;
    }

    if (product.stock <= currentQuantityInSale) {
      _notificationService.showError(
          'Error', 'No hay suficiente stock de ${product.name}.');
      return;
    }

    if (existingItemIndex != -1) {
      final existingItem = currentSaleItems[existingItemIndex];
      currentSaleItems[existingItemIndex] =
          existingItem.copyWith(quantity: existingItem.quantity + 1);
    } else {
      currentSaleItems.add(SaleItem(
        productId: product.id,
        productName: product.name,
        productBarcode: product.barcode,
        priceAtSale: product.price,
        quantity: 1,
      ));
    }
    _notificationService.showSuccess(
        'Éxito', '${product.name} añadido a la venta.');
  }

  void _calculateTotal() {
    totalAmount.value = currentSaleItems.fold(
        0.0, (sum, item) => sum + (item.priceAtSale * item.quantity));
    _calculateChange();
  }

  void setReceivedAmount(String amount) {
    receivedAmount.value = double.tryParse(amount) ?? 0.0;
    _calculateChange();
  }

  void _calculateChange() {
    changeAmount.value = receivedAmount.value - totalAmount.value;
  }

  var resetTrigger = false.obs;

  void processSale() {
    if (currentSaleItems.isEmpty) {
      _notificationService.showError('Error', 'No hay ítems en la venta.');
      return;
    }
    if (receivedAmount.value < totalAmount.value) {
      _notificationService.showError(
          'Error', 'El monto recibido es insuficiente.');
      return;
    }

    // Decrementar stock de los productos vendidos
    for (var item in currentSaleItems) {
      final product = productController.findProductById(item.productId);
      if (product != null) {
        product.stock -= item.quantity;
        productController.updateProduct(
            product.id,
            product.barcode,
            product.name,
            product.price,
            product.stock,
            product.brand,
            product.details,
            product.minStockAlert);
      }
    }

    final newSale = Sale(
      id: _uuid.v4(),
      saleDate: DateTime.now(),
      items: List.from(currentSaleItems),
      totalAmount: totalAmount.value,
      receivedAmount: receivedAmount.value,
      changeAmount: changeAmount.value,
    );

    salesHistory.add(newSale);
    _saveSalesHistory(); // Guarda la nueva venta
    _groupSalesByDay(); // Actualiza los grupos
    resetSale();
    resetTrigger.value = true; // Trigger the UI to reset controllers
    _notificationService.showSuccess(
        'Venta Exitosa', 'Venta registrada con éxito.');
  }

  void resetSale() {
    currentSaleItems.clear();
    totalAmount.value = 0.0;
    receivedAmount.value = 0.0;
    changeAmount.value = 0.0;
    resetTrigger.value = false; // Reset the trigger
  }

  void removeItemFromSale(String barcode) {
    final index =
        currentSaleItems.indexWhere((item) => item.productBarcode == barcode);
    if (index != -1) {
      final item = currentSaleItems[index];
      if (item.quantity > 1) {
        currentSaleItems[index] = item.copyWith(quantity: item.quantity - 1);
      } else {
        currentSaleItems.removeAt(index);
      }
      _notificationService.showWarning(
          'Actualizado', '${item.productName} cantidad ajustada.');
    } else {
      _notificationService.showError('Error', 'Producto no en la venta.');
    }
  }

  void deleteSaleItemCompletely(String barcode) {
    currentSaleItems.removeWhere((item) => item.productBarcode == barcode);
    _notificationService.showWarning(
        'Eliminado', 'Producto $barcode eliminado de la venta.');
  }
}
