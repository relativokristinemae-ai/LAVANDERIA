import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LavanderiaApp());
}

const Color navy = Color(0xFF123B68);
const Color blue = Color(0xFF2878C8);
const Color paleBlue = Color(0xFFEAF4FF);
const Color pageBg = Color(0xFFF5F8FC);

String peso(double value) => '₱${value.toStringAsFixed(2)}';

final List<Map<String, dynamic>> services = [
  {'name': 'Wash & Dry', 'price': 65.0, 'description': 'Everyday clothes, washed and dried.', 'icon': Icons.local_laundry_service},
  {'name': 'Wash, Dry & Fold', 'price': 85.0, 'description': 'Complete washing and drying service.', 'icon': Icons.dry_cleaning},
  {'name': 'Delicate Care', 'price': 110.0, 'description': 'Gentle cleaning for delicate garments.', 'icon': Icons.checkroom},
  {'name': 'Comforter / Blanket', 'price': 150.0, 'description': 'For bulky bedding and blankets.', 'icon': Icons.bed},
];

const List<String> statuses = [
  'Order Received', 'Weighing', 'Washing', 'Drying', 'Ready for Pickup', 'Completed',
];

/// Stores editable laundry service prices on this device.
class PriceStore {
  static const String _storageKey = 'lavanderia_service_prices_v1';

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return;
    try {
      final saved = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      for (final service in services) {
        final name = service['name'] as String;
        // Keep the previously saved Wash & Fold price after the service rename.
        final value = saved[name] ?? (name == 'Wash & Dry' ? saved['Wash & Fold'] : null);
        if (value is num && value > 0) service['price'] = value.toDouble();
      }
    } catch (_) {
      // Keep the default prices if saved data is unavailable or invalid.
    }
  }

  static Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    final prices = <String, double>{};
    for (final service in services) {
      prices[service['name'] as String] = service['price'] as double;
    }
    await prefs.setString(_storageKey, jsonEncode(prices));
  }
}

/// Local demo account storage. For a production app, use a secure backend
/// and never store plain-text passwords on the device.
class AccountStore {
  static const String _accountKey = 'lavanderia_accounts_v1';

  static Future<List<Map<String, dynamic>>> _getAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_accountKey);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<String?> register(String name, String username, String password) async {
    final accounts = await _getAccounts();
    final normalized = username.trim().toLowerCase();

    if (accounts.any((a) => (a['username'] as String).toLowerCase() == normalized)) {
      return 'That username is already registered. Please choose another.';
    }

    accounts.add({
      'name': name.trim(),
      'username': normalized,
      'password': password,
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accountKey, jsonEncode(accounts));
    return null;
  }

  static Future<String?> login(String username, String password) async {
    final accounts = await _getAccounts();
    final normalized = username.trim().toLowerCase();
    for (final account in accounts) {
      if (account['username'] == normalized && account['password'] == password) return account['name'] as String;
    }
    return null;
  }

  static Future<Map<String, dynamic>?> details(String username) async {
    final accounts = await _getAccounts();
    final normalized = username.trim().toLowerCase();
    for (final account in accounts) {
      if (account['username'] == normalized) return account;
    }
    return null;
  }

  static Future<void> delete(String username) async {
    final accounts = await _getAccounts();
    accounts.removeWhere((a) => (a['username'] as String).toLowerCase() == username.trim().toLowerCase());
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accountKey, jsonEncode(accounts));
  }
}

class LaundryOrder {
  final String id;
  final String customer;
  final String service;
  final double estimatedWeight;
  final double? actualWeight;
  final double pricePerKg;
  final String status;
  final String paymentStatus;
  final String fulfillment;
  final String deliveryAddress;
  final String customerContact;
  final String paymentMethod;
  final DateTime createdAt;

  const LaundryOrder({
    required this.id,
    required this.customer,
    required this.service,
    required this.estimatedWeight,
    required this.actualWeight,
    required this.pricePerKg,
    required this.status,
    required this.paymentStatus,
    this.fulfillment = 'Pickup',
    this.deliveryAddress = '',
    this.customerContact = '',
    this.paymentMethod = 'Cash',
    required this.createdAt,
  });

  double get estimatedTotal => estimatedWeight * pricePerKg;
  double get finalTotal => (actualWeight ?? estimatedWeight) * pricePerKg;

