import 'package:get/get.dart';
import '../models/product_model.dart';
import 'package:uuid/uuid.dart';
import '../services/data_storage_service.dart';
import '../services/notification_service.dart'; // Import the new service

class ProductController extends GetxController {
  var products = <Product>[].obs;
  var _searchQuery = ''.obs; // New: Observable for search query
  RxList<Product> filteredProducts = <Product>[].obs; // Initialize as an empty RxList
  var isLoading = true.obs; // <--- NUEVO: Estado de carga

  final _uuid = const Uuid();

  late final IDataStorageService _storageService;
  late final NotificationService
      _notificationService; // Declare NotificationService
  NotificationService get notificationService => _notificationService;
  ProductController(
      {required IDataStorageService storageService,
      required NotificationService notificationService}) {
    _storageService = storageService;
    _notificationService =
        notificationService; // Initialize NotificationService
  }

  @override
  void onInit() {
    super.onInit();
    // Initialize filteredProducts with all products
    filteredProducts.assignAll(products);

    // React to changes in products or search query to update filteredProducts
    ever<List<Product>>(products, (productList) {
      _filterProducts();
      _saveProducts();
    });
    debounce<String>(_searchQuery, (query) {
      _filterProducts();
    }, time: const Duration(milliseconds: 300));

    // Primero, carga los productos y ESPERA a que la operación termine.
    _loadProducts().then((_) {
      //asegura que el código dentro del bloque solo se ejecute después de que los productos se hayan cargado
      // DESPUÉS de cargar, comprueba si la lista está vacía.
      if (products.isEmpty) {
        _populateInitialProducts();
      }
      _filterProducts(); // Call _filterProducts after products are loaded/populated
      // The products list is now stable after loading/initial population, so it's safe to filter.
    });
  }

  // New: Method to set the search query
  void setSearchQuery(String query) {
    _searchQuery.value = query;
  }

  // New: Method to filter products
  void _filterProducts() {
    final query = _searchQuery.value.toLowerCase();
    if (query.isEmpty) {
      filteredProducts.assignAll(products);
    } else {
      final filtered = products.where((product) =>
          product.name.toLowerCase().contains(query) ||
          product.barcode.toLowerCase().contains(query)
      ).toList();
      filteredProducts.assignAll(filtered);
    }
  }

  void _populateInitialProducts() {
    print('DEBUG: _populateInitialProducts() called.'); // Added print statement
    products.addAll([
      Product(
          id: _uuid.v4(),
          barcode: '7791234567890',
          name: 'Leche Entera',
          price: 1200.0,
          stock: 50,
          brand: 'La Serenísima',
          details: 'Leche entera fortificada con vitaminas A y D.',
          minStockAlert: 10),
      Product(
          id: _uuid.v4(),
          barcode: '7790987654321',
          name: 'Pan de Molde',
          price: 850.0,
          stock: 30,
          brand: 'Bimbo',
          details: 'Pan blanco sin corteza, ideal para sándwiches.',
          minStockAlert: 5),
      Product(
          id: _uuid.v4(),
          barcode: '7795555444433',
          name: 'Azúcar 1kg',
          price: 900.0,
          stock: 40,
          brand: 'Ledesma',
          details: 'Azúcar refinada de caña.',
          minStockAlert: 8),
      Product(
          id: _uuid.v4(),
          barcode: '7791111222233',
          name: 'Aceite Girasol',
          price: 2500.0,
          stock: 25,
          brand: 'Cocinero',
          details: 'Aceite de girasol puro, primera prensada en frío.',
          minStockAlert: 5),
    ]);
    // _saveProducts(); // REMOVED: This will be handled by the ever listener now
  }

  // Los métodos de carga y guardado ahora usan el data_storage
  Future<void> _loadProducts() async {
    try {
      isLoading.value = true;
      final loadedProducts = await _storageService.loadProducts();
      products.assignAll(loadedProducts);
    } catch (e) {
      _notificationService.showError('Error de Carga', 'No se pudieron cargar los productos: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _saveProducts() async {
    print('DEBUG: _saveProducts() called. Products count: ${products.length}');
    await _storageService.saveProducts(products.toList());
    print('DEBUG: Products saved to storage service.');
  }

  // Estado para controlar si se está procesando una adición
  var isAddingProduct = false.obs;

  Future<void> addProduct(String barcode, String name, double price, int stock,
      String? brand, String? details, int minStockAlert) async {
    // Prevenir que se pulse el botón varias veces rápidamente
    if (isAddingProduct.value) return;

    try {
      isAddingProduct.value = true;

      if (barcode.isEmpty ||
          name.isEmpty ||
          price <= 0 ||
          stock < 0 ||
          minStockAlert < 0) {
        _notificationService.showError('Error',
            'Todos los campos obligatorios deben ser válidos (precio, stock y alerta mínima deben ser positivos o cero).');
        return;
      }
      // La validación de código de barras duplicado ya existía y es correcta
      if (products.any((p) => p.barcode == barcode)) {
        _notificationService.showError(
            'Error', 'Ya existe un producto con este código de barras.');
        return;
      }

      final newProduct = Product(
        id: _uuid.v4(),
        barcode: barcode,
        name: name,
        price: price,
        stock: stock,
        brand: brand,
        details: details,
        minStockAlert: minStockAlert,
      );
      products.add(newProduct);
    } finally {
      // Asegura que el estado de carga se restablezca siempre
      isAddingProduct.value = false;
    }
    // Muestra la confirmación en la pantalla a la que hemos vuelto
    _notificationService.showSuccess('Éxito', 'Producto "$name" añadido.');
  }

  Future<void> updateProduct(
      String id,
      String newBarcode,
      String newName,
      double newPrice,
      int newStock,
      String? newBrand,
      String? newDetails,
      int newMinStockAlert) async {
    final index = products.indexWhere((p) => p.id == id);
    if (index != -1) {
      if (products.any((p) => p.barcode == newBarcode && p.id != id)) {
        _notificationService.showError(
            'Error', 'Ya existe otro producto con este código de barras.');
        return;
      }
      products[index] = products[index].copyWith(
        barcode: newBarcode,
        name: newName,
        price: newPrice,
        stock: newStock,
        brand: newBrand,
        details: newDetails,
        minStockAlert: newMinStockAlert,
      );
      _notificationService.showSuccess(
          'Éxito', 'Producto "$newName" actualizado.');
    } else {
      _notificationService.showError('Error', 'Producto no encontrado.');
    }
  }

  void deleteProduct(String id) {
    products.removeWhere((p) => p.id == id);
    _notificationService.showWarning('Eliminado', 'Producto eliminado.');
  }

  Product? findProductByBarcode(String barcode) {
    return products.firstWhereOrNull((p) => p.barcode == barcode);
  }

  Product? findProductById(String id) {
    return products.firstWhereOrNull((p) => p.id == id);
  }
}
