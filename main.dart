import 'package:flutter/material.dart';

const kPink = Color(0xFFE91E8C);
const kMaroon = Color(0xFF800020);
const kPurple = Color(0xFF6A1B9A);
const kBg = Color(0xFFFFF5FA);
const kCurrency = 'د.ع';

String money(int v) =>
    '${v.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',')} $kCurrency';

void main() => runApp(const StoreApp());

class Product {
  final String name, category, details;
  final int price;
  final Color color;
  final IconData icon;
  const Product(this.name, this.category, this.price, this.details, this.color, this.icon);
}

const categories = ['الكل', 'أقمشة', 'ملابس نسائية', 'شالات', 'ربطات', 'مستلزمات خياطة'];

const products = <Product>[
  Product('قماش حرير وردي', 'أقمشة', 35000, 'قطعة 2.5 متر', kPink, Icons.texture),
  Product('قماش شيفون بنفسجي', 'أقمشة', 28000, 'قطعة 2.5 متر', kPurple, Icons.texture),
  Product('قماش مخمل ماروني', 'أقمشة', 42000, 'قطعة 2.5 متر', kMaroon, Icons.texture),
  Product('فستان سهرة', 'ملابس نسائية', 85000, 'مقاسات S - XL', kMaroon, Icons.checkroom),
  Product('عباية كلوش', 'ملابس نسائية', 65000, 'مقاسات 52 - 58', kPurple, Icons.checkroom),
  Product('شال قطن', 'شالات', 12000, 'قطعة واحدة', kPink, Icons.dry_cleaning),
  Product('شال حرير', 'شالات', 20000, 'قطعة واحدة', kPurple, Icons.dry_cleaning),
  Product('ربطة شعر مخمل', 'ربطات', 3000, 'قطعة واحدة', kMaroon, Icons.favorite_border),
  Product('طقم ربطات', 'ربطات', 7000, '6 قطع', kPink, Icons.favorite_border),
  Product('خيوط تطريز', 'مستلزمات خياطة', 5000, 'علبة 24 لون', kPurple, Icons.content_cut),
  Product('أزرار مزخرفة', 'مستلزمات خياطة', 4000, 'عبوة 50 زر', kMaroon, Icons.content_cut),
];

class Cart extends ChangeNotifier {
  final Map<Product, int> items = {};
  int get count => items.values.fold(0, (a, b) => a + b);
  int get total => items.entries.fold(0, (s, e) => s + e.key.price * e.value);
  void add(Product p, [int q = 1]) {
    items[p] = (items[p] ?? 0) + q;
    notifyListeners();
  }

  void remove(Product p) {
    final n = (items[p] ?? 0) - 1;
    if (n <= 0) {
      items.remove(p);
    } else {
      items[p] = n;
    }
    notifyListeners();
  }

  void clear() {
    items.clear();
    notifyListeners();
  }
}

final cart = Cart();

class StoreApp extends StatelessWidget {
  const StoreApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'متجري',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: kPurple, primary: kMaroon, secondary: kPink),
          scaffoldBackgroundColor: kBg,
        ),
        builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const HomePage(),
      );
}

class GradientBox extends StatelessWidget {
  const GradientBox({super.key});
  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [kMaroon, kPurple]),
        ),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String cat = 'الكل';

  @override
  Widget build(BuildContext context) {
    final list = cat == 'الكل' ? products : products.where((p) => p.category == cat).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('متجري', style: TextStyle(fontWeight: FontWeight.bold)),
        foregroundColor: Colors.white,
        flexibleSpace: const GradientBox(),
        actions: [
          ListenableBuilder(
            listenable: cart,
            builder: (_, __) => IconButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartPage())),
              icon: Badge(
                isLabelVisible: cart.count > 0,
                label: Text('${cart.count}'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                for (final c in categories)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: cat == c,
                      selectedColor: kPink,
                      labelStyle: TextStyle(color: cat == c ? Colors.white : kMaroon),
                      onSelected: (_) => setState(() => cat = c),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.72,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: list.length,
              itemBuilder: (_, i) => ProductCard(list[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product p;
  const ProductCard(this.p, {super.key});

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsPage(p))),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: kPurple.withOpacity(.12), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: p.color.withOpacity(.2),
                  child: Icon(p.icon, size: 56, color: p.color),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(p.details, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(money(p.price), style: const TextStyle(color: kMaroon, fontWeight: FontWeight.bold, fontSize: 13)),
                        InkWell(
                          onTap: () {
                            cart.add(p);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(SnackBar(
                                content: Text('تمت إضافة ${p.name} للسلة'),
                                duration: const Duration(seconds: 1),
                                backgroundColor: kMaroon,
                              ));
                          },
                          child: const CircleAvatar(radius: 15, backgroundColor: kPink, child: Icon(Icons.add, size: 18, color: Colors.white)),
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
}

class DetailsPage extends StatefulWidget {
  final Product p;
  const DetailsPage(this.p, {super.key});
  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  int qty = 1;

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    return Scaffold(
      appBar: AppBar(title: Text(p.name), foregroundColor: Colors.white, flexibleSpace: const GradientBox()),
      body: Column(
        children: [
          Container(
            height: 240,
            width: double.infinity,
            color: p.color.withOpacity(.2),
            child: Icon(p.icon, size: 110, color: p.color),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kPurple)),
                const SizedBox(height: 6),
                Text(p.category, style: const TextStyle(color: Colors.black54)),
                Text(p.details, style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 10),
                Text(money(p.price), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kMaroon)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    IconButton.filledTonal(onPressed: qty > 1 ? () => setState(() => qty--) : null, icon: const Icon(Icons.remove)),
                    Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text('$qty', style: const TextStyle(fontSize: 18))),
                    IconButton.filledTonal(onPressed: () => setState(() => qty++), icon: const Icon(Icons.add)),
                  ],
                ),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: kPink),
                onPressed: () {
                  cart.add(p, qty);
                  Navigator.pop(context);
                },
                child: Text('أضف للسلة • ${money(p.price * qty)}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  void checkout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('معلومات التوصيل'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(labelText: 'الاسم')),
            TextField(decoration: InputDecoration(labelText: 'رقم الهاتف'), keyboardType: TextInputType.phone),
            TextField(decoration: InputDecoration(labelText: 'العنوان')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kMaroon),
            onPressed: () {
              cart.clear();
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('تأكيد الطلب'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('السلة'), foregroundColor: Colors.white, flexibleSpace: const GradientBox()),
        body: ListenableBuilder(
          listenable: cart,
          builder: (_, __) {
            if (cart.items.isEmpty) {
              return const Center(child: Text('السلة فارغة', style: TextStyle(fontSize: 18, color: kPurple)));
            }
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      for (final e in cart.items.entries)
                        Card(
                          color: Colors.white,
                          child: ListTile(
                            leading: CircleAvatar(backgroundColor: e.key.color.withOpacity(.2), child: Icon(e.key.icon, color: e.key.color)),
                            title: Text(e.key.name),
                            subtitle: Text(money(e.key.price * e.value), style: const TextStyle(color: kMaroon)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(onPressed: () => cart.remove(e.key), icon: const Icon(Icons.remove_circle_outline, color: kPink)),
                                Text('${e.value}'),
                                IconButton(onPressed: () => cart.add(e.key), icon: const Icon(Icons.add_circle_outline, color: kPink)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)]),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('المجموع', style: TextStyle(fontSize: 16)),
                          Text(money(cart.total), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kMaroon)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton(
                          style: FilledButton.styleFrom(backgroundColor: kPurple),
                          onPressed: () => checkout(context),
                          child: const Text('إتمام الطلب'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );
}
