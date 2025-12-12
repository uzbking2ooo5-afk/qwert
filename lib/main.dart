import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const PharmacyApp());
}

// ==================== APP ====================
class PharmacyApp extends StatelessWidget {
  const PharmacyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Top-level providers. It's fine to create them here; they will be available app-wide.
    // Medicine/Cart/Order providers remain available even before login (they will be empty).
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MedicineProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: MaterialApp(
        title: 'PharmaPlus',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        home: const AuthWrapper(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

// ==================== MODELS ====================
class User {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String address;

  User({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
  });
}

class Medicine {
  final String id;
  final String name;
  final String description;
  final String manufacturer;
  final String category;
  final double price;
  final double discount;
  final int stock;
  final bool requiresPrescription;
  final double rating;
  final int ratingCount;

  Medicine({
    required this.id,
    required this.name,
    required this.description,
    required this.manufacturer,
    required this.category,
    required this.price,
    this.discount = 0,
    required this.stock,
    this.requiresPrescription = false,
    this.rating = 0,
    this.ratingCount = 0,
  });

  double get discountedPrice => price * (1 - discount / 100);
}

class CartItem {
  final Medicine medicine;
  int quantity;

  CartItem({
    required this.medicine,
    this.quantity = 1,
  });

  double get totalPrice => medicine.discountedPrice * quantity;
}

class Order {
  final String id;
  final String userId;
  final DateTime orderDate;
  final List<CartItem> items;
  final double totalAmount;
  final String status;
  final String paymentMethod;
  final String deliveryAddress;

  Order({
    required this.id,
    required this.userId,
    required this.orderDate,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.paymentMethod,
    required this.deliveryAddress,
  });

  String get formattedDate => DateFormat('dd.MM.yyyy HH:mm').format(orderDate);
}

// ==================== PROVIDERS ====================
class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String _errorMessage = '';

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;

  Future<void> login(String phone, String password) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    // Demo credentials (replace with your real auth logic)
    if (phone == '998901234567' && password == '123456') {
      _currentUser = User(
        id: '1',
        name: 'Ali Valiyev',
        phone: phone,
        email: 'ali.valiyev@gmail.com',
        address: 'Toshkent sh., Yunusobod tumani, 12-uy',
      );
      _errorMessage = '';
    } else {
      _errorMessage = 'Telefon yoki parol noto\'g\'ri';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> register(String name, String phone, String email, String password, String address) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    // Demo register: create user and set as logged in
    _currentUser = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      phone: phone,
      email: email,
      address: address,
    );

    _isLoading = false;
    _errorMessage = '';
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    notifyListeners();
  }
}

class MedicineProvider with ChangeNotifier {
  final List<Medicine> _medicines = [];
  List<Medicine> _filteredMedicines = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedCategory = 'Barchasi';

  final List<String> _categories = [
    'Barchasi',
    'Og\'riq qoldiruvchi',
    'Antibiotik',
    'Vitaminlar',
    'Yurak-damar',
    'Nevrologiya',
    'Pediatriya',
    'Dermatologiya',
  ];

  List<Medicine> get medicines => List.unmodifiable(_filteredMedicines);
  bool get isLoading => _isLoading;
  List<String> get categories => List.unmodifiable(_categories);
  String get selectedCategory => _selectedCategory;

  Future<void> loadMedicines() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    _medicines.clear();
    _medicines.addAll([
      Medicine(
        id: '1',
        name: 'Nurofen',
        description: 'Og\'riq qoldiruvchi va ishqalovga qarshi dori',
        manufacturer: 'Reckitt Benckiser',
        category: 'Og\'riq qoldiruvchi',
        price: 25000,
        discount: 10,
        stock: 50,
        rating: 4.5,
        ratingCount: 120,
      ),
      Medicine(
        id: '2',
        name: 'Amoksiklav',
        description: 'Keng spektrli antibiotik',
        manufacturer: 'Sandoz',
        category: 'Antibiotik',
        price: 45000,
        discount: 5,
        stock: 30,
        requiresPrescription: true,
        rating: 4.2,
        ratingCount: 85,
      ),
      Medicine(
        id: '3',
        name: 'Vitamin C',
        description: 'Immunitetni mustahkamlovchi vitamin',
        manufacturer: 'Now Foods',
        category: 'Vitaminlar',
        price: 15000,
        discount: 15,
        stock: 100,
        rating: 4.7,
        ratingCount: 200,
      ),
    ]);

