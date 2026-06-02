import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../models/providers.dart';
import '../../utils/app_theme.dart';

class EditProductScreen extends StatefulWidget {
  final ProductModel? product;

  const EditProductScreen({super.key, this.product});

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _priceController;
  late TextEditingController _imageUrlController;
  late TextEditingController _categoryController;
  late TextEditingController _stockController;
  late bool _isFeatured;
  
  List<String> _selectedSizes = [];
  List<String> _selectedColors = [];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _descController = TextEditingController(text: widget.product?.description ?? '');
    _priceController = TextEditingController(text: widget.product?.price.toString() ?? '');
    _imageUrlController = TextEditingController(text: widget.product?.imageUrl ?? '');
    _categoryController = TextEditingController(text: widget.product?.category ?? '');
    _stockController = TextEditingController(text: widget.product?.stock.toString() ?? '10');
    _isFeatured = widget.product?.isFeatured ?? false;
    _selectedSizes = List.from(widget.product?.sizes ?? ['S', 'M', 'L']);
    _selectedColors = List.from(widget.product?.colors ?? ['Teal', 'Ivory']);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    _categoryController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final p = ProductModel(
      id: widget.product?.id ?? '', 
      name: _nameController.text,
      description: _descController.text,
      price: double.tryParse(_priceController.text) ?? 0.0,
      imageUrl: _imageUrlController.text,
      category: _categoryController.text,
      sizes: _selectedSizes,
      colors: _selectedColors,
      isFeatured: _isFeatured,
      stock: int.tryParse(_stockController.text) ?? 10,
    );

    final provider = Provider.of<ProductProvider>(context, listen: false);
    if (widget.product == null) {
      await provider.addProduct(p);
    } else {
      await provider.updateProduct(p);
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.product == null ? 'Product Added' : 'Product Updated')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'ADD PRODUCT' : 'EDIT PRODUCT'),
        actions: [
          IconButton(onPressed: _save, icon: const Icon(Icons.check)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Product Name'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(labelText: 'Price'),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: TextFormField(
                      controller: _stockController,
                      decoration: const InputDecoration(labelText: 'Stock'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Category'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(labelText: 'Image URL'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 15),
              SwitchListTile(
                title: const Text('Featured Product', style: TextStyle(fontWeight: FontWeight.w600)),
                value: _isFeatured,
                onChanged: (v) => setState(() => _isFeatured = v),
                activeThumbColor: AppColors.tealMid,
              ),
              const SizedBox(height: 20),
              const Text('Sizes (Comma separated)', style: TextStyle(fontWeight: FontWeight.bold)),
              TextFormField(
                initialValue: _selectedSizes.join(', '),
                onChanged: (v) => _selectedSizes = v.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
                decoration: const InputDecoration(hintText: 'S, M, L, XL'),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(widget.product == null ? 'ADD PRODUCT' : 'SAVE CHANGES'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
