import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/product_controller.dart';
import '../models/product_model.dart';

class ProductListScreen extends StatelessWidget {
  ProductListScreen({super.key});

  final ProductController productController = Get.find<ProductController>();
  final TextEditingController _searchController =
      TextEditingController(); // New: Search controller

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Gestión de Productos', style: TextStyle(fontSize: 22)),
        backgroundColor: Colors.blueGrey,
        bottom: PreferredSize(
          // New: Add search bar to AppBar bottom
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              style: const TextStyle(fontSize: 18),
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre o código de barras...',
                prefixIcon: const Icon(Icons.search, size: 28),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (value) {
                productController.setSearchQuery(value);
              },
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (productController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (productController.filteredProducts.isEmpty) {
          // Use filteredProducts
          return const Center(
            child: Text(
                'No hay productos registrados o no se encontraron resultados.',
                style: TextStyle(fontSize: 18)),
          );
        }
        return ListView.builder(
          itemCount:
              productController.filteredProducts.length, // Use filteredProducts
          itemBuilder: (context, index) {
            final product = productController
                .filteredProducts[index]; // Use filteredProducts
            final isLowStock = product.stock <= product.minStockAlert;
            return Card(
              margin: const EdgeInsets.all(10.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectableText('Nombre: ${product.name}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 22)), // Increased font size
                    const SizedBox(height: 8),
                    if (product.brand != null && product.brand!.isNotEmpty)
                      SelectableText('Marca: ${product.brand}',
                          style: const TextStyle(fontSize: 18)),
                    SelectableText('Código: ${product.barcode}',
                        style: const TextStyle(fontSize: 18)),
                    SelectableText(
                        'Precio: ${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 18)),
                    SelectableText('Stock: ${product.stock}',
                        style: TextStyle(
                            color: isLowStock ? Colors.red : Colors.black,
                            fontWeight: isLowStock
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 18)),
                    SelectableText('Alerta Mínima: ${product.minStockAlert}',
                        style: const TextStyle(fontSize: 18)),
                    if (product.details != null && product.details!.isNotEmpty)
                      SelectableText('Detalles: ${product.details}',
                          style: const TextStyle(fontSize: 18)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit,
                              color: Colors.blue,
                              size: 35), // Increased icon size
                          onPressed: () =>
                              _showProductFormDialog(context, product: product),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete,
                              color: Colors.red,
                              size: 35), // Increased icon size
                          onPressed: () =>
                              productController.deleteProduct(product.id),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProductFormDialog(context),
        backgroundColor: Colors.blueGrey,
        child: const Icon(Icons.add,
            color: Colors.white, size: 35), // Increased icon size
      ),
    );
  }

  void _showProductFormDialog(BuildContext context, {Product? product}) {
    final isEditing = product != null;
    final barcodeController = TextEditingController(text: product?.barcode);
    final nameController = TextEditingController(text: product?.name);
    final priceController =
        TextEditingController(text: product?.price.toString());
    final stockController =
        TextEditingController(text: product?.stock.toString());
    final brandController = TextEditingController(text: product?.brand);
    final detailsController = TextEditingController(text: product?.details);
    final minStockAlertController = TextEditingController(
        text: product?.minStockAlert.toString() ?? '5'); // Default to 5

    Get.dialog(
      AlertDialog(
        title: Text(isEditing ? 'Editar Producto' : 'Añadir Producto',
            style: const TextStyle(fontSize: 24)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: barcodeController,
                decoration: const InputDecoration(
                    labelText: 'Código de Barras',
                    labelStyle: TextStyle(fontSize: 18)),
                keyboardType: TextInputType.text,
                style: const TextStyle(fontSize: 18),
              ),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                    labelText: 'Nombre del Producto',
                    labelStyle: TextStyle(fontSize: 18)),
                style: const TextStyle(fontSize: 18),
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(
                    labelText: 'Precio', labelStyle: TextStyle(fontSize: 18)),
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 18),
              ),
              TextField(
                controller: stockController,
                decoration: const InputDecoration(
                    labelText: 'Stock', labelStyle: TextStyle(fontSize: 18)),
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 18),
              ),
              TextField(
                controller: brandController,
                decoration: const InputDecoration(
                    labelText: 'Marca (Opcional)',
                    labelStyle: TextStyle(fontSize: 18)),
                style: const TextStyle(fontSize: 18),
              ),
              TextField(
                controller: detailsController,
                decoration: const InputDecoration(
                    labelText: 'Detalles (Opcional)',
                    labelStyle: TextStyle(fontSize: 18)),
                maxLines: 3,
                keyboardType: TextInputType.multiline,
                style: const TextStyle(fontSize: 18),
              ),
              TextField(
                controller: minStockAlertController,
                decoration: const InputDecoration(
                    labelText: 'Alerta de Stock Mínimo',
                    labelStyle: TextStyle(fontSize: 18)),
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 18),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancelar', style: TextStyle(fontSize: 18)),
          ),
          Obx(() => ElevatedButton(
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12)),
                onPressed: productController.isAddingProduct.value
                    ? null
                    : () async {
                        final barcode = barcodeController.text.trim();
                        final name = nameController.text.trim();

                        // **Validación de parseo de datos aquí para evitar errores**
                        final price =
                            double.tryParse(priceController.text.trim());
                        final stock = int.tryParse(stockController.text.trim());
                        final minStockAlert =
                            int.tryParse(minStockAlertController.text.trim());

                        // Si el parseo falla, mostramos una notificación y salimos.
                        // Esto evita pasar valores nulos al controlador.
                        if (price == null ||
                            stock == null ||
                            minStockAlert == null) {
                          productController.notificationService.showError(
                              'Error de Formato',
                              'El precio, stock y alerta mínima deben ser números válidos.');
                          return; // Salimos de la función sin llamar al controlador.
                        }

                        // Ahora, todos los valores son no nulos y seguros para pasar al controlador
                        // La lógica de negocio la maneja el controlador (por ejemplo, stock < 0).

                        if (isEditing) {
                          await productController.updateProduct(
                            product!.id,
                            barcode,
                            name,
                            price, // ¡Ya no se necesita el '!'
                            stock, // ¡Ya no se necesita el '!'
                            brandController.text.trim().isEmpty
                                ? null
                                : brandController.text.trim(),
                            detailsController.text.trim().isEmpty
                                ? null
                                : detailsController.text.trim(),
                            minStockAlert, // ¡Ya no se necesita el '!'
                          );
                          Navigator.of(context)
                              .pop(); // Cierra el diálogo después de la operación.
                        } else {
                          await productController.addProduct(
                            barcode,
                            name,
                            price,
                            stock,
                            brandController.text.trim().isEmpty
                                ? null
                                : brandController.text.trim(),
                            detailsController.text.trim().isEmpty
                                ? null
                                : detailsController.text.trim(),
                            minStockAlert,
                          );
                          Navigator.of(context)
                              .pop(); // Cierra el diálogo después de la operación.
                        }
                      },
                child: productController.isAddingProduct.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(isEditing ? 'Guardar Cambios' : 'Añadir',
                        style: const TextStyle(fontSize: 18)),
              )),
        ],
      ),
    );
  }
}