    _filteredMedicines = List.from(_medicines);
    _isLoading = false;
    notifyListeners();
  }

  void filterMedicines({String? category, String? query}) {
    if (category != null) _selectedCategory = category;
    if (query != null) _searchQuery = query;

    _filteredMedicines = _medicines.where((m) {
      final matchesCategory = _selectedCategory == 'Barchasi' || m.category == _selectedCategory;
      final matchesQuery = _searchQuery.isEmpty || m.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesQuery;
    }).toList();

    notifyListeners();
  }

  List<Medicine> getPopularMedicines() {
    return _medicines.where((medicine) => medicine.rating >= 4.0).take(3).toList();
  }
}

class CartProvider with ChangeNotifier {
  final List<CartItem> _cartItems = [];

  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);
  double get totalAmount => _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  bool get requiresPrescription => _cartItems.any((item) => item.medicine.requiresPrescription);

  void addToCart(Medicine medicine) {
    final existingIndex = _cartItems.indexWhere((item) => item.medicine.id == medicine.id);
    if (existingIndex >= 0) {
      _cartItems[existingIndex].quantity++;
    } else {
      _cartItems.add(CartItem(medicine: medicine));
    }
    notifyListeners();
  }

  void removeFromCart(String medicineId) {
    _cartItems.removeWhere((item) => item.medicine.id == medicineId);
    notifyListeners();
  }

  void updateQuantity(String medicineId, int quantity) {
    if (quantity <= 0) {
      removeFromCart(medicineId);
      return;
    }

    final index = _cartItems.indexWhere((item) => item.medicine.id == medicineId);
    if (index >= 0) {
      _cartItems[index].quantity = quantity;
      notifyListeners();
    }
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}

class OrderProvider with ChangeNotifier {
  final List<Order> _orders = [];
  bool _isLoading = false;

  List<Order> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;

  Future<void> loadOrders() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    // Demo order
    _orders.clear();
    _orders.add(
      Order(
        id: '1',
        userId: '1',
        orderDate: DateTime.now().subtract(const Duration(days: 2)),
        items: [
          CartItem(
            medicine: Medicine(
              id: '1',
              name: 'Nurofen',
              description: '',
              manufacturer: '',
              category: 'Og\'riq qoldiruvchi',
              price: 25000,
              discount: 10,
              stock: 0,
            ),
            quantity: 2,
          ),
        ],
        totalAmount: 45000,
        status: 'Yetkazilgan',
        paymentMethod: 'Naqd',
        deliveryAddress: 'Toshkent sh., Yunusobod tumani, 12-uy',
      ),
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<Order> createOrder({
    required String userId,
    required List<CartItem> items,
    required String paymentMethod,
    required String deliveryAddress,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    final newOrder = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      orderDate: DateTime.now(),
      items: items,
      totalAmount: items.fold(0.0, (sum, item) => sum + item.totalPrice),
      status: 'Qabul qilindi',
      paymentMethod: paymentMethod,
      deliveryAddress: deliveryAddress,
    );

    _orders.insert(0, newOrder);
    _isLoading = false;
    notifyListeners();

    return newOrder;
  }
}

// ==================== AUTH WRAPPER ====================
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch authProvider so UI updates on login/logout
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isLoggedIn) {
          // When logged in, show main app screen
          return const MainScreen();
        } else {
          // When not logged in, show authentication screens
          return const AuthNavigator();
        }
      },
    );
  }
}