  LaundryOrder copyWith({
    double? actualWeight,
    String? status,
    String? paymentStatus,
    String? fulfillment,
    String? deliveryAddress,
    String? customerContact,
    String? paymentMethod,
  }) {
    return LaundryOrder(
      id: id,
      customer: customer,
      service: service,
      estimatedWeight: estimatedWeight,
      actualWeight: actualWeight ?? this.actualWeight,
      pricePerKg: pricePerKg,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      fulfillment: fulfillment ?? this.fulfillment,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      customerContact: customerContact ?? this.customerContact,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'customer': customer,
    'service': service,
    'estimatedWeight': estimatedWeight,
    'actualWeight': actualWeight,
    'pricePerKg': pricePerKg,
    'status': status,
    'paymentStatus': paymentStatus,
    'fulfillment': fulfillment,
    'deliveryAddress': deliveryAddress,
    'customerContact': customerContact,
    'paymentMethod': paymentMethod,
    'createdAt': createdAt.toIso8601String(),
  };

  factory LaundryOrder.fromJson(Map<String, dynamic> json) => LaundryOrder(
    id: json['id'] as String,
    customer: json['customer'] as String,
    service: json['service'] as String,
    estimatedWeight: (json['estimatedWeight'] as num).toDouble(),
    actualWeight: (json['actualWeight'] as num?)?.toDouble(),
    pricePerKg: (json['pricePerKg'] as num).toDouble(),
    status: json['status'] as String,
    paymentStatus: json['paymentStatus'] as String,
    fulfillment: json['fulfillment'] as String? ?? 'Pickup',
    deliveryAddress: json['deliveryAddress'] as String? ?? '',
    customerContact: json['customerContact'] as String? ?? '',
    paymentMethod: json['paymentMethod'] as String? ?? 'Cash',
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

class LaundryStore extends ChangeNotifier {
  static const String _storageKey = 'lavanderia_orders_v1';
  final List<LaundryOrder> _orders = [];
  List<LaundryOrder> get orders => List.unmodifiable(_orders);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _orders
          ..clear()
          ..addAll(decoded.map((e) => LaundryOrder.fromJson(Map<String, dynamic>.from(e as Map))));
      } catch (_) {
        _orders.clear();
      }
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_orders.map((e) => e.toJson()).toList()));
    notifyListeners();
  }

  Future<void> addOrder(LaundryOrder order) async {
    _orders.insert(0, order);
    await _save();
  }

  Future<void> updateOrder(LaundryOrder updated) async {
    final index = _orders.indexWhere((e) => e.id == updated.id);
    if (index != -1) { _orders[index] = updated; await _save(); }
  }

  Future<void> removeOrder(String id) async { _orders.removeWhere((o) => o.id == id); await _save(); }
  Future<void> removeCustomerOrders(String customer) async {
    _orders.removeWhere((o) => o.customer.toLowerCase() == customer.toLowerCase());
    await _save();
  }
}

final LaundryStore store = LaundryStore();

class LavanderiaApp extends StatelessWidget {
  const LavanderiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lavanderia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue),
        scaffoldBackgroundColor: pageBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: navy,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDCE6F1))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFDCE6F1))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: blue, width: 1.5)),
        ),
      ),
      home: const StartupScreen(),
    );
  }
}

