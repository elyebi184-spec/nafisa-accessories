
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
void main() {
  runApp(const NafisaApp());
}

const Color cream = Color(0xFFF8F4EC);
const Color gold = Color(0xFFC5A46D);
const Color brown = Color(0xFF49382D);
const Color dark = Color(0xFF29231F);

class NafisaApp extends StatelessWidget {
  const NafisaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NAFISA ACCESSORIES',
      theme: ThemeData(
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          primary: brown,
          surface: cream,
        ),
        fontFamily: 'Arial',
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
 List<Map<String, dynamic>> categories = [];

bool isLoadingCategories = true;

  final List<Map<String, dynamic>> products = [
    {
      'name': 'گردنبند ظریف طلایی',
      'price': '۸۵۰٬۰۰۰',
      'amount': 850000,
      'image': 'assets/images/necklace.jpg',
    },
    {
      'name': 'ساعت کلاسیک زنانه',
      'price': '۱٬۴۵۰٬۰۰۰',
      'amount': 1450000,
      'image': 'assets/images/watch.jpg',
    },
    {
      'name': 'عینک آفتابی شیک',
      'price': '۹۵۰٬۰۰۰',
      'amount': 950000,
      'image': 'assets/images/sunglasses.jpg',
    },
    {
      'name': 'کیف دستی مجلسی',
      'price': '۱٬۸۵۰٬۰۰۰',
      'amount': 1850000,
      'image': 'assets/images/bag.jpg',
    },
  ];

  final List<Map<String, dynamic>> cart = [];
bool isLoadingProducts = false;
int? selectedCategoryId;

@override
void initState() {
  super.initState();
  loadProducts();
  loadStoreCategories();
}
Future<void> loadStoreCategories() async {
  try {
    final response = await http.get(
      Uri.parse(
        'https://nafisa-accessories-api.onrender.com/api/categories',
      ),
    );

    if (response.statusCode != 200) {
      throw Exception('خطا در دریافت دسته‌بندی‌ها');
    }

    final decoded = jsonDecode(
      utf8.decode(response.bodyBytes),
    );

    final List<dynamic> data = decoded['data'];

    if (!mounted) return;

    setState(() {
      categories = data.map((item) {
        final slug = item['slug']?.toString() ?? '';

        IconData categoryIcon;

        switch (slug) {
          case 'jewelry':
            categoryIcon = Icons.diamond_outlined;
            break;
          case 'watches':
            categoryIcon = Icons.watch_outlined;
            break;
          case 'sunglasses':
            categoryIcon = Icons.visibility_outlined;
            break;
          case 'bags-leather':
            categoryIcon = Icons.shopping_bag_outlined;
            break;
          case 'hair-accessories':
            categoryIcon = Icons.face_retouching_natural_outlined;
            break;
          case 'beauty-cosmetics':
            categoryIcon = Icons.brush_outlined;
            break;
          case 'scarves':
            categoryIcon = Icons.checkroom_outlined;
            break;
          default:
            categoryIcon = Icons.category_outlined;
        }

        return {
  'id': int.parse(item['id'].toString()),
  'name': item['name']?.toString() ?? '',
  'slug': slug,
  'icon': categoryIcon,
};
      }).toList();

      isLoadingCategories = false;
    });
  } catch (error) {
    if (!mounted) return;

    setState(() {
      isLoadingCategories = false;
    });

    debugPrint('Categories API error: $error');
  }
}

Future<void> loadProducts() async {
  setState(() {
    isLoadingProducts = true;
  });

  try {
    final response = await http.get(
      Uri.parse(
        'https://nafisa-accessories-api.onrender.com/api/products',
      ),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      final List<dynamic> data = decoded['data'];

      if (!mounted) return;

      setState(() {
        products
          ..clear()
          ..addAll(data.map((item) {
            final amount = int.parse(
              item['price_toman'].toString(),
            );

            return {
  'id': item['id'],
  'category_id': item['category_id'] == null
    ? null
    : int.parse(item['category_id'].toString()),
  'name': item['name'],
  'price': amount.toString(),
              'amount': amount,
              'image': item['image_url'] ?? 'assets/images/necklace.jpg',
              'image_url': item['image_url'],
            };
          }));

        isLoadingProducts = false;
      });
    } else {
      throw Exception('خطا در دریافت محصولات');
    }
  } catch (error) {
    if (!mounted) return;

    setState(() {
      isLoadingProducts = false;
    });

    debugPrint('Products API error: $error');
  }
}

List<Map<String, dynamic>> get filteredProducts {
  if (selectedCategoryId == null) {
    return products;
  }

  return products.where((product) {
    return product['category_id'] == selectedCategoryId;
  }).toList();
}


  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: cream,
          elevation: 0,
          centerTitle: true,
          title: const Column(
            children: [
              Text(
                '𝐍𝐀𝐅𝐈𝐒𝐀',
                style: TextStyle(
                  color: brown,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
              Text(
                'ACCESSORIES',
                style: TextStyle(
                  color: gold,
                  fontSize: 11,
                  letterSpacing: 4,
                ),
              ),
            ],
          ),
          actions: [
IconButton(
  tooltip: 'مدیریت فروشگاه',
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminLoginPage(),
      ),
    );
  },
  icon: const Icon(
    Icons.admin_panel_settings_outlined,
    color: brown,
  ),
),
  Padding(
    padding: const EdgeInsets.only(left: 12),
    child: Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          onPressed: () async {
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => CartPage(cart: cart),
    ),
  );

