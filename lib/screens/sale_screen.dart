// lib/screens/sale_screen.dart (Actualizado)

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/sale_controller.dart';
import '../widgets/calculation_row.dart'; // Import the new widget

class SaleScreen extends StatelessWidget {
  SaleScreen({super.key});

  final SaleController saleController = Get.find<SaleController>();
  final TextEditingController barcodeInputController = TextEditingController();
  final TextEditingController receivedAmountController =
      TextEditingController(text: '0.00');

  @override
  Widget build(BuildContext context) {
    // Oye, cuando termines de dibujar este frame en la pantalla
    // y todos los widgets estén completamente construidos y listos, por favor, ejecuta esta función".
    WidgetsBinding.instance.addPostFrameCallback((_) {
      saleController.requestBarcodeFocus();
      //asegura que el foco del campo de texto de código de barras se solicite después de que la pantalla se haya construido por completo.
    });

    ever(saleController.resetTrigger, (bool reset) {
      if (reset) {
        barcodeInputController.clear();
        receivedAmountController.text = '0.00';
        saleController.resetTrigger.value =
            false; // Reset the trigger after handling
        saleController.requestBarcodeFocus(); // Request focus again after reset
      }
    });
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terminal de Venta', style: TextStyle(fontSize: 22)),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        actions: const [
          IconButton(
            icon: Icon(Icons.refresh, size: 30),
            onPressed: null, // Will be handled by the controller
            tooltip: 'Nueva Venta',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              style: const TextStyle(fontSize: 18),
              controller: barcodeInputController,
              focusNode: saleController.barcodeFocusNode, // Associate FocusNode
              decoration: InputDecoration(
                labelText: 'Código de Barras / Producto',
                labelStyle: const TextStyle(fontSize: 18),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add_shopping_cart, size: 30),
                  onPressed: () {
                    saleController
                        .addProductToSale(barcodeInputController.text.trim());
                    barcodeInputController
                        .clear(); // Limpiar el campo después de añadir
                    saleController.requestBarcodeFocus(); // Request focus again
                  },
                ),
              ),
              keyboardType:
                  TextInputType.number, // Para facilitar la entrada de números
              onSubmitted: (value) {
                saleController.addProductToSale(value.trim());
                barcodeInputController.clear();
                saleController.requestBarcodeFocus(); // Request focus again
              },
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Obx(
                () {
                  if (saleController.currentSaleItems.isEmpty) {
                    return const Center(
                        child: Text('No hay productos en esta venta.', style: TextStyle(fontSize: 18)));
                  }
                  return ListView.builder(
                    itemCount: saleController.currentSaleItems.length,
                    itemBuilder: (context, index) {
                      final item = saleController.currentSaleItems[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6.0),
                        child: ListTile(
                          title: Text(
                            '${item.productName} (x${item.quantity})',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Cód: ${item.productBarcode} - Precio Unit: ${item.priceAtSale.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 16),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                (item.priceAtSale * item.quantity).toStringAsFixed(2),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.remove_circle,
                                  color: Colors.red,
                                  size: 35,
                                ),
                                onPressed: () => saleController
                                    .removeItemFromSale(item.productBarcode),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Obx(() => CalculationRow(
                      label: 'TOTAL',
                      value: saleController.totalAmount.value,
                      color: Colors.black, fontSize: 22)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Expanded(
                          child: Text('RECIBIDO',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  color: Colors.blue))),
                      Expanded(
                        child: TextField(
                          controller: receivedAmountController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: Colors.blue),
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                                vertical: 12.0, horizontal: 8.0), // Increased padding
                          ),
                          onChanged: (value) =>
                              saleController.setReceivedAmount(value),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Obx(() => CalculationRow(
                      label: 'VUELTO',
                      value: saleController.changeAmount.value,
                      color: Colors.purple, fontSize: 22)),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      saleController.processSale();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 20), // Increased padding
                    ),
                    child: const Text('OK - Procesar Venta', style: TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      saleController.resetSale();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 20), // Increased padding
                    ),
                    child: const Text('Cancelar', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
