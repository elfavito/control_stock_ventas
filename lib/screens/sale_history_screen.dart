import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/sale_controller.dart';
import 'package:intl/intl.dart';

class SaleHistoryScreen extends StatelessWidget {
  SaleHistoryScreen({super.key});

  final SaleController saleController = Get.find<SaleController>();

  @override
  Widget build(BuildContext context) {
    // Formateador para mostrar la fecha en un formato más amigable
    final DateFormat titleDateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Ventas', style: TextStyle(fontSize: 22)),
        backgroundColor: Colors.orange.shade700,
        foregroundColor: Colors.white,
      ),
      body: Obx(
        () {
          if (saleController.groupedSales.isEmpty) {
            return const Center(child: Text('No hay ventas registradas.', style: TextStyle(fontSize: 18)));
          }

          // Obtener las claves (fechas) y ordenarlas de más reciente a más antigua
          final sortedKeys = saleController.groupedSales.keys.toList()
            ..sort((a, b) => b.compareTo(a));

          return ListView.builder(
            itemCount: sortedKeys.length,
            itemBuilder: (context, index) {
              final dateKey = sortedKeys[index];
              final salesForDay = saleController.groupedSales[dateKey]!;
              final totalForDay = saleController.dailyTotals[dateKey]!;

              // Parsear la clave de fecha para formatearla
              final date = DateTime.parse(dateKey);

              return Card(
                margin: const EdgeInsets.all(10.0),
                child: ExpansionTile(
                  title: Text(
                    '${titleDateFormat.format(date)} - Total: \$${totalForDay.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  children: salesForDay.map((sale) {
                    return ListTile(
                      title: Text(
                        'Venta a las ${DateFormat('HH:mm').format(sale.saleDate)}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                      ),
                      subtitle: Text(
                        'Total: \$${sale.totalAmount.toStringAsFixed(2)} - Vuelto: \$${sale.changeAmount.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      // Opcional: Añadir un trailing para expandir y ver detalles del producto
                      trailing: IconButton(
                        icon: const Icon(Icons.more_vert),
                        onPressed: () {
                          Get.dialog(
                            AlertDialog(
                              title: Text('Detalles de la Venta a las ${DateFormat('HH:mm').format(sale.saleDate)}'),
                              content: SingleChildScrollView( // Usar SingleChildScrollView para contenido que puede desbordar
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min, // El Column toma el mínimo espacio necesario
                                  children: [
                                    const Text('Productos:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    const SizedBox(height: 8),
                                    ...sale.items.map((item) => Text(
                                      '- ${item.productName} (x${item.quantity}) - \$${(item.priceAtSale * item.quantity).toStringAsFixed(2)}',
                                      style: const TextStyle(fontSize: 16),
                                    )),
                                    const SizedBox(height: 16),
                                    Text('Monto Recibido: \$${sale.receivedAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16)),
                                  ],
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Get.back(),
                                  child: const Text('Cerrar'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