class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key});
  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  bool loading = true;

  @override
  void initState() {
    super.initState();
    Future.wait([store.load(), PriceStore.load()]).then((_) {
      if (mounted) setState(() => loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return const LoginScreen();
  }
}

/// Login screen supports customer registration/login and separate staff PIN login.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final nameController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final pinController = TextEditingController();

  String role = 'Customer';
  bool isSignUp = false;
  bool showPassword = false;
  bool loading = false;
  String? error;

  @override
  void dispose() {
    nameController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    pinController.dispose();
    super.dispose();
  }

  Future<void> enter() async {
    FocusScope.of(context).unfocus();
    setState(() { error = null; loading = true; });

    if (role == 'Customer') {
      final name = nameController.text.trim();
      final username = usernameController.text.trim();
      final password = passwordController.text;

      if (username.isEmpty || password.isEmpty || (isSignUp && name.isEmpty)) {
        setState(() { error = 'Please complete all required fields.'; loading = false; });
        return;
      }
      if (password.length < 6) {
        setState(() { error = 'Password must contain at least 6 characters.'; loading = false; });
        return;
      }

      if (isSignUp) {
        final result = await AccountStore.register(name, username, password);
        if (!mounted) return;
        if (result != null) {
          setState(() { error = result; loading = false; });
          return;
        }
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CustomerHome(customerName: name, username: username)));
      } else {
        final customerName = await AccountStore.login(username, password);
        if (!mounted) return;
        if (customerName == null) {
          setState(() { error = 'Incorrect username or password.'; loading = false; });
          return;
        }
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CustomerHome(customerName: customerName, username: username)));
      }
    } else {
      if (pinController.text.trim() != '1234') {
        setState(() { error = 'Incorrect admin PIN. Demo PIN: 1234'; loading = false; });
        return;
      }
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminHome()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCustomer = role == 'Customer';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  Container(
                    width: 92, height: 92,
                    decoration: BoxDecoration(
                      color: blue, borderRadius: BorderRadius.circular(28),
                      boxShadow: [BoxShadow(color: blue.withValues(alpha: .22), blurRadius: 22, offset: const Offset(0, 10))],
                    ),
                    child: const Icon(Icons.local_laundry_service, color: Colors.white, size: 48),
                  ),
                  const SizedBox(height: 22),
                  const Text('LAVANDERIA', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: navy, letterSpacing: 2)),
                  const SizedBox(height: 5),
                  const Text('Laundry day, made easier.', style: TextStyle(color: Colors.blueGrey, fontSize: 15)),
                  const SizedBox(height: 34),
                  const Text('Continue as', style: TextStyle(fontWeight: FontWeight.bold, color: navy)),
                  const SizedBox(height: 10),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'Customer', label: Text('Customer'), icon: Icon(Icons.person_outline)),
                      ButtonSegment(value: 'Admin', label: Text('Staff / Admin'), icon: Icon(Icons.admin_panel_settings_outlined)),
                    ],
                    selected: {role},
                    onSelectionChanged: (value) => setState(() {
                      role = value.first;
                      isSignUp = false;
                      error = null;
                    }),
                  ),
                  const SizedBox(height: 22),
                  if (isCustomer) ...[
                    Text(isSignUp ? 'Create your account' : 'Welcome back!',
                      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: navy)),
                    const SizedBox(height: 6),
                    Text(isSignUp ? 'Register to start placing laundry orders.' : 'Log in to track your laundry orders.',
                      style: const TextStyle(color: Colors.blueGrey)),
                    const SizedBox(height: 18),
                    if (isSignUp) ...[
                      TextField(
                        controller: nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline)),
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextField(
                      controller: usernameController,
                      autocorrect: false,
                      decoration: const InputDecoration(labelText: 'Username', prefixIcon: Icon(Icons.account_circle_outlined)),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: passwordController,
                      obscureText: !showPassword,
                      decoration: InputDecoration(
                        labelText: 'Password (at least 6 characters)',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: showPassword ? 'Hide password' : 'Show password',
                          icon: Icon(showPassword ? Icons.visibility_off : Icons.visibility),
                          onPressed: () => setState(() => showPassword = !showPassword),
                        ),
                      ),
                      onSubmitted: (_) => enter(),
                    ),
                  ] else ...[
                    const Text('Staff / Admin Login', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: navy)),
                    const SizedBox(height: 18),
                    TextField(
                      controller: pinController,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Admin PIN', prefixIcon: Icon(Icons.lock_outline)),
                      onSubmitted: (_) => enter(),
                    ),
                  ],
                  if (error != null) ...[
                    const SizedBox(height: 10),
                    Text(error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: loading ? null : enter,
                    style: FilledButton.styleFrom(backgroundColor: blue, padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: loading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(isCustomer ? (isSignUp ? 'Create Account' : 'Log In') : 'Continue',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  if (isCustomer) ...[
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: loading ? null : () => setState(() { isSignUp = !isSignUp; error = null; }),
                      child: Text(
                        isSignUp ? 'Already have an account? Log in' : "Don't have an account? Sign up",
                        style: const TextStyle(color: blue, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Text('Local demo • Staff/Admin PIN: 1234', textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.blueGrey, fontSize: 12)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CustomerHome extends StatefulWidget {
  final String customerName;
  final String username;
  const CustomerHome({super.key, required this.customerName, required this.username});
  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  int tab = 0;

  Future<void> logout() async {
    final yes = await confirmAction(context, 'Log out?', 'Are you sure you want to log out?');
    if (yes && mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final mine = store.orders.where((o) => o.customer.toLowerCase() == widget.customerName.toLowerCase()).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lavanderia', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: IndexedStack(
        index: tab,
        children: [
          CustomerDashboard(name: widget.customerName, orders: mine, onOrder: () => setState(() => tab = 1)),
          NewOrderScreen(customerName: widget.customerName, onCreated: () => setState(() => tab = 2)),
          CustomerOrdersScreen(orders: mine),
          CustomerProfileScreen(customerName: widget.customerName, username: widget.username),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.add_circle_outline), selectedIcon: Icon(Icons.add_circle), label: 'New Order'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'My Orders'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class CustomerDashboard extends StatelessWidget {
  final String name;
  final List<LaundryOrder> orders;
  final VoidCallback onOrder;
  const CustomerDashboard({super.key, required this.name, required this.orders, required this.onOrder});

  @override
  Widget build(BuildContext context) {
    final active = orders.where((o) => o.status != 'Completed').length;
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [navy, blue]), borderRadius: BorderRadius.circular(22)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('HELLO THERE,', style: TextStyle(color: Colors.white70, letterSpacing: 1.4, fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(name, style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text('Fresh, clean laundry is just a few taps away.', style: TextStyle(color: Colors.white, height: 1.4)),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onOrder,
              style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: navy),
              icon: const Icon(Icons.add),
              label: const Text('Place a laundry order'),
            ),
          ]),
        ),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: StatCard(label: 'Total Orders', value: '${orders.length}', icon: Icons.receipt_long)),
          const SizedBox(width: 12),
          Expanded(child: StatCard(label: 'Active Orders', value: '$active', icon: Icons.local_laundry_service)),
        ]),
        const SizedBox(height: 24),
        const SectionTitle('Laundry service prices'),
        const SizedBox(height: 10),
        Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE1EAF3))),
          child: Column(
            children: services.map((service) => ListTile(
              dense: true,
              leading: const Icon(Icons.local_laundry_service_outlined, color: blue),
              title: Text(service['name'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: Text('${peso(service['price'] as double)}/kg', style: const TextStyle(color: blue, fontWeight: FontWeight.bold)),
            )).toList(),
          ),
        ),
        const SizedBox(height: 24),
        const SectionTitle('Recent orders'),
        const SizedBox(height: 10),
        if (orders.isEmpty)
          const EmptyState(message: 'You have no orders yet. Place your first laundry order!')
        else
          ...orders.take(3).map((o) => OrderTile(order: o)),
      ],
    );
  }
}

