import "package:flutter/material.dart";
void main() => runApp(const MyApp());
final cart = <String, int>{};
final prices = <String, int>{};
final favs = <String>{};
const data = {
"المطاعم": [
("برجر لحم", "مطعم الشام", 5000, "🍔"),
("شاورما دجاج", "مطعم الشام", 3000, "🌯"),
("بيتزا خضار", "بيتزا هاوس", 8000, "🍕"),
("كباب مشوي", "مشويات بغداد", 10000, "🍢"),
],
"السناتر": [
("قميص رجالي", "سنتر الأناقة", 15000, "👕"),
("حذاء رياضي", "سنتر الأناقة", 25000, "👟"),
("عطر", "سنتر الجمال", 20000, "🧴"),
],
"الماركتات": [
("حليب", "ماركت النور", 2000, "🥛"),
("خبز", "ماركت النور", 1000, "🍞"),
("بيض 30", "ماركت النور", 6000, "🥚"),
("رز 5 كيلو", "ماركت النور", 9000, "🍚"),
],
"الصيدليات": [
("فيتامين سي", "صيدلية الشفاء", 8000, "💊"),
("معقم يدين", "صيدلية الشفاء", 3000, "🧴"),
("كمامات", "صيدلية الشفاء", 2500, "😷"),
],
"الكافيهات": [
("قهوة عربية", "كافيه الدلة", 3000, "☕"),
("كابتشينو", "كافيه الدلة", 4000, "☕"),
("كيك شوكولاتة", "كافيه الدلة", 5000, "🍰"),
],
};
const icons = {
"المطاعم": Icons.restaurant,
"السناتر": Icons.storefront,
"الماركتات": Icons.shopping_basket,
"الصيدليات": Icons.local_pharmacy,
"الكافيهات": Icons.local_cafe,
};
class MyApp extends StatelessWidget {
const MyApp({super.key});
@override
Widget build(BuildContext c) {
return MaterialApp(
debugShowCheckedModeBanner: false,
theme: ThemeData(
colorSchemeSeed: Colors.orange,
scaffoldBackgroundColor: Color(0xFFFFF8F0),
useMaterial3: true),
builder: (c, child) => Directionality(
textDirection: TextDirection.rtl, child: child!),
home: const Home());
}
}

Widget cartBtn(BuildContext c, VoidCallback back) {
return Stack(children: [
IconButton(
icon: const Icon(Icons.shopping_cart),
onPressed: () async {
await Navigator.push(c,
MaterialPageRoute(builder: (_) => const Cart()));
back();
}),
if (cart.isNotEmpty)
Positioned(right: 4, top: 4,
child: CircleAvatar(radius: 9,
backgroundColor: Colors.red,
child: Text("${cart.values.fold(0, (a, b) => a + b)}",
style: TextStyle(fontSize: 11, color: Colors.white)))),
]);
}