  setState(() {});
},
          icon: const Icon(
            Icons.shopping_bag_outlined,
            color: brown,
          ),
        ),
        if (cart.isNotEmpty)
          Positioned(
            top: 3,
            right: 3,
            child: CircleAvatar(
              radius: 9,
              backgroundColor: gold,
              child: Text(
                '${cart.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
              ),
            ),
          ),
      ],
    ),
  ),
],
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 35,
                ),
                decoration: BoxDecoration(
                  color: brown,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    const Text(
                      'ELEGANCE IN EVERY DETAIL',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: gold,
                        fontSize: 13,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'زیبایی در جزئیات است',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'انتخابی خاص برای استایلی متفاوت',
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 22),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: gold,
                        side: const BorderSide(color: gold),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 12,
                        ),
                      ),
                      onPressed: () {},
                      child: const Text('مشاهده محصولات'),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Text(
                  'دسته‌بندی محصولات',
                  style: TextStyle(
                    color: brown,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(
  height: 115,
  child: isLoadingCategories
      ? const Center(
          child: CircularProgressIndicator(),
        )
      : categories.isEmpty
          ? const Center(
              child: Text('دسته‌بندی فعالی وجود ندارد'),
            )
          : ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: categories.length + 1,
              itemBuilder: (context, index) {
if (index == 0) {
  return GestureDetector(
    onTap: () {
      setState(() {
        selectedCategoryId = null;
      });
    },
    child: Container(
      width: 100,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: selectedCategoryId == null ? cream : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selectedCategoryId == null ? brown : gold.withOpacity(0.35),
          width: selectedCategoryId == null ? 2 : 1,
        ),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.grid_view_rounded, color: brown, size: 30),
          SizedBox(height: 9),
          Text(
            'همه محصولات',
            textAlign: TextAlign.center,
            style: TextStyle(color: brown, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

final item = categories[index - 1];
                
                return GestureDetector(
  onTap: () {
    setState(() {
      selectedCategoryId = item['id'] as int;
    });
  },
  child: Container(
    width: 100,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: gold.withOpacity(0.35),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item['icon'] as IconData,
                        color: gold,
                        size: 30,
                      ),
                      const SizedBox(height: 9),
                      Text(
                        item['name']?.toString() ?? '',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: brown,
                          fontSize: 12,
                         ),
                      ),
                    ],
                  ),
                ),
              );
              },
            ),
),
                  
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                child: Text(
                  'محصولات منتخب',
                  style: TextStyle(
                    color: brown,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              
LayoutBuilder(
  builder: (context, constraints) {
    final int columns = constraints.maxWidth >= 900 ? 4 : 2;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      itemCount: filteredProducts.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (context, index) {
        final product = filteredProducts[index];

        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: gold.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: product['image_url'] != null
    ? Image.network(
        product['image_url'],
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Image.asset(
            'assets/images/necklace.jpg',
            fit: BoxFit.cover,
          );
        },
      )
    : Image.asset(
        product['image'],
        width: double.infinity,
        fit: BoxFit.cover,
      ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                product['name'],
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: brown,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '${product['price']} تومان',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: dark,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 5),
              IconButton(
  onPressed: () {
    setState(() {
      cart.add(product);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${product['name']} به سبد خرید اضافه شد',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  },
  icon: const Icon(
    Icons.add_shopping_cart,
    color: gold,
    size: 25,
  ),
),
              
            ],
          ),
        );
      },
    );
  },
),

                
              const SizedBox(height: 30),
              Container(
                color: brown,
                padding: const EdgeInsets.all(22),
                child: const Column(
                  children: [
                    Text(
                      'NAFISA ACCESSORIES',
                      style: TextStyle(
                        color: gold,
                        fontSize: 17,
                        letterSpacing: 2,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'ظرافت، زیبایی و اصالت در انتخاب شما',
                      style: TextStyle(color: Colors.white70),
                    ),
SizedBox(height: 10),
Text(
  'طراحی و توسعه: الیاس ابراهیمی',
  style: TextStyle(
    color: gold,
    fontSize: 13,
    fontWeight: FontWeight.bold,
  ),
),
                    SizedBox(height: 10),
                    Text(
                      'تمام حقوق محفوظ است ©',
                      style: TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CartPage extends StatefulWidget {
  final List<Map<String, dynamic>> cart;

  const CartPage({super.key, required this.cart});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  int get totalPrice {
    return widget.cart.fold(
      0,
      (sum, product) => sum + (product['amount'] as int),
    );
  }

  String formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '٬',
    );
  }

  @override
  Widget build(BuildContext context) {
    final uniqueProducts = widget.cart
        .map((product) => product['name'])
        .toSet()
        .toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: cream,
        appBar: AppBar(
          title: const Text(
            'سبد خرید',
            style: TextStyle(color: brown),
          ),
          backgroundColor: cream,
          iconTheme: const IconThemeData(color: brown),
          centerTitle: true,
        ),
        body: widget.cart.isEmpty
            ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 75,
                      color: gold,
                    ),
                    SizedBox(height: 15),
                    Text(
                      'سبد خرید شما خالی است',
                      style: TextStyle(
                        color: brown,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: uniqueProducts.length,
                      itemBuilder: (context, index) {
                        final name = uniqueProducts[index];

                        final product = widget.cart.firstWhere(
                          (item) => item['name'] == name,
                        );

                        final count = widget.cart
                            .where((item) => item['name'] == name)
                            .length;

                        return Card(
                          color: Colors.white,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: product['image_url'] != null
    ? Image.network(
        product['image_url'],
        width: 85,
        height: 85,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Image.asset(
            'assets/images/necklace.jpg',
            width: 85,
            height: 85,
            fit: BoxFit.cover,
          );
        },
      )
    : Image.asset(
        product['image'],
        width: 85,
        height: 85,
        fit: BoxFit.cover,
      ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product['name'],
                                        style: const TextStyle(
                                          color: brown,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 7),
                                      Text(
                                        '${product['price']} تومان',
                                        style: const TextStyle(color: dark),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          IconButton(
                                            onPressed: () {
                                              setState(() {
                                                widget.cart.add(product);
                                              });
                                            },
                                            icon: const Icon(
                                              Icons.add_circle_outline,
                                              color: gold,
                                            ),
                                          ),
                                          Text('$count'),
                                          IconButton(
                                            onPressed: () {
                                              setState(() {
                                                widget.cart.remove(product);
                                              });
                                            },
                                            icon: const Icon(
                                              Icons.remove_circle_outline,
                                              color: brown,
                                            ),
                                          ),
                                          IconButton(
                                            onPressed: () {
                                              setState(() {
                                                widget.cart.removeWhere(
                                                  (item) =>
                                                      item['name'] == name,
                                                );
                                              });
                                            },
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.red,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'مبلغ کل:',
                              style: TextStyle(
                                color: brown,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${formatPrice(totalPrice)} تومان',
                              style: const TextStyle(
                                color: brown,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: brown,
                              foregroundColor: gold,
                              padding: const EdgeInsets.all(15),
                            ),
                            onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => CheckoutPage(
        cart: widget.cart,
      ),
    ),
  );
},
                            child: const Text('ادامه فرایند خرید'),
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

class CheckoutPage extends StatefulWidget {
  final List<Map<String, dynamic>> cart;

  const CheckoutPage({
    super.key,
    required this.cart,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final provinceController = TextEditingController();
  final cityController = TextEditingController();
  final addressController = TextEditingController();
  
final postalController = TextEditingController();
  final otpController = TextEditingController();

bool otpSent = false;
bool phoneVerified = false;

PlatformFile? receiptFile;
bool receiptSelected = false;
Uint8List? receiptBytes;
List<Map<String, dynamic>> provinces = [];
List<Map<String, dynamic>> cities = [];

int? selectedProvinceId;
String? selectedCity;

bool locationsLoading = true;

  int get totalPrice {
    return widget.cart.fold(
      0,
      (sum, product) => sum + (product['amount'] as int),
    );
  }

  String formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '٬',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    provinceController.dispose();
    cityController.dispose();
    addressController.dispose();
    postalController.dispose();
    otpController.dispose();
    super.dispose();
  }

@override
void initState() {
  super.initState();
  loadLocations();
}

Future<void> loadLocations() async {
  try {
    final provinceJson = await rootBundle.loadString(
      'assets/data/provinces.json',
    );

    final cityJson = await rootBundle.loadString(
      'assets/data/cities.json',
    );

    final provinceData = jsonDecode(provinceJson) as List;
    final cityData = jsonDecode(cityJson) as List;

    setState(() {
      provinces = provinceData
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      cities = cityData
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      locationsLoading = false;
    });
  } catch (e) {
    setState(() {
      locationsLoading = false;
    });

    debugPrint('خطا در بارگذاری استان‌ها و شهرها: $e');
  }
}

List<Map<String, dynamic>> get selectedProvinceCities {
  if (selectedProvinceId == null) {
    return [];
  }

  return cities
      .where((city) => city['province_id'] == selectedProvinceId)
      .toList();
}

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: cream,
        appBar: AppBar(
          title: const Text('تکمیل سفارش'),
          backgroundColor: cream,
          foregroundColor: brown,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'اطلاعات خریدار',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),
                const SizedBox(height: 18),

                _buildField(
                  'نام و نام خانوادگی',
                  nameController,
                ),
                _buildField(
                  'شماره موبایل',
                  phoneController,
                  keyboardType: TextInputType.phone,
                ),

const SizedBox(height: 8),

ElevatedButton(
  onPressed: () {
    if (phoneController.text.trim().length == 11) {
      setState(() {
        otpSent = true;
        phoneVerified = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('کد آزمایشی ۱۲۳۴۵۶ ارسال شد'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('شماره موبایل ۱۱ رقمی وارد کنید'),
        ),
      );
    }
  },
  style: ElevatedButton.styleFrom(
    backgroundColor: gold,
    foregroundColor: Colors.white,
  ),
  child: const Text('دریافت کد تأیید'),
),

if (otpSent) ...[
  const SizedBox(height: 12),

  TextFormField(
    controller: otpController,
    keyboardType: TextInputType.number,
    maxLength: 6,
    decoration: const InputDecoration(
      labelText: 'کد تأیید ۶ رقمی',
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(),
    ),
  ),

  ElevatedButton(
    onPressed: () {
      setState(() {
        phoneVerified = otpController.text.trim() == '123456';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            phoneVerified
                ? 'شماره موبایل تأیید شد'
                : 'کد واردشده صحیح نیست',
          ),
        ),
      );
    },
    child: const Text('تأیید کد'),
  ),

  if (phoneVerified)
    const Text(
      'شماره موبایل تأیید شده است ✓',
      style: TextStyle(color: Colors.green),
    ),
],


                const SizedBox(height: 24),
                const Text(
                  'نشانی تحویل سفارش',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),
                const SizedBox(height: 18),

               Padding(
  padding: const EdgeInsets.only(bottom: 14),
  child: DropdownButtonFormField<int>(
    value: selectedProvinceId,
    isExpanded: true,
    decoration: InputDecoration(
      labelText: 'استان',
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    items: provinces.map((province) {
      return DropdownMenuItem<int>(
        value: province['id'] as int,
        child: Text(province['name'] as String),
      );
    }).toList(),
    onChanged: locationsLoading
        ? null
        : (value) {
            setState(() {
              selectedProvinceId = value;
              selectedCity = null;
              cityController.clear();

              provinceController.text = provinces.firstWhere(
                (p) => p['id'] == value,
              )['name'];
            });
          },
    validator: (value) =>
        value == null ? 'لطفاً استان را انتخاب کنید' : null,
  ),
),

Padding(
  padding: const EdgeInsets.only(bottom: 14),
  child: DropdownButtonFormField<String>(
    value: selectedCity,
    isExpanded: true,
    decoration: InputDecoration(
      labelText: 'شهر',
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    items: selectedProvinceCities.map((city) {
      return DropdownMenuItem<String>(
        value: city['name'] as String,
        child: Text(city['name'] as String),
      );
    }).toList(),
    onChanged: selectedProvinceId == null || locationsLoading
        ? null
        : (value) {
            setState(() {
              selectedCity = value;
              cityController.text = value ?? '';
            });
          },
    validator: (value) =>
        value == null ? 'لطفاً شهر را انتخاب کنید' : null,
  ),
),
                _buildField('نشانی کامل', addressController, maxLines: 3),
                _buildField(
                  'کد پستی',
                  postalController,
                  keyboardType: TextInputType.number,
                ),

                const SizedBox(height: 24),
                const Text(
                  'روش پرداخت',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: gold),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.account_balance, color: gold),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'واریز کارت به کارت و ارسال رسید پرداخت',
                        ),
                      ),
                    ],
                  ),
                ),


const SizedBox(height: 16),

const Text(
  'تصویر رسید پرداخت',
  style: TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: brown,
  ),
),

const SizedBox(height: 12),

OutlinedButton.icon(
  

onPressed: () async {
  final file = await FilePicker.pickFile(
    type: FileType.image,
  );

  if (file != null) {
    final bytes = await file.readAsBytes();

    setState(() {
      receiptFile = file;
      receiptBytes = bytes;
      receiptSelected = true;
    });
  }
},


  icon: const Icon(Icons.upload_file),
  label: const Text('انتخاب تصویر رسید'),
  style: OutlinedButton.styleFrom(
    foregroundColor: brown,
    side: const BorderSide(color: gold),
    padding: const EdgeInsets.all(16),
  ),
),


if (receiptSelected && receiptFile != null) ...[
  const SizedBox(height: 12),

  Text(
    'فایل انتخاب‌شده: ${receiptFile!.name}',
    style: const TextStyle(
      color: Colors.green,
      fontWeight: FontWeight.bold,
    ),
  ),

  if (receiptBytes != null) ...[
    const SizedBox(height: 12),

    ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.memory(
        receiptBytes!,
        height: 220,
        width: double.infinity,
        fit: BoxFit.contain,
      ),
    ),
  ],
],



                const SizedBox(height: 24),
                const Text(
                  'خلاصه سفارش',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      _summaryRow(
                        'جمع محصولات',
                        '${formatPrice(totalPrice)} تومان',
                      ),
                      const Divider(height: 24),
                      _summaryRow(
                        'هزینه ارسال',
                        'پس از تعیین شهر محاسبه می‌شود',
                      ),
                      const Divider(height: 24),
                      _summaryRow(
                        'مبلغ قابل پرداخت',
                        '${formatPrice(totalPrice)} تومان + هزینه ارسال',
                        bold: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brown,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 17),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  
onPressed: () {
  if (!_formKey.currentState!.validate()) {
    return;
  }

  if (!phoneVerified) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ابتدا شماره موبایل خود را تأیید کنید'),
      ),
    );
    return;
  }

  if (!receiptSelected || receiptBytes == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('لطفاً تصویر رسید پرداخت را انتخاب کنید'),
      ),
    );
    return;
  }

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('اطلاعات سفارش با موفقیت بررسی شد'),
    ),
  );
},

                  child: const Text(
                    'ادامه و ثبت اطلاعات',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'لطفاً $label را وارد کنید';
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(
    String title,
    String value, {
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.left,
            style: TextStyle(
              color: brown,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool obscurePassword = true;

  Future<void> login() async {
    final phone = phoneController.text.trim();
    final password = passwordController.text;

    if (phone.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('شماره موبایل و رمز عبور را وارد کنید')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(
          'https://nafisa-accessories-api.onrender.com/api/admin/login',
        ),
        headers: {'Content-Type': 'application/json; charset=utf-8'},
        body: jsonEncode({
          'phone': phone,
          'password': password,
        }),
      );

      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (!mounted) return;

      if (response.statusCode == 200 && result['success'] == true) {
        final token = result['token'] as String;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AdminProductsPage(token: token),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'ورود ناموفق بود'),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ارتباط با سرور برقرار نشد')),
      );
      debugPrint('Admin login error: $error');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ورود مدیر فروشگاه'),
          backgroundColor: cream,
          foregroundColor: brown,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  const Icon(
                    Icons.admin_panel_settings_outlined,
                    size: 75,
                    color: gold,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'شماره موبایل مدیر',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'رمز عبور',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                      ),
                    ),
                    onSubmitted: (_) => isLoading ? null : login(),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brown,
                        foregroundColor: Colors.white,
                      ),
                      child: isLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text('ورود به پنل مدیریت'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminProductsPage extends StatefulWidget {
  final String token;

  const AdminProductsPage({
    super.key,
    required this.token,
  });

  @override
  State<AdminProductsPage> createState() => _AdminProductsPageState();
}

class _AdminProductsPageState extends State<AdminProductsPage> {
  List<dynamic> products = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadAdminProducts();
  }

  Future<void> loadAdminProducts() async {
    setState(() => isLoading = true);

    try {
      final response = await http.get(
        Uri.parse(
          'https://nafisa-accessories-api.onrender.com/api/admin/products',
        ),
        headers: {
          'Authorization': 'Bearer ${widget.token}',
        },
      );

      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (!mounted) return;

      if (response.statusCode == 200 && result['success'] == true) {
        setState(() {
          products = result['data'] ?? [];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'دریافت محصولات ناموفق بود'),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      setState(() => isLoading = false);
      debugPrint('Admin products error: $error');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ارتباط با سرور برقرار نشد')),
      );
    }
  }

Future<void> deactivateProduct(Map<String, dynamic> product) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('غیرفعال‌کردن محصول'),
      content: Text(
        'آیا می‌خواهید محصول «${product['name']}» غیرفعال شود؟',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('انصراف'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: const Text('غیرفعال کن'),
        ),
      ],
    ),
  );

  if (confirm != true) return;

  try {
    final response = await http.delete(
      Uri.parse(
        'https://nafisa-accessories-api.onrender.com/api/admin/products/${product['id']}',
      ),
      headers: {
        'Authorization': 'Bearer ${widget.token}',
      },
    );

    final result = jsonDecode(utf8.decode(response.bodyBytes));

    if (!mounted) return;

    if (response.statusCode == 200 && result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('محصول غیرفعال شد')),
      );
      loadAdminProducts();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'غیرفعال‌سازی ناموفق بود'),
        ),
      );
    }
  } catch (error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('ارتباط با سرور برقرار نشد')),
    );
    debugPrint('Deactivate product error: $error');
  }
}
Future<void> activateProduct(Map<String, dynamic> product) async {
  try {
    final response = await http.patch(
      Uri.parse(
        'https://nafisa-accessories-api.onrender.com/api/admin/products/${product['id']}',
      ),
      headers: {
        'Authorization': 'Bearer ${widget.token}',
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: utf8.encode(jsonEncode({
        'is_active': true,
      })),
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));

    if (response.statusCode == 200 && data['success'] == true) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('محصول دوباره فعال شد')),
      );

      loadAdminProducts();
    } else {
      throw Exception(data['message'] ?? 'خطا در فعال‌سازی محصول');
    }
  } catch (error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('خطا: $error')),
    );
  }
}


  String formatPrice(dynamic value) {
    final number = int.tryParse(value.toString()) ?? 0;
    final text = number.toString();
    final formatted = text.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
    return formatted.replaceAllMapped(
      RegExp(r'[0-9]'),
      (match) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(match.group(0)!)],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مدیریت محصولات'),
          backgroundColor: cream,
          foregroundColor: brown,
          actions: [
TextButton.icon(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminCategoriesPage(
          token: widget.token,
        ),
      ),
    );
  },
  icon: const Icon(Icons.category_outlined),
  label: const Text('دسته‌بندی‌ها'),
),
            IconButton(
              onPressed: loadAdminProducts,
              icon: const Icon(Icons.refresh),
              tooltip: 'بروزرسانی',
            ),
          ],
        ),