class NewOrderScreen extends StatefulWidget {
  final String customerName;
  final VoidCallback onCreated;
  const NewOrderScreen({super.key, required this.customerName, required this.onCreated});
  @override
  State<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends State<NewOrderScreen> {
  int selectedService = 0;
  final weightController = TextEditingController(text: '3');
  bool submitting = false;
  String fulfillment = 'Pickup';
  String paymentMethod = 'Cash';
  final addressController = TextEditingController();
  final contactController = TextEditingController();

  @override
  void dispose() {
    weightController.dispose();
    addressController.dispose();
    contactController.dispose();
    super.dispose();
  }

  double get weight => double.tryParse(weightController.text) ?? 0;
  double get rate => services[selectedService]['price'] as double;

  Future<void> submit() async {
    final address = addressController.text.trim();
    final contact = contactController.text.trim();

    if (address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter your complete address.')));
      return;
    }
    if (contact.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter your contact number.')));
      return;
    }
    if (!RegExp(r'^[0-9+\-\s()]{7,20}$').hasMatch(contact) || contact.replaceAll(RegExp(r'[^0-9]'), '').length < 7) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid contact number.')));
      return;
    }
    if (weight <= 0 || weight > 100) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter an estimated weight from 0.1 to 100 kg.')));
      return;
    }
    setState(() => submitting = true);
    final now = DateTime.now();
    final order = LaundryOrder(
      id: 'LAV-${now.millisecondsSinceEpoch.toString().substring(5)}',
      customer: widget.customerName,
      service: services[selectedService]['name'] as String,
      estimatedWeight: weight,
      actualWeight: null,
      pricePerKg: rate,
      status: 'Order Received',
      paymentStatus: 'Unpaid',
      fulfillment: fulfillment,
      deliveryAddress: address,
      customerContact: contact,
      paymentMethod: paymentMethod,
      createdAt: now,
    );
    await store.addOrder(order);
    if (!mounted) return;
    setState(() => submitting = false);
    showDialog(context: context, builder: (_) => AlertDialog(
      icon: const Icon(Icons.check_circle, color: Colors.green, size: 42),
      title: const Text('Order submitted!'),
      content: Text('Your order ${order.id} has been created. ${order.fulfillment} • ${order.paymentMethod}. Estimated total: ${peso(order.estimatedTotal)}. Staff will confirm the actual weight and payment.'),
      actions: [
        TextButton(
          onPressed: () { Navigator.pop(context); widget.onCreated(); },
          child: const Text('View my orders'),
        ),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final service = services[selectedService];
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SectionTitle('Create an order'),
        const SizedBox(height: 5),
        const Text('Choose a service and enter your estimated laundry weight.', style: TextStyle(color: Colors.blueGrey)),
        const SizedBox(height: 18),
        ...List.generate(services.length, (i) {
          final s = services[i];
          final selected = selectedService == i;
          return GestureDetector(
            onTap: () => setState(() => selectedService = i),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: selected ? paleBlue : Colors.white,
                border: Border.all(color: selected ? blue : const Color(0xFFDCE6F1), width: selected ? 1.7 : 1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(children: [
                CircleAvatar(
                  backgroundColor: selected ? blue : const Color(0xFFEAF0F6),
                  foregroundColor: selected ? Colors.white : navy,
                  child: Icon(s['icon'] as IconData),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold, color: navy)),
                  Text(s['description'] as String, style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
                ])),
                Text('${peso(s['price'] as double)}/kg', style: const TextStyle(fontWeight: FontWeight.bold, color: blue)),
                if (selected) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.check_circle, color: blue, size: 18)),
              ]),
            ),
          );
        }),
        const SizedBox(height: 8),
        const Text('Estimated laundry weight (kg)', style: TextStyle(fontWeight: FontWeight.bold, color: navy)),
        const SizedBox(height: 8),
        TextField(
          controller: weightController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(prefixIcon: Icon(Icons.scale_outlined), hintText: 'e.g. 3.5', suffixText: 'kg'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 18),
        const SectionTitle('Fulfillment option'),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: fulfillment,
          decoration: const InputDecoration(labelText: 'Choose pickup or delivery', prefixIcon: Icon(Icons.local_shipping_outlined)),
          items: const [DropdownMenuItem(value: 'Pickup', child: Text('Pickup at the laundry shop')), DropdownMenuItem(value: 'Delivery', child: Text('Delivery'))],
          onChanged: (v) => setState(() => fulfillment = v ?? 'Pickup'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: addressController,
          maxLines: 2,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Complete address (required)',
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: contactController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Customer contact number (required)',
            prefixIcon: Icon(Icons.phone_outlined),
            hintText: 'e.g. 09XXXXXXXXX',
          ),
        ),
        if (fulfillment == 'Delivery') ...[
          const SizedBox(height: 5),
          const Text('Delivery availability and any delivery fee will be confirmed by staff.', style: TextStyle(fontSize: 11, color: Colors.blueGrey)),
        ],
        const SizedBox(height: 18),
        const SectionTitle('Payment method'),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: paymentMethod,
          decoration: const InputDecoration(labelText: 'Choose payment method', prefixIcon: Icon(Icons.payment_outlined)),
          items: const [DropdownMenuItem(value: 'Cash', child: Text('Cash')), DropdownMenuItem(value: 'Online Payment (Demo)', child: Text('Online Payment (Demo)'))],
          onChanged: (v) => setState(() => paymentMethod = v ?? 'Cash'),
        ),
        if (paymentMethod != 'Cash')
          const Padding(padding: EdgeInsets.only(top: 6), child: Text('Demo only: no money is charged. Staff must verify payment and mark the order as Paid.', style: TextStyle(fontSize: 11, color: Colors.deepOrange))),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: paleBlue, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('ESTIMATED ORDER TOTAL', style: TextStyle(fontSize: 11, color: navy, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 6),
            Text(peso(weight > 0 ? weight * rate : 0), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: blue)),
            Text('${service['name']} • ${peso(rate)} per kg', style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
            const SizedBox(height: 5),
            const Text('Final price is based on the actual weight recorded by staff.', style: TextStyle(color: Colors.blueGrey, fontSize: 11)),
          ]),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: submitting ? null : submit,
          style: FilledButton.styleFrom(backgroundColor: blue, padding: const EdgeInsets.symmetric(vertical: 16)),
          child: submitting
            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : const Text('Submit Order'),
        ),
      ],
    );
  }
}