class Home extends StatefulWidget {
const Home({super.key});
@override State<Home> createState() => _Home();
}
class _Home extends State<Home> {
String q = "";
@override
Widget build(BuildContext c) {
final cats = data.keys.where((k) =>
k.contains(q) ||
data[k]!.any((i) => i.$1.contains(q) || i.$2.contains(q))).toList();
return Scaffold(
appBar: AppBar(
backgroundColor: Color(0xFFF3E2C7),
title: Row(children: [
Icon(Icons.delivery_dining, size: 30),
SizedBox(width: 8), Text("توصيلي")]),
actions: [cartBtn(c, () => setState(() {}))]),
body: ListView(padding: EdgeInsets.all(16), children: [
Text("اختر القسم",
style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
SizedBox(height: 14),
TextField(
decoration: InputDecoration(
hintText: "ابحث عن قسم أو منتج 🔍",
prefixIcon: Icon(Icons.search),
border: OutlineInputBorder()),
onChanged: (v) => setState(() => q = v)),
SizedBox(height: 16),
if (cats.isEmpty) Center(child: Text("ما لكينا شي بهذا الاسم")),
for (final k in cats)
Card(color: Color(0xFFFFF1DE),
child: ListTile(
leading: CircleAvatar(
backgroundColor: Color(0xFFF6D7AE),
child: Icon(icons[k], color: Colors.brown)),
title: Text(k, style: TextStyle(fontSize: 20)),
subtitle: Text("${data[k]!.length} منتج"),
trailing: Icon(Icons.arrow_forward_ios),
onTap: () async {
await Navigator.push(c, MaterialPageRoute(
builder: (_) => Section(name: k)));
setState(() {});
})),
]));
}
}
class Section extends StatefulWidget {
final String name;
const Section({super.key, required this.name});
@override State<Section> createState() => _Section();
}
class _Section extends State<Section> {
String q = "";
@override
Widget build(BuildContext c) {
final items = data[widget.name]!.where((i) =>
i.$1.contains(q) || i.$2.contains(q)).toList();
return Scaffold(
appBar: AppBar(title: Text(widget.name),
backgroundColor: Color(0xFFF3E2C7),
actions: [cartBtn(c, () => setState(() {}))]),
body: ListView(padding: EdgeInsets.all(16), children: [
TextField(
decoration: InputDecoration(
hintText: "ابحث عن منتج 🔍",
prefixIcon: Icon(Icons.search),
border: OutlineInputBorder()),
onChanged: (v) => setState(() => q = v)),
SizedBox(height: 12),
if (items.isEmpty) Center(child: Text("ما لكينا منتج بهذا الاسم")),
for (final i in items)
Card(color: Color(0xFFFFF1DE),
child: ListTile(
leading: Text(i.$4, style: TextStyle(fontSize: 30)),
title: Text(i.$1, style: TextStyle(fontSize: 18)),
subtitle: Text("${i.$2}\n${i.$3} دينار"),
isThreeLine: true,
trailing: Row(mainAxisSize: MainAxisSize.min, children: [
IconButton(
icon: Icon(
favs.contains(i.$1) ? Icons.favorite : Icons.favorite_border,
color: Colors.red),
onPressed: () => setState(() =>
favs.contains(i.$1) ? favs.remove(i.$1) : favs.add(i.$1))),
FilledButton(
onPressed: () {
setState(() {
cart[i.$1] = (cart[i.$1] ?? 0) + 1;
prices[i.$1] = i.$3;
});
ScaffoldMessenger.of(c).showSnackBar(
SnackBar(content: Text("انضاف ${i.$1} للسلة ✅")));
},
child: Text("أضف")),
]))),
]));
}
}
class Cart extends StatefulWidget {
const Cart({super.key});
@override State<Cart> createState() => _Cart();
}
class _Cart extends State<Cart> {
final name = TextEditingController();
final phone = TextEditingController();
final addr = TextEditingController();
int get total =>
cart.entries.fold(0, (s, e) => s + prices[e.key]! * e.value);
@override
Widget build(BuildContext c) {
return Scaffold(
appBar: AppBar(title: Text("سلة التسوق 🛒"),
backgroundColor: Color(0xFFF3E2C7)),
body: cart.isEmpty
? Center(child: Text("السلة فارغة", style: TextStyle(fontSize: 20)))
: ListView(padding: EdgeInsets.all(16), children: [
for (final e in cart.entries.toList())
Card(color: Color(0xFFFFF1DE),
child: ListTile(
title: Text(e.key),
subtitle: Text("${prices[e.key]} × ${e.value} = ${prices[e.key]! * e.value} دينار"),
trailing: Row(mainAxisSize: MainAxisSize.min, children: [
IconButton(icon: Icon(Icons.remove),
onPressed: () => setState(() {
if (e.value > 1) cart[e.key] = e.value - 1;
else cart.remove(e.key);
})),
Text("${e.value}"),
IconButton(icon: Icon(Icons.add),
onPressed: () => setState(() => cart[e.key] = e.value + 1)),
]))),
SizedBox(height: 10),
Text("المجموع: $total دينار",
style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
SizedBox(height: 16),
TextField(controller: name,
decoration: InputDecoration(labelText: "الاسم",
border: OutlineInputBorder())),
SizedBox(height: 10),
TextField(controller: phone, keyboardType: TextInputType.phone,
decoration: InputDecoration(labelText: "رقم الهاتف",
border: OutlineInputBorder())),
SizedBox(height: 10),
TextField(controller: addr,
decoration: InputDecoration(labelText: "العنوان",
border: OutlineInputBorder())),
SizedBox(height: 16),
FilledButton(
onPressed: () {
if (name.text.isEmpty || phone.text.isEmpty || addr.text.isEmpty) {
ScaffoldMessenger.of(c).showSnackBar(
SnackBar(content: Text("عبّي الاسم والهاتف والعنوان")));
return;
}
showDialog(context: c, builder: (_) => AlertDialog(
title: Text("تم استلام طلبك ✅"),
content: Text("شكراً ${name.text}\nالمجموع: $total دينار\nراح نتصل بيك على ${phone.text}"),
actions: [TextButton(
onPressed: () {
setState(() => cart.clear());
Navigator.pop(c);
},
child: Text("تمام"))]));
},
child: Padding(padding: EdgeInsets.all(12),
child: Text("تأكيد الطلب", style: TextStyle(fontSize: 18)))),
]));
}
}
