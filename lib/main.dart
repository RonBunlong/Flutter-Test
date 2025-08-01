import 'package:flutter/material.dart';
import 'package:flutter_testing/pages/product_list_page.dart';
import 'package:provider/provider.dart';
import 'providers/product_provider.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => ProductProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Product CRUD',
        theme: ThemeData(
          primarySwatch: Colors.pink,
        ),
        home: ProductListPage(),
      ),
    );
  }
}