// A small navigator to handle Login/Register switching without using global state
class AuthNavigator extends StatefulWidget {
  const AuthNavigator({super.key});

  @override
  State<AuthNavigator> createState() => _AuthNavigatorState();
}

class _AuthNavigatorState extends State<AuthNavigator> {
  bool showLogin = true;

  void toggle() => setState(() => showLogin = !showLogin);

  @override
  Widget build(BuildContext context) {
    return showLogin ? LoginScreen(onShowRegister: toggle) : RegisterScreen(onShowLogin: toggle);
  }
}

// ==================== LOGIN SCREEN ====================
class LoginScreen extends StatefulWidget {
  final VoidCallback onShowRegister;
  const LoginScreen({super.key, required this.onShowRegister});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController(text: '998901234567');
  final _passwordController = TextEditingController(text: '123456');
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitLogin(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    await auth.login(_phoneController.text.trim(), _passwordController.text.trim());

    if (auth.isLoggedIn) {
      // successful login -> AuthWrapper will automatically show MainScreen
    } else {
      // show snackbar on error
      if (auth.errorMessage.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(auth.errorMessage)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.medical_services,
                    size: 70,
                    color: Color(0xFF4CAF50),
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'PharmaPlus',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Onlayn dorixona',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 48),
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      children: [
                        if (auth.errorMessage.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline, color: Colors.red, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    auth.errorMessage,
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (auth.errorMessage.isNotEmpty) const SizedBox(height: 16),
                        TextField(
                          controller: _phoneController,
                          decoration: const InputDecoration(
                            labelText: 'Telefon raqami',
                            prefixIcon: Icon(Icons.phone),
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _passwordController,
                          obscureText: !_isPasswordVisible,
                          decoration: InputDecoration(
                            labelText: 'Parol',
                            prefixIcon: const Icon(Icons.lock),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isPasswordVisible = !_isPasswordVisible;
                                });
                              },
                            ),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 24),
                        auth.isLoading
                            ? const CircularProgressIndicator()
                            : ElevatedButton(
                                onPressed: () => _submitLogin(context),
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 50),
                                  backgroundColor: const Color(0xFF4CAF50),
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text(
                                  'Kirish',
                                  style: TextStyle(fontSize: 18),
                                ),
                              ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: widget.onShowRegister,
                          child: const Text('Ro\'yxatdan o\'tish'),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Demo ma\'lumot: 998901234567 / 123456',
                          style: TextStyle(fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== REGISTER SCREEN ====================
class RegisterScreen extends StatefulWidget {
  final VoidCallback onShowLogin;
  const RegisterScreen({super.key, required this.onShowLogin});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submitRegister(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    await auth.register(
      _name.text.trim(),
      _phone.text.trim(),
      _email.text.trim(),
      _password.text.trim(),
      _address.text.trim(),
    );
    // AuthProvider set currentUser -> AuthWrapper will change view
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Ro\'yxatdan o\'tish')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _name, decoration: const InputDecoration(labelText: 'Ism')),
            const SizedBox(height: 8),
            TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Telefon')),
            const SizedBox(height: 8),
            TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 8),
            TextField(controller: _address, decoration: const InputDecoration(labelText: 'Manzil')),
            const SizedBox(height: 8),
            TextField(controller: _password, decoration: const InputDecoration(labelText: 'Parol'), obscureText: true),
            const SizedBox(height: 16),
            auth.isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: () => _submitRegister(context),
                    child: const Text('Ro\'yxatdan o\'tish'),
                  ),
            const SizedBox(height: 8),
            TextButton(onPressed: widget.onShowLogin, child: const Text('Kirishga qaytish')),
          ],
        ),
      ),
    );
  }
}