floatingActionButton: FloatingActionButton.extended(
  onPressed: () async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddProductPage(
          token: widget.token,
        ),
      ),
    );

    if (added == true) {
      loadAdminProducts();
    }
  },
  backgroundColor: brown,
  foregroundColor: Colors.white,
  icon: const Icon(Icons.add),
  label: const Text('افزودن محصول'),
),

        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : products.isEmpty
                ? const Center(
                    child: Text('هنوز محصولی ثبت نشده است'),
                  )
                : RefreshIndicator(
                    onRefresh: loadAdminProducts,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: cream,
                              child: Icon(
                                Icons.inventory_2_outlined,
                                color: brown,
                              ),
                            ),
                            title: Text(
                              product['name']?.toString() ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: brown,
                              ),
                            ),
                            subtitle: Text(
                              'قیمت: ${formatPrice(product['price_toman'])} تومان'
                              '\nموجودی: ${product['stock']}'
                              '\nوضعیت: ${product['is_active'] == true ? 'فعال' : 'غیرفعال'}',
                            ),

trailing: Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    IconButton(
      tooltip: 'ویرایش محصول',
      icon: const Icon(
        Icons.edit_outlined,
        color: gold,
      ),
      onPressed: () async {
        final updated = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (context) => EditProductPage(
              token: widget.token,
              product: Map<String, dynamic>.from(product),
            ),
          ),
        );

        if (updated == true) {
          loadAdminProducts();
        }
      },
    ),
    IconButton(
  tooltip: product['is_active'] == true
      ? 'غیرفعال‌کردن محصول'
      : 'فعال‌کردن محصول',
  icon: Icon(
    product['is_active'] == true
        ? Icons.visibility_off_outlined
        : Icons.visibility_outlined,
    color: product['is_active'] == true
        ? Colors.red
        : Colors.green,
  ),
  onPressed: () {
    if (product['is_active'] == true) {
      deactivateProduct(product);
    } else {
      activateProduct(product);
    }
  },
),
    
  ],
),

                          ),
                        );
                      },
                    ),
                  ),
      ),
    );
  }
}

