import 'package:flutter/material.dart';
import 'package:flutter_testing/helpers/pdf_export_helper.dart';
import 'package:flutter_testing/pages/edit_product_page.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';

class ProductListPage extends StatefulWidget {
  @override
  _ProductListPageState createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).fetchProducts();
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        Provider.of<ProductProvider>(context, listen: false).fetchProducts(isLoadMore: true);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  AppBar _buildAppBar() {
    if (_isSearching) {
      return AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            setState(() {
              _isSearching = false;
              _searchController.clear();
              Provider.of<ProductProvider>(context, listen: false).search('');
            });
          },
        ),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search Products...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.grey),
          ),
          style: const TextStyle(color: Colors.black, fontSize: 18.0),
          onChanged: (value) => Provider.of<ProductProvider>(context, listen: false).search(value),
        ),
      );
    } else {
      return AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = true;
              });
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) => Provider.of<ProductProvider>(context, listen: false).sort(value),
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(value: 'PRODUCTNAME', child: Text('Sort by Name')),
              const PopupMenuItem<String>(value: 'PRICE', child: Text('Sort by Price')),
              const PopupMenuItem<String>(value: 'STOCK', child: Text('Sort by Stock')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () {
              final products = Provider.of<ProductProvider>(context, listen: false).products;
              if (products.isNotEmpty) {
                PdfExportHelper.exportToPdf(products);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Exporting to PDF...'))
                );
              }
            },
          ),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (ctx, productProvider, _) {
                if (productProvider.isLoading &&
                    productProvider.products.isEmpty) {
                  return Center(child: CircularProgressIndicator());
                }

                if (productProvider.error != null) {
                  return Center(
                      child:
                          Text('An error occurred: ${productProvider.error}'));
                }

                if (productProvider.products.isEmpty) {
                  return Center(child: Text('No products found. Add one!'));
                }

                return RefreshIndicator(
                  onRefresh: () => productProvider.fetchProducts(),
                  child: ListView.builder(
                    itemCount: productProvider.products.length,
                    itemBuilder: (ctx, i) {
                      final product = productProvider.products[i];
                      return Card(
                        margin:
                            EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                        elevation: 4,
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          title: Text(product.name,
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                              'Price: \$${product.price.toStringAsFixed(2)} \nStock: ${product.stock}'),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text('Confirm Delete'),
                                  content: Text(
                                      'Are you sure you want to delete ${product.name}?'),
                                  actions: [
                                    TextButton(
                                      child: Text('No'),
                                      onPressed: () =>
                                          Navigator.of(ctx).pop(),
                                    ),
                                    TextButton(
                                      child: Text('Yes'),
                                      onPressed: () {
                                        Provider.of<ProductProvider>(context,
                                                listen: false)
                                            .deleteProduct(product.id!);
                                        Navigator.of(ctx).pop();
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          onTap: () {
                            Navigator.of(context).push(MaterialPageRoute(
                              builder: (ctx) =>
                                  EditProductPage(product: product),
                            ));
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16, left: 16, bottom: 30),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(Icons.add),
                label: Text('Add Product'),
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (ctx) => EditProductPage(),
                  ));
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