class CustomerOrdersScreen extends StatelessWidget {
  final List<LaundryOrder> orders;
  const CustomerOrdersScreen({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SectionTitle('My orders'),
        const SizedBox(height: 12),
        if (orders.isEmpty)
          const EmptyState(message: 'Your orders will appear here after you submit one.')
        else
          ...orders.map((o) => OrderTile(order: o, expanded: true)),
      ],
    );
  }
}

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});
  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  String filter = 'All';

  Future<void> logout() async {
    final yes = await confirmAction(context, 'Log out?', 'Are you sure you want to log out of the admin page?');
    if (yes && mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          final all = store.orders;
          final active = all.where((o) => o.status != 'Completed').length;
          final unpaid = all.where((o) => o.paymentStatus != 'Paid').length;
          final revenue = all.where((o) => o.paymentStatus == 'Paid').fold<double>(0, (sum, o) => sum + o.finalTotal);
          final filtered = filter == 'All' ? all : all.where((o) => o.status == filter).toList();

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(gradient: const LinearGradient(colors: [navy, blue]), borderRadius: BorderRadius.circular(20)),
                child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('LAUNDRY OPERATIONS', style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1.3, fontWeight: FontWeight.bold)),
                  SizedBox(height: 7),
                  Text('Manage your orders', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
                  SizedBox(height: 5),
                  Text('Record actual weights, update progress, and confirm payments.', style: TextStyle(color: Colors.white, fontSize: 12)),
                ]),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: StatCard(label: 'All Orders', value: '${all.length}', icon: Icons.receipt_long)),
                const SizedBox(width: 9),
                Expanded(child: StatCard(label: 'Active', value: '$active', icon: Icons.autorenew)),
                const SizedBox(width: 9),
                Expanded(child: StatCard(label: 'Unpaid', value: '$unpaid', icon: Icons.payments_outlined)),
              ]),
              const SizedBox(height: 10),
              StatCard(label: 'Verified Revenue (Paid orders)', value: peso(revenue), icon: Icons.account_balance_wallet_outlined),
              const SizedBox(height: 22),
              const SectionTitle('Service price management'),
              const SizedBox(height: 10),
              const PriceManagementPanel(),
              const SizedBox(height: 22),
              const SectionTitle('Inventory management'),
              const SizedBox(height: 10),
              const InventoryPanel(),
              const SizedBox(height: 22),
              const SectionTitle('Order management'),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: filter,
                decoration: const InputDecoration(labelText: 'Filter by status', prefixIcon: Icon(Icons.filter_list)),
                items: ['All', ...statuses].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => filter = v ?? 'All'),
              ),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                const EmptyState(message: 'No orders found for this filter.')
              else
                ...filtered.map((o) => AdminOrderCard(order: o)),
            ],
          );
        },
      ),
    );
  }
}

