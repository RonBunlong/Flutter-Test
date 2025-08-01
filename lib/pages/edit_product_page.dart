import 'package:flutter/material.dart';
import 'package:flutter_testing/models/product_model.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';

class EditProductPage extends StatefulWidget {
  final Product? product;

  const EditProductPage({Key? key, this.product}) : super(key: key);

  @override
  _EditProductPageState createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late double _price;
  late int _stock;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _name = widget.product!.name;
      _price = widget.product!.price;
      _stock = widget.product!.stock;
    } else {
      _name = '';
      _price = 0.0;
      _stock = 0;
    }
  }

  Future<void> _submitForm() async {
    final isValid = _formKey.currentState!.validate();
    if (!isValid) {
      return;
    }
    _formKey.currentState!.save();

    setState(() {
      _isLoading = true;
    });

    final productProvider = Provider.of<ProductProvider>(context, listen: false);

    try {
      if (widget.product == null) {
        await productProvider.addProduct(Product(name: _name, price: _price, stock: _stock));
      } else {
        await productProvider.updateProduct(Product(id: widget.product!.id, name: _name, price: _price, stock: _stock));
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('An Error Occurred!'),
            content: const Text('Something went wrong. Please try again.'),
            actions: <Widget>[
              TextButton(
                child: const Text('Okay'),
                onPressed: () {
                  Navigator.of(ctx).pop();
                },
              )
            ],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Add Product' : 'Edit Product'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Card(
                  elevation: 5,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextFormField(
                            initialValue: _name,
                            decoration: InputDecoration(
                              labelText: 'Product Name',
                              icon: Icon(Icons.shopping_bag_outlined),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a name.';
                              }
                              return null;
                            },
                            onSaved: (value) => _name = value!,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            initialValue: _price == 0.0 ? '' : _price.toString(),
                            decoration: InputDecoration(
                              labelText: 'Price',
                              icon: Icon(Icons.attach_money),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textInputAction: TextInputAction.next,
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Please enter a price.';
                              if (double.tryParse(value) == null) return 'Please enter a valid number.';
                              if (double.parse(value) <= 0) return 'Price must be greater than zero.';
                              return null;
                            },
                            onSaved: (value) => _price = double.parse(value!),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            initialValue: _stock == 0 ? '' : _stock.toString(),
                            decoration: InputDecoration(
                              labelText: 'Stock Quantity',
                              icon: Icon(Icons.inventory_2_outlined),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Please enter a stock quantity.';
                              if (int.tryParse(value) == null) return 'Please enter a whole number.';
                              if (int.parse(value) < 0) return 'Stock cannot be negative.';
                              return null;
                            },
                            onSaved: (value) => _stock = int.parse(value!),
                            onFieldSubmitted: (_) => _submitForm(),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _submitForm,
                              icon: Icon(widget.product == null ? Icons.add_circle_outline : Icons.save_outlined),
                              label: Text(widget.product == null ? 'Create Product' : 'Save Changes'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: const TextStyle(fontSize: 16),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}