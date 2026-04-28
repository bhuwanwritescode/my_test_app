import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

// ─── SIMPLE CART STATE ───

class CartItem {
  final String name;
  final double price;
  final String category;
  int quantity;

  CartItem({required this.name, required this.price, required this.category, this.quantity = 1});
}

class Cart extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  double get total => _items.fold(0, (sum, item) => sum + item.price * item.quantity);

  void add(CartItem item) {
    final existing = _items.where((i) => i.name == item.name).toList();
    if (existing.isNotEmpty) {
      existing.first.quantity++;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void remove(String name) {
    _items.removeWhere((i) => i.name == name);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

final cart = Cart();

// ─── PRODUCT DATA ───

class Product {
  final int id;
  final String name;
  final double price;
  final String category;
  final IconData icon;
  final double rating;
  final int reviews;
  final String description;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.icon,
    required this.rating,
    required this.reviews,
    required this.description,
  });
}

final List<Map<String, dynamic>> categories = [
  {'label': 'Electronics', 'icon': Icons.devices},
  {'label': 'Fashion', 'icon': Icons.checkroom},
  {'label': 'Home', 'icon': Icons.home},
  {'label': 'Books', 'icon': Icons.book},
  {'label': 'Sports', 'icon': Icons.sports_soccer},
  {'label': 'Toys', 'icon': Icons.toys},
  {'label': 'Beauty', 'icon': Icons.face},
  {'label': 'Garden', 'icon': Icons.yard},
];

final List<Product> allProducts = List.generate(30, (i) {
  final cat = categories[i % categories.length];
  return Product(
    id: i,
    name: '${cat['label']} Item ${(i ~/ categories.length) + 1}',
    price: (i + 1) * 19.99,
    category: cat['label'] as String,
    icon: cat['icon'] as IconData,
    rating: 3.0 + (i % 3),
    reviews: (i + 1) * 42,
    description:
        'This is a great ${(cat['label'] as String).toLowerCase()} product. '
        'High quality materials and excellent craftsmanship. '
        'Perfect for everyday use. Rated ${3.0 + (i % 3)} stars by ${(i + 1) * 42} customers.',
  );
});

// ─── APP ───

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Test Shop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

// ─── HOME PAGE ───

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    cart.addListener(_onCartChanged);
  }

  @override
  void dispose() {
    cart.removeListener(_onCartChanged);
    super.dispose();
  }

  void _onCartChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('home_screen'),
      appBar: AppBar(
        key: const Key('home_appbar'),
        backgroundColor: Colors.orange.shade700,
        title: const Text('Test Shop', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          Stack(
            children: [
              IconButton(
                key: const Key('cart_button'),
                icon: const Icon(Icons.shopping_cart, color: Colors.white),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CartPage()));
                },
              ),
              if (cart.itemCount > 0)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    key: const Key('cart_badge'),
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: Text('${cart.itemCount}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        key: const Key('home_scroll_view'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                key: const Key('search_field'),
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                ),
              ),
            ),

            // Banner
            Container(
              key: const Key('promo_banner'),
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.orange.shade300, Colors.orange.shade700]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Big Sale!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  SizedBox(height: 4),
                  Text('Up to 50% off on electronics', style: TextStyle(fontSize: 14, color: Colors.white70)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Categories - horizontal scroll
            _sectionTitle('Categories', 'categories_title'),
            SizedBox(
              key: const Key('categories_scroll'),
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  return GestureDetector(
                    key: Key('category_$index'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CategoryPage(
                            categoryName: cat['label'] as String,
                            categoryIcon: cat['icon'] as IconData,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      width: 80,
                      margin: const EdgeInsets.only(right: 12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: Colors.orange.shade50,
                            child: Icon(cat['icon'] as IconData, color: Colors.orange.shade700),
                          ),
                          const SizedBox(height: 6),
                          Text(cat['label'] as String, style: const TextStyle(fontSize: 12), textAlign: TextAlign.center, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Deals - horizontal scroll
            _sectionTitle('Today\'s Deals', 'deals_title'),
            SizedBox(
              key: const Key('deals_scroll'),
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: 10,
                itemBuilder: (context, index) {
                  final product = allProducts[index];
                  final discount = (index + 1) * 5;
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailPage(product: product)));
                    },
                    child: Card(
                      key: Key('deal_card_$index'),
                      margin: const EdgeInsets.only(right: 12),
                      child: SizedBox(
                        width: 150,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Center(child: Icon(product.icon, size: 60, color: Colors.grey.shade400)),
                              ),
                              Text(product.name, key: Key('deal_title_$index'), style: const TextStyle(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Text('\$${product.price.toStringAsFixed(2)}', key: Key('deal_price_$index'), style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold)),
                              Text('$discount% off', style: TextStyle(fontSize: 12, color: Colors.green.shade700)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Recommended products - vertical list
            _sectionTitle('Recommended For You', 'recommended_title'),
            ListView.builder(
              key: const Key('recommended_list'),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 15,
              itemBuilder: (context, index) {
                final product = allProducts[index];
                return ListTile(
                  key: Key('product_tile_$index'),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailPage(product: product)));
                  },
                  leading: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(8)),
                    child: Icon(product.icon, color: Colors.grey.shade500),
                  ),
                  title: Text(product.name, key: Key('product_name_$index')),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('\$${product.price.toStringAsFixed(2)}', key: Key('product_price_$index'), style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          ...List.generate(5, (i) => Icon(
                            i < product.rating ? Icons.star : Icons.star_border,
                            size: 14,
                            color: Colors.amber,
                          )),
                          Text(' (${product.reviews})', style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    key: Key('add_to_cart_$index'),
                    icon: const Icon(Icons.add_shopping_cart),
                    onPressed: () {
                      cart.add(CartItem(name: product.name, price: product.price, category: product.category));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          key: Key('added_snackbar_$index'),
                          content: Text('${product.name} added to cart'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),

      // Bottom nav
      bottomNavigationBar: BottomNavigationBar(
        key: const Key('bottom_nav'),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.orange.shade700,
        currentIndex: 0,
        onTap: (index) {
          if (index == 3) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileFormPage()));
          } else if (index == 1) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const CartPage()));
          }
        },
        items: const [
          BottomNavigationBarItem(key: Key('nav_home'), icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(key: Key('nav_cart'), icon: Icon(Icons.shopping_cart), label: 'Cart'),
          BottomNavigationBarItem(key: Key('nav_orders'), icon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(key: Key('nav_profile'), icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  static Widget _sectionTitle(String title, String keyName) {
    return Padding(
      key: Key(keyName),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}

// ─── CATEGORY PAGE ───

class CategoryPage extends StatelessWidget {
  final String categoryName;
  final IconData categoryIcon;

  const CategoryPage({super.key, required this.categoryName, required this.categoryIcon});

  @override
  Widget build(BuildContext context) {
    final products = allProducts.where((p) => p.category == categoryName).toList();
    return Scaffold(
      key: const Key('category_screen'),
      appBar: AppBar(
        key: const Key('category_appbar'),
        backgroundColor: Colors.orange.shade700,
        title: Text(categoryName, key: const Key('category_page_title'), style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: products.isEmpty
          ? const Center(child: Text('No products in this category', key: Key('empty_category')))
          : ListView.builder(
              key: const Key('category_product_list'),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return Card(
                  key: Key('cat_product_$index'),
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailPage(product: product)));
                    },
                    leading: CircleAvatar(
                      backgroundColor: Colors.orange.shade50,
                      child: Icon(product.icon, color: Colors.orange.shade700),
                    ),
                    title: Text(product.name, key: Key('cat_product_name_$index')),
                    subtitle: Row(
                      children: [
                        Text('\$${product.price.toStringAsFixed(2)}', style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        ...List.generate(5, (i) => Icon(
                          i < product.rating ? Icons.star : Icons.star_border,
                          size: 14,
                          color: Colors.amber,
                        )),
                      ],
                    ),
                    trailing: IconButton(
                      key: Key('cat_add_to_cart_$index'),
                      icon: const Icon(Icons.add_shopping_cart),
                      onPressed: () {
                        cart.add(CartItem(name: product.name, price: product.price, category: product.category));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${product.name} added to cart'), duration: const Duration(seconds: 1)),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ─── PRODUCT DETAIL PAGE ───

class ProductDetailPage extends StatelessWidget {
  final Product product;

  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('product_detail_screen'),
      appBar: AppBar(
        key: const Key('product_detail_appbar'),
        backgroundColor: Colors.orange.shade700,
        title: Text(product.name, key: const Key('product_detail_title'), style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        key: const Key('product_detail_scroll'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image placeholder
            Container(
              key: const Key('product_detail_image'),
              width: double.infinity,
              height: 250,
              color: Colors.grey.shade100,
              child: Icon(product.icon, size: 120, color: Colors.grey.shade400),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, key: const Key('detail_name'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('\$${product.price.toStringAsFixed(2)}', key: const Key('detail_price'), style: TextStyle(fontSize: 28, color: Colors.red.shade700, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),

                  // Rating
                  Row(
                    key: const Key('detail_rating_row'),
                    children: [
                      ...List.generate(5, (i) => Icon(
                        i < product.rating ? Icons.star : Icons.star_border,
                        size: 20,
                        color: Colors.amber,
                      )),
                      const SizedBox(width: 8),
                      Text('${product.reviews} reviews', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Category: ${product.category}', key: const Key('detail_category'), style: const TextStyle(fontSize: 14, color: Colors.grey)),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text('Description', key: Key('detail_desc_label'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(product.description, key: const Key('detail_description'), style: const TextStyle(fontSize: 14, height: 1.5)),
                  const SizedBox(height: 24),

                  // Add to cart button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      key: const Key('detail_add_to_cart'),
                      onPressed: () {
                        cart.add(CartItem(name: product.name, price: product.price, category: product.category));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            key: const Key('detail_added_snackbar'),
                            content: Text('${product.name} added to cart'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text('Add to Cart', style: TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Buy now button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      key: const Key('detail_buy_now'),
                      onPressed: () {
                        cart.add(CartItem(name: product.name, price: product.price, category: product.category));
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const CartPage()));
                      },
                      icon: const Icon(Icons.flash_on),
                      label: const Text('Buy Now', style: TextStyle(fontSize: 16)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.orange.shade700,
                        side: BorderSide(color: Colors.orange.shade700),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── CART PAGE ───

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  void initState() {
    super.initState();
    cart.addListener(_onCartChanged);
  }

  @override
  void dispose() {
    cart.removeListener(_onCartChanged);
    super.dispose();
  }

  void _onCartChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('cart_screen'),
      appBar: AppBar(
        key: const Key('cart_appbar'),
        backgroundColor: Colors.orange.shade700,
        title: Text('Cart (${cart.itemCount})', key: const Key('cart_title'), style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (cart.items.isNotEmpty)
            IconButton(
              key: const Key('clear_cart_button'),
              icon: const Icon(Icons.delete_sweep, color: Colors.white),
              onPressed: () {
                cart.clear();
              },
            ),
        ],
      ),
      body: cart.items.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Your cart is empty', key: Key('empty_cart_text'), style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    key: const Key('cart_list'),
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      return Card(
                        key: Key('cart_item_$index'),
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.orange.shade50,
                            child: Icon(Icons.shopping_bag, color: Colors.orange.shade700),
                          ),
                          title: Text(item.name, key: Key('cart_item_name_$index')),
                          subtitle: Text('\$${item.price.toStringAsFixed(2)} x ${item.quantity}', key: Key('cart_item_price_$index')),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '\$${(item.price * item.quantity).toStringAsFixed(2)}',
                                key: Key('cart_item_total_$index'),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                key: Key('remove_cart_item_$index'),
                                icon: Icon(Icons.remove_circle, color: Colors.red.shade400),
                                onPressed: () {
                                  cart.remove(item.name);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Cart summary
                Container(
                  key: const Key('cart_summary'),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 8, offset: const Offset(0, -2))],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text('\$${cart.total.toStringAsFixed(2)}', key: const Key('cart_total'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.red.shade700)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          key: const Key('checkout_button'),
                          onPressed: () {
                            cart.clear();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(key: Key('checkout_snackbar'), content: Text('Order placed successfully!'), duration: Duration(seconds: 2)),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Checkout', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// ─── PROFILE / FORM PAGE ───

class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({super.key});

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _zipController = TextEditingController();
  String _selectedCountry = 'United States';
  DateTime? _selectedDate;
  bool _newsletter = false;
  bool _submitted = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _zipController.dispose();
    super.dispose();
  }

  void _submitForm() {
    final hasAnyValue = _nameController.text.isNotEmpty ||
        _emailController.text.isNotEmpty ||
        _phoneController.text.isNotEmpty ||
        _addressController.text.isNotEmpty ||
        _cityController.text.isNotEmpty ||
        _zipController.text.isNotEmpty ||
        _selectedDate != null;
    if (hasAnyValue) {
      setState(() => _submitted = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('profile_screen'),
      appBar: AppBar(
        key: const Key('profile_appbar'),
        backgroundColor: Colors.orange.shade700,
        title: const Text('Profile', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        key: const Key('form_scroll_view'),
        padding: const EdgeInsets.all(16),
        child: _submitted ? _buildSuccess() : _buildForm(),
      ),
    );
  }

  Widget _buildSuccess() {
    return Center(
      key: const Key('success_container'),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 60),
          Icon(Icons.check_circle, size: 80, color: Colors.green.shade600),
          const SizedBox(height: 16),
          const Text('Profile Saved!', key: Key('success_title'), style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Name: ${_nameController.text}', key: const Key('success_name')),
          Text('Email: ${_emailController.text}', key: const Key('success_email')),
          Text('Phone: ${_phoneController.text}', key: const Key('success_phone')),
          Text('DOB: ${_selectedDate != null ? '${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.year}' : 'N/A'}', key: const Key('success_dob')),
          Text('Address: ${_addressController.text}', key: const Key('success_address')),
          Text('City: ${_cityController.text}', key: const Key('success_city')),
          Text('Zip: ${_zipController.text}', key: const Key('success_zip')),
          Text('Country: $_selectedCountry', key: const Key('success_country')),
          Text('Newsletter: ${_newsletter ? "Yes" : "No"}', key: const Key('success_newsletter')),
          const SizedBox(height: 24),
          ElevatedButton(
            key: const Key('back_button'),
            onPressed: () => setState(() => _submitted = false),
            child: const Text('Edit Profile'),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Shipping Information', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          TextFormField(
            key: const Key('name_field'),
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
          ),
          const SizedBox(height: 12),

          TextFormField(
            key: const Key('email_field'),
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder(), prefixIcon: Icon(Icons.email)),
          ),
          const SizedBox(height: 12),

          TextFormField(
            key: const Key('phone_field'),
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone)),
          ),
          const SizedBox(height: 12),

          // Date of Birth picker
          GestureDetector(
            key: const Key('dob_picker'),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate ?? DateTime(2000, 1, 1),
                firstDate: DateTime(1920),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() => _selectedDate = picked);
              }
            },
            child: AbsorbPointer(
              child: TextFormField(
                key: const Key('dob_field'),
                decoration: InputDecoration(
                  labelText: 'Date of Birth',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.calendar_today),
                  hintText: 'Select date',
                  suffixIcon: _selectedDate != null ? Icon(Icons.check, color: Colors.green.shade600) : null,
                ),
                controller: TextEditingController(
                  text: _selectedDate != null
                      ? '${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.year}'
                      : '',
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          TextFormField(
            key: const Key('address_field'),
            controller: _addressController,
            decoration: const InputDecoration(labelText: 'Address', border: OutlineInputBorder(), prefixIcon: Icon(Icons.location_on)),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: TextFormField(
                  key: const Key('city_field'),
                  controller: _cityController,
                  decoration: const InputDecoration(labelText: 'City', border: OutlineInputBorder()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  key: const Key('zip_field'),
                  controller: _zipController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Zip Code', border: OutlineInputBorder()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            key: const Key('country_dropdown'),
            initialValue: _selectedCountry,
            decoration: const InputDecoration(labelText: 'Country', border: OutlineInputBorder(), prefixIcon: Icon(Icons.flag)),
            items: const [
              DropdownMenuItem(value: 'United States', child: Text('United States')),
              DropdownMenuItem(value: 'Canada', child: Text('Canada')),
              DropdownMenuItem(value: 'United Kingdom', child: Text('United Kingdom')),
              DropdownMenuItem(value: 'India', child: Text('India')),
              DropdownMenuItem(value: 'Germany', child: Text('Germany')),
            ],
            onChanged: (v) => setState(() => _selectedCountry = v!),
          ),
          const SizedBox(height: 12),

          CheckboxListTile(
            key: const Key('newsletter_checkbox'),
            title: const Text('Subscribe to newsletter'),
            value: _newsletter,
            onChanged: (v) => setState(() => _newsletter = v!),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          const SizedBox(height: 20),

          ElevatedButton(
            key: const Key('submit_button'),
            onPressed: _submitForm,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Save Profile', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}