class AdminOrderCard extends StatelessWidget {
  final LaundryOrder order;
  const AdminOrderCard({super.key, required this.order});

  Future<void> edit(BuildContext context) async {
    final weightController = TextEditingController(text: (order.actualWeight ?? order.estimatedWeight).toString());
    String status = order.status;
    String payment = order.paymentStatus;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text('Manage ${order.id}', style: const TextStyle(fontSize: 18)),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Customer: ${order.customer}'),
              Text('Service: ${order.service}'),
              Text('Estimated: ${order.estimatedWeight.toStringAsFixed(2)} kg'),
              const SizedBox(height: 14),
              TextField(
                controller: weightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Actual weight (kg)', prefixIcon: Icon(Icons.scale)),
                onChanged: (_) => setLocal(() {}),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: status,
                decoration: const InputDecoration(labelText: 'Laundry status'),
                items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setLocal(() => status = v ?? status),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: payment,
                decoration: const InputDecoration(labelText: 'Payment status'),
                items: const ['Unpaid', 'Paid'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setLocal(() => payment = v ?? payment),
              ),
              const SizedBox(height: 10),
              Text('Calculated total: ${peso((double.tryParse(weightController.text) ?? 0) * order.pricePerKg)}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: blue)),
              const Text('Enter the measured weight from the physical weighing scale.', style: TextStyle(fontSize: 11, color: Colors.blueGrey)),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Save changes')),
          ],
        ),
      ),
    );

    if (result == true) {
      final actual = double.tryParse(weightController.text.trim());
      if (actual == null || actual <= 0 || actual > 100) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Actual weight must be between 0.1 and 100 kg.')));
      } else {
        await store.updateOrder(order.copyWith(actualWeight: actual, status: status, paymentStatus: payment));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order updated successfully.')));
        }
      }
    }
    weightController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE1EAF3))),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(order.id, style: const TextStyle(fontWeight: FontWeight.w800, color: navy))),
            StatusChip(status: order.status),
          ]),
          const SizedBox(height: 8),
          Text(order.customer, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Text('${order.service} • ${order.fulfillment} • ${order.createdAt.toLocal().toString().substring(0, 16)}', style: const TextStyle(color: Colors.blueGrey, fontSize: 11)),
          Text('Address: ${order.deliveryAddress.isEmpty ? 'Not provided' : order.deliveryAddress}', style: const TextStyle(color: Colors.blueGrey, fontSize: 11)),
          Text('Contact: ${order.customerContact.isEmpty ? 'Not provided' : order.customerContact}', style: const TextStyle(color: Colors.blueGrey, fontSize: 11)),
          const Divider(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Weight: ${order.actualWeight == null ? 'Pending' : '${order.actualWeight!.toStringAsFixed(2)} kg'}', style: const TextStyle(fontSize: 12)),
            Text('Total: ${peso(order.finalTotal)}', style: const TextStyle(fontWeight: FontWeight.bold, color: blue)),
          ]),
          const SizedBox(height: 5),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Rate: ${peso(order.pricePerKg)}/kg', style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
            Text('Payment: ${order.paymentMethod} • ${order.paymentStatus}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: order.paymentStatus == 'Paid' ? Colors.green : Colors.deepOrange)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () => edit(context), icon: const Icon(Icons.edit_outlined, size: 18), label: const Text('Manage order'))),
            const SizedBox(width: 8),
            IconButton(tooltip: 'Remove order', onPressed: () async {
              final yes = await confirmAction(context, 'Remove order?', 'This permanently removes ${order.id} from the order list.');
              if (yes) await store.removeOrder(order.id);
            }, icon: const Icon(Icons.delete_outline, color: Colors.red)),
          ]),
        ]),
      ),
    );
  }
}

