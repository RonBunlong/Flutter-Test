import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_testing/models/product_model.dart';
import 'package:http/http.dart' as http;

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  int _page = 1;
  bool _isLoading = false;
  // ignore: unused_field
  bool _hasMore = true;
  String? _error;

  String _searchTerm = '';
  String _sortBy = 'PRODUCTNAME';
  String _sortOrder = 'ASC';
  Timer? _debounce;

  final String _baseUrl = 'http://192.168.18.9:3000'; 

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchProducts({bool isLoadMore = false}) async {
    if (_isLoading && isLoadMore) return;

    _isLoading = true;
    if (!isLoadMore) {
      _page = 1;
      _hasMore = true;
      _products.clear();
      _error = null;
    }
    notifyListeners();

    try {
      final uri = Uri.parse('$_baseUrl/products').replace(queryParameters: {
        'search': _searchTerm,
        'sortBy': _sortBy,
        'sortOrder': _sortOrder,
        'page': _page.toString(),
        'limit': '15',
      });

      final response = await http.get(uri);
      
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final List<dynamic> productData = responseData['data'];
        final newProducts = productData.map((data) => Product.fromJson(data)).toList();

        if (newProducts.isEmpty) {
          _hasMore = false;
        } else {
          _products.addAll(newProducts);
          _page++;
        }
      } else {
        _error = 'Failed to load products. Status code: ${response.statusCode}';
      }
    } catch (e) {
      _error = 'An error occurred: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- CRUD Methods (Correctly added back) ---

  Future<void> addProduct(Product product) async {
    try {
      await http.post(
        Uri.parse('$_baseUrl/products'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(product.toJson()),
      );
      await refresh(); // Refresh list after adding
    } catch (e) {
      _error = 'Failed to add product: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      await http.put(
        Uri.parse('$_baseUrl/products?id=${product.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(product.toJson()),
      );
      await refresh(); // Refresh list after updating
    } catch (e) {
      _error = 'Failed to update product: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      await http.delete(Uri.parse('$_baseUrl/products?id=$id'));
      _products.removeWhere((product) => product.id == id);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete product: ${e.toString()}';
      notifyListeners();
    }
  }

  // --- Bonus Feature Methods ---

  void search(String term) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchTerm = term;
      fetchProducts();
    });
  }

  void sort(String by) {
    if (_sortBy == by) {
      _sortOrder = _sortOrder == 'ASC' ? 'DESC' : 'ASC';
    } else {
      _sortBy = by;
      _sortOrder = 'ASC';
    }
    fetchProducts();
  }
  
  Future<void> refresh() async {
    _searchTerm = ''; 
    await fetchProducts();
  }
}