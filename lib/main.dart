
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/services.dart';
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
  final List<Map<String, dynamic>> categories = const [
    {'name': 'زیورآلات', 'icon': Icons.diamond_outlined},
    {'name': 'ساعت', 'icon': Icons.watch_outlined},
    {'name': 'عینک', 'icon': Icons.visibility_outlined},
    {'name': 'کیف', 'icon': Icons.shopping_bag_outlined},
    {'name': 'آرایشی', 'icon': Icons.brush_outlined},
    {'name': 'شال و روسری', 'icon': Icons.checkroom_outlined},
  ];

  final List<Map<String, dynamic>> products = const [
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
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final item = categories[index];
                    return Container(
                      width: 100,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: gold.withOpacity(0.35)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item['icon'], color: gold, size: 30),
                          const SizedBox(height: 9),
                          Text(
                            item['name'],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: brown,
                              fontSize: 12,
                            ),
                          ),
                        ],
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
      itemCount: products.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (context, index) {
        final product = products[index];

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
                  child: Image.asset(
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
                                  child: Image.asset(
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



    