class AddProductPage extends StatefulWidget {
  final String token;

  const AddProductPage({
    super.key,
    required this.token,
  });

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final nameController = TextEditingController();
  final skuController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final comparePriceController = TextEditingController();
  final stockController = TextEditingController(text: '0');
  final imageController = TextEditingController();

  List<dynamic> categories = [];
  int? selectedCategoryId;

  bool isLoadingCategories = true;
  bool isSaving = false;
Uint8List? selectedImageBytes;
String? selectedImageName;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }
Future<void> pickProductImage() async {
  final file = await FilePicker.pickFile(
    type: FileType.image,
  );

  if (file == null) return;

  try {
    final bytes = await file.readAsBytes();

    if (!mounted) return;

    setState(() {
      selectedImageBytes = bytes;
      selectedImageName = file.name;
    });
  } catch (error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('خواندن تصویر انتخاب‌شده ناموفق بود'),
      ),
    );
  }
}

  Future<void> loadCategories() async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://nafisa-accessories-api.onrender.com/api/categories',
        ),
      );

      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() {
          categories = result['data'] ?? [];
          if (categories.isNotEmpty) {
            selectedCategoryId = int.parse(
              categories.first['id'].toString(),
            );
          }
          isLoadingCategories = false;
        });
      } else {
        setState(() => isLoadingCategories = false);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => isLoadingCategories = false);
      debugPrint('Categories error: $error');
    }
  }

  int? parseNumber(String value) {
    var normalized = value.trim()
        .replaceAll(',', '')
        .replaceAll('٬', '')
        .replaceAll('۰', '0')
        .replaceAll('۱', '1')
        .replaceAll('۲', '2')
        .replaceAll('۳', '3')
        .replaceAll('۴', '4')
        .replaceAll('۵', '5')
        .replaceAll('۶', '6')
        .replaceAll('۷', '7')
        .replaceAll('۸', '8')
        .replaceAll('۹', '9')
        .replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9');

    return int.tryParse(normalized);
  }

  Future<void> saveProduct() async {

Future<String> uploadProductImage() async {
  if (selectedImageBytes == null || selectedImageName == null) {
    throw Exception('تصویری برای آپلود انتخاب نشده است');
  }

  final request = http.MultipartRequest(
    'POST',
    Uri.parse(
      'https://nafisa-accessories-api.onrender.com/api/admin/uploads/product-image',
    ),
  );

  request.headers['Authorization'] = 'Bearer ${widget.token}';

  final fileName = selectedImageName!.toLowerCase();

final MediaType contentType;

if (fileName.endsWith('.jpg') || fileName.endsWith('.jpeg')) {
  contentType = MediaType('image', 'jpeg');
} else if (fileName.endsWith('.png')) {
  contentType = MediaType('image', 'png');
} else if (fileName.endsWith('.webp')) {
  contentType = MediaType('image', 'webp');
} else {
  throw Exception('فرمت تصویر باید JPG، PNG یا WebP باشد');
}

request.files.add(
  http.MultipartFile.fromBytes(
    'file',
    selectedImageBytes!,
    filename: selectedImageName!,
    contentType: contentType,
  ),
);

  final streamedResponse = await request.send();
  final response = await http.Response.fromStream(streamedResponse);

  final result = jsonDecode(utf8.decode(response.bodyBytes));

  if ((response.statusCode == 200 || response.statusCode == 201) &&
      result['success'] == true) {
    return result['data']['url'].toString();
  }

  throw Exception(result['message'] ?? 'آپلود تصویر ناموفق بود');
}

    final name = nameController.text.trim();
    final price = parseNumber(priceController.text);
    final stock = parseNumber(stockController.text);
    final comparePrice = comparePriceController.text.trim().isEmpty
        ? null
        : parseNumber(comparePriceController.text);

    if (name.isEmpty || price == null || price <= 0 ||
        stock == null || stock < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('نام، قیمت معتبر و موجودی را وارد کنید'),
        ),
      );
      return;
    }

    if (comparePriceController.text.trim().isNotEmpty &&
        (comparePrice == null || comparePrice <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('قیمت قبلی معتبر نیست')),
      );
      return;
    }

    setState(() => isSaving = true);

    final sku = skuController.text.trim();
    final slug = sku.isNotEmpty
        ? 'product-${sku.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-')}-${DateTime.now().millisecondsSinceEpoch}'
        : 'product-${DateTime.now().millisecondsSinceEpoch}';

    final productData = {
      'name': name,
      'slug': slug,
      'category_id': selectedCategoryId,
      'sku': sku.isEmpty ? null : sku,
      'description': descriptionController.text.trim(),
      'price_toman': price,
      'compare_at_price_toman': comparePrice,
      'stock': stock,
      'image_url': imageController.text.trim().isEmpty
          ? null
          : imageController.text.trim(),
    };

    try {
if (selectedImageBytes != null) {
  final uploadedUrl = await uploadProductImage();
  productData['image_url'] = uploadedUrl;
}
      final response = await http.post(
        Uri.parse(
          'https://nafisa-accessories-api.onrender.com/api/admin/products',
        ),
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: utf8.encode(jsonEncode(productData)),
      );

      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (!mounted) return;

      if (response.statusCode == 201 && result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('محصول با موفقیت ثبت شد')),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'ثبت محصول ناموفق بود'),
          ),
        );
      }
       } catch (error) {
      debugPrint('Save product error: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطا: $error'),
          duration: const Duration(seconds: 8),
        ),
      );
    } finally { 
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Widget productField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    skuController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    comparePriceController.dispose();
    stockController.dispose();
    imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('افزودن محصول'),
          backgroundColor: cream,
          foregroundColor: brown,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 550),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  productField('نام محصول', nameController),
                  productField('کد کالا (اختیاری)', skuController),

                  const SizedBox(height: 4),
                  if (isLoadingCategories)
                    const Center(child: CircularProgressIndicator())
                  else if (categories.isEmpty)
                    const Text('دسته‌بندی فعالی در سرور وجود ندارد')
                  else
                    DropdownButtonFormField<int>(
                      initialValue: selectedCategoryId,
                      decoration: const InputDecoration(
                        labelText: 'دسته‌بندی محصول',
                        border: OutlineInputBorder(),
                      ),
                      items: categories.map((category) {
                        return DropdownMenuItem<int>(
                          value: int.parse(category['id'].toString()),
                          child: Text(category['name'].toString()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => selectedCategoryId = value);
                      },
                    ),

                  const SizedBox(height: 14),
                  productField(
                    'قیمت فروش (تومان)',
                    priceController,
                    keyboardType: TextInputType.number,
                  ),
                  productField(
                    'قیمت قبلی (اختیاری)',
                    comparePriceController,
                    keyboardType: TextInputType.number,
                  ),
                  productField(
                    'تعداد موجودی',
                    stockController,
                    keyboardType: TextInputType.number,
                  ),
                  productField(
                    'توضیحات محصول',
                    descriptionController,
                    maxLines: 4,
                  ),
                  Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    const SizedBox(height: 12),
    if (selectedImageBytes != null)
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(
          selectedImageBytes!,
          height: 200,
          fit: BoxFit.contain,
        ),
      )
    else
      const Text('هنوز تصویری انتخاب نشده است'),

    const SizedBox(height: 10),

    OutlinedButton.icon(
      onPressed: isSaving ? null : pickProductImage,
      icon: const Icon(Icons.image_outlined),
      label: Text(
        selectedImageName ?? 'انتخاب تصویر محصول از کامپیوتر',
      ),
    ),

    productField(
      'آدرس اینترنتی تصویر (اختیاری)',
      imageController,
      keyboardType: TextInputType.url,
    ),
  ],
),

                  const SizedBox(height: 12),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isSaving || isLoadingCategories
                          ? null
                          : saveProduct,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brown,
                        foregroundColor: Colors.white,
                      ),
                      child: isSaving
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text('ثبت محصول'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class EditProductPage extends StatefulWidget {
  final String token;
  final Map<String, dynamic> product;

  const EditProductPage({
    super.key,
    required this.token,
    required this.product,
  });

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  late final TextEditingController nameController;
  late final TextEditingController skuController;
  late final TextEditingController descriptionController;
  late final TextEditingController priceController;
  late final TextEditingController comparePriceController;
  late final TextEditingController stockController;
  late final TextEditingController imageController;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    nameController = TextEditingController(
      text: product['name']?.toString() ?? '',
    );
    skuController = TextEditingController(
      text: product['sku']?.toString() ?? '',
    );
    descriptionController = TextEditingController(
      text: product['description']?.toString() ?? '',
    );
    priceController = TextEditingController(
      text: product['price_toman']?.toString() ?? '',
    );
    comparePriceController = TextEditingController(
      text: product['compare_at_price_toman']?.toString() ?? '',
    );
    stockController = TextEditingController(
      text: product['stock']?.toString() ?? '0',
    );
    imageController = TextEditingController(
      text: product['image_url']?.toString() ?? '',
    );
  }

  int? parseNumber(String value) {
    final normalized = value.trim()
        .replaceAll(',', '')
        .replaceAll('٬', '')
        .replaceAll('۰', '0')
        .replaceAll('۱', '1')
        .replaceAll('۲', '2')
        .replaceAll('۳', '3')
        .replaceAll('۴', '4')
        .replaceAll('۵', '5')
        .replaceAll('۶', '6')
        .replaceAll('۷', '7')
        .replaceAll('۸', '8')
        .replaceAll('۹', '9');

    return int.tryParse(normalized);
  }

  Future<void> saveChanges() async {
    final price = parseNumber(priceController.text);
    final stock = parseNumber(stockController.text);
    final compareText = comparePriceController.text.trim();
    final comparePrice = compareText.isEmpty
        ? null
        : parseNumber(compareText);

    if (nameController.text.trim().isEmpty ||
        price == null ||
        price <= 0 ||
        stock == null ||
        stock < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('نام، قیمت معتبر و موجودی را بررسی کنید'),
        ),
      );
      return;
    }

    if (compareText.isNotEmpty &&
        (comparePrice == null || comparePrice <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('قیمت قبلی معتبر نیست')),
      );
      return;
    }

    setState(() => isSaving = true);

    final data = {
      'name': nameController.text.trim(),
      'sku': skuController.text.trim().isEmpty
          ? null
          : skuController.text.trim(),
      'description': descriptionController.text.trim(),
      'price_toman': price,
      'compare_at_price_toman': comparePrice,
      'stock': stock,
      'image_url': imageController.text.trim().isEmpty
          ? null
          : imageController.text.trim(),
    };

    try {
      final response = await http.patch(
        Uri.parse(
          'https://nafisa-accessories-api.onrender.com/api/admin/products/${widget.product['id']}',
        ),
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: utf8.encode(jsonEncode(data)),
      );

      final result = jsonDecode(utf8.decode(response.bodyBytes));

      if (!mounted) return;

      if (response.statusCode == 200 && result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('محصول با موفقیت ویرایش شد')),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'ویرایش محصول ناموفق بود'),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ارتباط با سرور برقرار نشد')),
      );
      debugPrint('Edit product error: $error');
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  Widget editField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    skuController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    comparePriceController.dispose();
    stockController.dispose();
    imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ویرایش محصول'),
          backgroundColor: cream,
          foregroundColor: brown,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 550),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  editField('نام محصول', nameController),
                  editField('کد کالا', skuController),
                  editField(
                    'قیمت فروش (تومان)',
                    priceController,
                    keyboardType: TextInputType.number,
                  ),
                  editField(
                    'قیمت قبلی (تومان)',
                    comparePriceController,
                    keyboardType: TextInputType.number,
                  ),
                  editField(
                    'موجودی',
                    stockController,
                    keyboardType: TextInputType.number,
                  ),
                  editField(
                    'توضیحات',
                    descriptionController,
                    maxLines: 4,
                  ),
                  editField(
                    'آدرس اینترنتی تصویر',
                    imageController,
                    keyboardType: TextInputType.url,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brown,
                        foregroundColor: Colors.white,
                      ),
                      child: isSaving
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text('ذخیره تغییرات'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminCategoriesPage extends StatefulWidget {
  final String token;

  const AdminCategoriesPage({
    super.key,
    required this.token,
  });

  @override
  State<AdminCategoriesPage> createState() =>
      _AdminCategoriesPageState();
}

class _AdminCategoriesPageState
    extends State<AdminCategoriesPage> {
  List<Map<String, dynamic>> categories = [];
  bool isLoading = false;
  bool isSaving = false;

  static const String apiUrl =
      'https://nafisa-accessories-api.onrender.com/api/admin/categories';

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer ${widget.token}',
        },
      );

      final decoded = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if (response.statusCode == 200 &&
          decoded['success'] == true) {
        final List<dynamic> data = decoded['data'];

        if (!mounted) return;

        setState(() {
          categories = data
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
        });
      } else {
        throw Exception(
          decoded['message'] ?? 'خطا در دریافت دسته‌بندی‌ها',
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<bool> saveCategory({
    int? id,
    required String name,
    required String slug,
    required String description,
  }) async {
    try {
      final body = {
        'name': name.trim(),
        'slug': slug.trim().toLowerCase(),
        'description': description.trim(),
      };

      final response = id == null
          ? await http.post(
              Uri.parse(apiUrl),
              headers: {
                'Authorization': 'Bearer ${widget.token}',
                'Content-Type': 'application/json; charset=utf-8',
              },
              body: utf8.encode(jsonEncode(body)),
            )
          : await http.patch(
              Uri.parse('$apiUrl/$id'),
              headers: {
                'Authorization': 'Bearer ${widget.token}',
                'Content-Type': 'application/json; charset=utf-8',
              },
              body: utf8.encode(jsonEncode(body)),
            );

      final decoded = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if ((response.statusCode == 200 ||
              response.statusCode == 201) &&
          decoded['success'] == true) {
        if (!mounted) return true;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              id == null
                  ? 'دسته‌بندی اضافه شد'
                  : 'دسته‌بندی ویرایش شد',
            ),
          ),
        );

        await loadCategories();
        return true;
      }

      throw Exception(
        decoded['message'] ?? 'ذخیره دسته‌بندی ناموفق بود',
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطا: $error')),
        );
      }
      return false;
    }
  }

  Future<void> showCategoryDialog({
    Map<String, dynamic>? category,
  }) async {
    final nameController = TextEditingController(
      text: category?['name']?.toString() ?? '',
    );
    final slugController = TextEditingController(
      text: category?['slug']?.toString() ?? '',
    );
    final descriptionController = TextEditingController(
      text: category?['description']?.toString() ?? '',
    );

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(
              category == null
                  ? 'افزودن دسته‌بندی'
                  : 'ویرایش دسته‌بندی',
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'نام دسته‌بندی',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: slugController,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'شناسه انگلیسی (مانند jewelry)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'توضیحات',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text('انصراف'),
              ),
              ElevatedButton(
                onPressed: isSaving
                    ? null
                    : () async {
                        if (nameController.text.trim().isEmpty ||
                            slugController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'نام و شناسه دسته‌بندی الزامی است',
                              ),
                            ),
                          );
                          return;
                        }

                        setState(() {
                          isSaving = true;
                        });

                        final saved = await saveCategory(
                          id: category == null
                              ? null
                              : int.tryParse(
                                  category['id'].toString(),
                                ),
                          name: nameController.text,
                          slug: slugController.text,
                          description: descriptionController.text,
                        );

                        if (mounted) {
                          setState(() {
                            isSaving = false;
                          });
                        }

                        if (saved && dialogContext.mounted) {
                          Navigator.pop(dialogContext, true);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: brown,
                  foregroundColor: Colors.white,
                ),
                child: const Text('ذخیره'),
              ),
            ],
          ),
        );
      },
    );

    nameController.dispose();
    slugController.dispose();
    descriptionController.dispose();

    if (result == true) {
      loadCategories();
    }
  }

  Future<void> toggleCategory(
    Map<String, dynamic> category,
  ) async {
    final id = category['id'];
    final isActive = category['is_active'] == true;

    try {
      final response = await http.patch(
        Uri.parse('$apiUrl/$id'),
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: utf8.encode(
          jsonEncode({
            'is_active': !isActive,
          }),
        ),
      );

      final decoded = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if (response.statusCode == 200 &&
          decoded['success'] == true) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isActive
                  ? 'دسته‌بندی غیرفعال شد'
                  : 'دسته‌بندی فعال شد',
            ),
          ),
        );

        loadCategories();
      } else {
        throw Exception(
          decoded['message'] ?? 'تغییر وضعیت ناموفق بود',
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مدیریت دسته‌بندی‌ها'),
          backgroundColor: cream,
          foregroundColor: brown,
          actions: [
            IconButton(
              onPressed: loadCategories,
              icon: const Icon(Icons.refresh),
              tooltip: 'بروزرسانی',
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => showCategoryDialog(),
          backgroundColor: brown,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: const Text('افزودن دسته‌بندی'),
        ),
        body: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : categories.isEmpty
                ? const Center(
                    child: Text('هنوز دسته‌بندی‌ای ثبت نشده است'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: categories.length,
itemBuilder: (context, index) {
                      final category = categories[index];
                      final isActive =
                          category['is_active'] == true;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(
                            category['name']?.toString() ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${category['slug'] ?? ''}\n'
                            '${isActive ? 'فعال' : 'غیرفعال'}',
                          ),
                          isThreeLine: true,
                          leading: Icon(
                            Icons.category_outlined,
                            color: isActive ? brown : Colors.grey,
                          ),
                          trailing: Wrap(
                            spacing: 0,
                            children: [
                              IconButton(
                                tooltip: 'ویرایش',
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: gold,
                                ),
                                onPressed: () {
                                  showCategoryDialog(
                                    category: category,
                                  );
                                },
                              ),
                              IconButton(
                                tooltip: isActive
                                    ? 'غیرفعال کردن'
                                    : 'فعال کردن',
                                icon: Icon(
                                  isActive
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: isActive
                                      ? Colors.red
                                      : Colors.green,
                                ),
                                onPressed: () {
                                  toggleCategory(category);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}




    