class OrderTile extends StatelessWidget {
  final LaundryOrder order;
  final bool expanded;
  const OrderTile({super.key, required this.order, this.expanded = false});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: Color(0xFFE1EAF3))),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(order.id, style: const TextStyle(fontWeight: FontWeight.bold, color: navy))),
            StatusChip(status: order.status),
          ]),
          const SizedBox(height: 8),
          Text(order.service, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text('Placed ${order.createdAt.toLocal().toString().substring(0, 16)}', style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
          if (expanded) ...[
            const Divider(height: 18),
            Text('Estimated weight: ${order.estimatedWeight.toStringAsFixed(2)} kg', style: const TextStyle(fontSize: 12)),
            Text('Actual weight: ${order.actualWeight == null ? 'Not yet recorded' : '${order.actualWeight!.toStringAsFixed(2)} kg'}', style: const TextStyle(fontSize: 12)),
            Text('Payment: ${order.paymentMethod} • ${order.paymentStatus}', style: const TextStyle(fontSize: 12)),
            Text('Address: ${order.deliveryAddress.isEmpty ? 'Not provided' : order.deliveryAddress}', style: const TextStyle(fontSize: 12)),
            Text('Contact number: ${order.customerContact.isEmpty ? 'Not provided' : order.customerContact}', style: const TextStyle(fontSize: 12)),
          ],
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(order.actualWeight == null ? 'Estimated total' : 'Final total', style: const TextStyle(color: Colors.blueGrey, fontSize: 12)),
            Text(peso(order.finalTotal), style: const TextStyle(fontWeight: FontWeight.w900, color: blue, fontSize: 16)),
          ]),
        ]),
      ),
    );
  }
}

Future<bool> confirmAction(BuildContext context, String title, String message) async {
  return await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title), content: Text(message),
      actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Confirm'))],
    ),
  ) ?? false;
}

class CustomerProfileScreen extends StatefulWidget {
  final String customerName;
  final String username;
  const CustomerProfileScreen({super.key, required this.customerName, required this.username});
  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  Future<void> clearHistory() async {
    final yes = await confirmAction(context, 'Delete order history?', 'All your laundry orders will be permanently removed.');
    if (yes) await store.removeCustomerOrders(widget.customerName);
  }

  Future<void> deleteAccount() async {
    final yes = await confirmAction(context, 'Delete account?', 'Your account and all its order history will be permanently deleted. This cannot be undone.');
    if (!yes) return;
    await store.removeCustomerOrders(widget.customerName);
    await AccountStore.delete(widget.username);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(18), children: [
      const SectionTitle('My profile'), const SizedBox(height: 14),
      Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const CircleAvatar(radius: 28, backgroundColor: paleBlue, child: Icon(Icons.person, color: blue, size: 30)),
        const SizedBox(height: 12), Text(widget.customerName, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: navy)),
        Text('@${widget.username}', style: const TextStyle(color: Colors.blueGrey)),
        const Divider(height: 24), const Text('Account details', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6), Text('Name: ${widget.customerName}'), Text('Username: ${widget.username}'),
      ]))),
      const SizedBox(height: 14),
      Card(color: Colors.white, child: Column(children: [
        ListTile(leading: const Icon(Icons.history), title: const Text('Delete order history'), subtitle: const Text('Remove all orders under this account'), onTap: clearHistory),
        const Divider(height: 1),
        ListTile(leading: const Icon(Icons.delete_forever, color: Colors.red), title: const Text('Delete account', style: TextStyle(color: Colors.red)), subtitle: const Text('Permanently delete your account and orders'), onTap: deleteAccount),
      ])),
      const Padding(padding: EdgeInsets.only(top: 10), child: Text('Account details are shown here. To change your name or username, contact the laundry staff.', style: TextStyle(fontSize: 11, color: Colors.blueGrey))),
    ]);
  }
}

class PriceEditDialog extends StatefulWidget {
  final String serviceName;
  final double currentPrice;

  const PriceEditDialog({
    super.key,
    required this.serviceName,
    required this.currentPrice,
  });

  @override
  State<PriceEditDialog> createState() => _PriceEditDialogState();
}

class _PriceEditDialogState extends State<PriceEditDialog> {
  late final TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(
      text: widget.currentPrice.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void savePrice() {
    final value = double.tryParse(controller.text.trim());
    if (value == null || value <= 0 || value > 100000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid price greater than ₱0.')),
      );
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Change ${widget.serviceName} price'),
      content: TextField(
        controller: controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          labelText: 'Price per kilogram (₱)',
          prefixText: '₱ ',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: savePrice,
          child: const Text('Save price'),
        ),
      ],
    );
  }
}

class PriceManagementPanel extends StatefulWidget {
  const PriceManagementPanel({super.key});

  @override
  State<PriceManagementPanel> createState() => _PriceManagementPanelState();
}

class _PriceManagementPanelState extends State<PriceManagementPanel> {
  bool saving = false;

