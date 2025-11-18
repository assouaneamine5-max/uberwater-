import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Uber Water',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

class WaterType {
  final int id;
  final String name;
  WaterType({required this.id, required this.name});
  factory WaterType.fromJson(Map<String, dynamic> json) {
    return WaterType(id: json['id'], name: json['name']);
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<WaterType> waterTypes = [];
  WaterType? selectedWater;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();

  String orderStatus = '';
  bool loading = false;

  @override
  void initState() {
    super.initState();
    fetchWaterTypes();
  }

  Future<void> fetchWaterTypes() async {
    try {
      final response = await http.get(Uri.parse('http://10.0.2.2:5000/water_types'));
      if (response.statusCode == 200) {
        List<dynamic> list = json.decode(response.body);
        setState(() {
          waterTypes = list.map((e) => WaterType.fromJson(e)).toList();
          if (waterTypes.isNotEmpty) selectedWater = waterTypes.first;
        });
      } else {
        setState(() {
          orderStatus = 'فشل في جلب أنواع المياه';
        });
      }
    } catch (e) {
      setState(() {
        orderStatus = 'خطأ في الاتصال بالـ API';
      });
    }
  }

  Future<void> placeOrder() async {
    if (selectedWater == null ||
        nameController.text.isEmpty ||
        phoneController.text.isEmpty ||
        addressController.text.isEmpty ||
        quantityController.text.isEmpty) {
      setState(() {
        orderStatus = 'المرجو ملء كل الحقول';
      });
      return;
    }
    setState(() {
      loading = true;
      orderStatus = '';
    });

    final body = json.encode({
      "name": nameController.text,
      "phone": phoneController.text,
      "address": addressController.text,
      "water_id": selectedWater!.id,
      "quantity": int.tryParse(quantityController.text) ?? 1,
    });

    try {
      final response = await http.post(
        Uri.parse('http://10.0.2.2:5000/order'),
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 201) {
        final order = json.decode(response.body);
        setState(() {
          orderStatus = 'تم تقديم الطلب بنجاح، رقم الطلب: \${order["id"]}';
        });
      } else {
        setState(() {
          orderStatus = 'فشل في تقديم الطلب';
        });
      }
    } catch (e) {
      setState(() {
        orderStatus = 'خطأ في الاتصال بالـ API';
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Uber Water')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'الاسم')),
            TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'الهاتف')),
            TextField(controller: addressController, decoration: const InputDecoration(labelText: 'العنوان')),
            DropdownButton<WaterType>(
              isExpanded: true,
              value: selectedWater,
              items: waterTypes.map((wt) => DropdownMenuItem(value: wt, child: Text(wt.name))).toList(),
              onChanged: (wt) {
                setState(() {
                  selectedWater = wt;
                });
              },
              hint: const Text('اختار نوع المياه'),
            ),
            TextField(
              controller: quantityController,
              decoration: const InputDecoration(labelText: 'الكمية'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : placeOrder,
              child: loading ? const CircularProgressIndicator(color: Colors.white) : const Text('اطلب الآن'),
            ),
            const SizedBox(height: 20),
            Text(orderStatus, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}