// ==================== MAIN SCREEN & TABS ====================
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    CartScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // preload medicines and orders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MedicineProvider>().loadMedicines();
      context.read<OrderProvider>().loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Bosh sahifa'),
          BottomNavigationBarItem(
            icon: Stack(
              children: [
                const Icon(Icons.shopping_cart),
                if (cart.itemCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                      child: Text(
                        cart.itemCount.toString(),
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            label: 'Savat',
          ),
          const BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Buyurtmalar'),
          const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

// ==================== HOME SCREEN ====================
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final medProvider = context.watch<MedicineProvider>();
    final cart = context.read<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Bosh sahifa')),
      body: medProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                const Text('Mashhur dorilar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...medProvider.getPopularMedicines().map(
                  (m) => Card(
                    child: ListTile(
                      title: Text(m.name),
                      subtitle: Text('${m.manufacturer} • ${m.category}'),
                      trailing: ElevatedButton(
                        onPressed: () => cart.addToCart(m),
                        child: const Text('Savatga'),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Barcha dorilar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...medProvider.medicines.map(
                  (m) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.medical_services),
                      title: Text(m.name),
                      subtitle: Text('${m.price.toStringAsFixed(0)} so\'m'),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_shopping_cart),
                        onPressed: () => cart.addToCart(m),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

// ==================== CART SCREEN ====================
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Savat')),
      body: cart.cartItems.isEmpty
          ? const Center(child: Text('Savat bo\'sh'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cart.cartItems[index];
                      return ListTile(
                        leading: const Icon(Icons.medical_services),
                        title: Text(item.medicine.name),
                        subtitle: Text('Soni: ${item.quantity} • ${item.totalPrice.toStringAsFixed(0)} so\'m'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () => cart.updateQuantity(item.medicine.id, item.quantity - 1),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () => cart.updateQuantity(item.medicine.id, item.quantity + 1),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => cart.removeFromCart(item.medicine.id),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Text('Jami: ${cart.totalAmount.toStringAsFixed(0)} so\'m', style: const TextStyle(fontSize: 18)),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: cart.itemCount == 0
                            ? null
                            : () async {
                                if (!auth.isLoggedIn) {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(const SnackBar(content: Text('Iltimos, avval tizimga kiring')));
                                  return;
                                }

                                final order = await context.read<OrderProvider>().createOrder(
                                      userId: auth.currentUser!.id,
                                      items: cart.cartItems,
                                      paymentMethod: 'Naqd',
                                      deliveryAddress: auth.currentUser!.address,
                                    );

                                cart.clearCart();

                                // show confirmation
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Buyurtma qabul qilindi: ${order.id}')),
                                );
                              },
                        child: const Text('Buyurtma berish'),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// ==================== ORDERS SCREEN ====================
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ordersProvider = context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Buyurtmalar')),
      body: ordersProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ordersProvider.orders.isEmpty
              ? const Center(child: Text('Buyurtmalar mavjud emas'))
              : ListView.builder(
                  itemCount: ordersProvider.orders.length,
                  itemBuilder: (context, index) {
                    final o = ordersProvider.orders[index];
                    return Card(
                      child: ListTile(
                        title: Text('Buyurtma #${o.id} — ${o.status}'),
                        subtitle: Text('${o.items.length} ta mahsulot • ${o.formattedDate}'),
                        trailing: Text('${o.totalAmount.toStringAsFixed(0)} so\'m'),
                      ),
                    );
                  },
                ),
    );
  }
}

// ==================== PROFILE SCREEN ====================
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: auth.currentUser == null
            ? const Center(child: Text('Profil topilmadi'))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ism: ${auth.currentUser!.name}', style: const TextStyle(fontSize: 18)),
                  const SizedBox(height: 8),
                  Text('Telefon: ${auth.currentUser!.phone}'),
                  const SizedBox(height: 8),
                  Text('Email: ${auth.currentUser!.email}'),
                  const SizedBox(height: 8),
                  Text('Manzil: ${auth.currentUser!.address}'),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<AuthProvider>().logout();
                    },
                    child: const Text('Chiqish'),
                  ),
                ],
              ),
      ),
    );
  }
}