  Future<void> editPrice(int index) async {
    final service = services[index];
    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) => PriceEditDialog(
        serviceName: service['name'] as String,
        currentPrice: service['price'] as double,
      ),
    );

    if (!mounted || result == null) return;
    setState(() {
      service['price'] = result;
      saving = true;
    });
    await PriceStore.save();
    if (!mounted) return;
    setState(() => saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${service['name']} updated to ${peso(result)}/kg.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE1EAF3))),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.price_change_outlined, color: blue),
              title: Text('Laundry service rates', style: TextStyle(fontWeight: FontWeight.bold, color: navy)),
              subtitle: Text('Changes are saved and shown to customers.'),
            ),
            ...List.generate(services.length, (index) {
              final service = services[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(service['name'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Price per kilogram'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(peso(service['price'] as double), style: const TextStyle(color: blue, fontWeight: FontWeight.bold)),
                    IconButton(tooltip: 'Edit price', onPressed: saving ? null : () => editPrice(index), icon: const Icon(Icons.edit_outlined)),
                  ],
                ),
              );
            }),
            if (saving) const LinearProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class InventoryPanel extends StatefulWidget {
  const InventoryPanel({super.key});
  @override
  State<InventoryPanel> createState() => _InventoryPanelState();
}

class _InventoryPanelState extends State<InventoryPanel> {
  static const keyName = 'lavanderia_inventory_v1';
  List<Map<String, dynamic>> items = [];
  bool loading = true;

  @override
  void initState() { super.initState(); loadItems(); }
  Future<void> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(keyName);
    if (raw == null) {
      items = [{'name':'Detergent','quantity':10,'unit':'packs'},{'name':'Fabric Conditioner','quantity':10,'unit':'bottles'},{'name':'Laundry Bags','quantity':20,'unit':'pcs'}];
      await saveItems();
    } else {
      try { items = (jsonDecode(raw) as List).map((e) => Map<String,dynamic>.from(e as Map)).toList(); } catch (_) { items = []; }
    }
    if (mounted) setState(() => loading = false);
  }
  Future<void> saveItems() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyName, jsonEncode(items));
    if (mounted) setState(() {});
  }
  Future<void> editItem({int? index}) async {
    final name = TextEditingController(text: index == null ? '' : items[index]['name'] as String);
    final qty = TextEditingController(text: index == null ? '0' : '${items[index]['quantity']}');
    final unit = TextEditingController(text: index == null ? 'pcs' : items[index]['unit'] as String);
    final result = await showDialog<bool>(context: context, builder: (dctx) => AlertDialog(
      title: Text(index == null ? 'Add inventory item' : 'Update inventory item'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: name, decoration: const InputDecoration(labelText:'Item name')), TextField(controller: qty, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText:'Quantity')), TextField(controller: unit, decoration: const InputDecoration(labelText:'Unit (pcs, packs, bottles)'))]),
      actions: [TextButton(onPressed:()=>Navigator.pop(dctx,false),child:const Text('Cancel')), FilledButton(onPressed:()=>Navigator.pop(dctx,true),child:const Text('Save'))],
    ));
    if (result == true && name.text.trim().isNotEmpty && (int.tryParse(qty.text) ?? -1) >= 0 && unit.text.trim().isNotEmpty) {
      final item = {'name':name.text.trim(),'quantity':int.parse(qty.text),'unit':unit.text.trim()};
      if (index == null) { items.add(item); } else { items[index] = item; }
      await saveItems();
    }
    name.dispose(); qty.dispose(); unit.dispose();
  }
  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()));
    return Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
      Row(children: [const Expanded(child: Text('Supplies and stock levels', style: TextStyle(fontWeight: FontWeight.bold, color: navy))), TextButton.icon(onPressed:()=>editItem(), icon:const Icon(Icons.add), label:const Text('Add item'))]),
      if (items.isEmpty) const Text('No inventory items yet.') else ...List.generate(items.length, (i) => ListTile(dense:true, contentPadding: EdgeInsets.zero, leading: const Icon(Icons.inventory_2_outlined, color: blue), title: Text(items[i]['name'] as String), subtitle: Text('Stock: ${items[i]['quantity']} ${items[i]['unit']}'), trailing: Wrap(children:[IconButton(tooltip:'Edit stock',onPressed:()=>editItem(index:i),icon:const Icon(Icons.edit_outlined)), IconButton(tooltip:'Remove item',onPressed:() async { final yes=await confirmAction(context,'Remove inventory item?','Remove ${items[i]['name']} from inventory?'); if(yes){items.removeAt(i); await saveItems();}},icon:const Icon(Icons.delete_outline,color:Colors.red))]))),
    ])));
  }
}

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color = blue;
    if (status == 'Ready for Pickup' || status == 'Completed') color = Colors.green;
    if (status == 'Order Received' || status == 'Weighing') color = Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(20)),
      child: Text(status, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const StatCard({super.key, required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE1EAF3))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: blue, size: 20),
        const SizedBox(height: 10),
        Text(value, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: navy)),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.blueGrey)),
      ]),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: navy));
}

class EmptyState extends StatelessWidget {
  final String message;
  const EmptyState({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE1EAF3))),
      child: Column(children: [
        const Icon(Icons.local_laundry_service_outlined, color: blue, size: 38),
        const SizedBox(height: 10),
        Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.blueGrey)),
      ]),
    );
  }
}
