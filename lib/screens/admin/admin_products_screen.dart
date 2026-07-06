import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../constants/app_constants.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_shimmer.dart';
import '../../services/storage_service.dart';
import '../../utils/validators.dart';
class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProductProvider>().fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddProductDialog(context),
          ),
        ],
      ),
      body: productProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: productProvider.products.length,
              itemBuilder: (context, index) {
                final product = productProvider.products[index];
                return _buildProductCard(context, product);
              },
            ),
    );
  }

  Widget _buildProductCard(BuildContext context, ProductModel product) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: product.thumbnail ?? product.images.firstOrNull ?? '',
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(color: Colors.grey[200]),
                errorWidget: (_, __, ___) => const Icon(Icons.image_not_supported),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${product.category} • Stock: ${product.stockQuantity}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Helpers.formatCurrency(product.finalPrice),
                    style: const TextStyle(
                      color: AppConstants.accentColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Switch(
                  value: product.isActive,
                  onChanged: (value) {
                    context.read<ProductProvider>().updateProduct(
                          product.copyWith(isActive: value),
                        );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => _showEditProductDialog(context, product),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddProductDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const ProductFormSheet(),
    );
  }

  void _showEditProductDialog(BuildContext context, ProductModel product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => ProductFormSheet(product: product),
    );
  }
}

class ProductFormSheet extends StatefulWidget {
  final ProductModel? product;

  const ProductFormSheet({super.key, this.product});

  @override
  State<ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _discountPriceController = TextEditingController();
  final _stockController = TextEditingController();
  final _authorController = TextEditingController();
  final _categoryController = TextEditingController();
  final _brandController = TextEditingController();

  final StorageService _storageService = StorageService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _descriptionController.text = widget.product!.description;
      _priceController.text = widget.product!.price.toString();
      _discountPriceController.text = widget.product!.discountPrice?.toString() ?? '';
      _stockController.text = widget.product!.stockQuantity.toString();
      _authorController.text = widget.product!.author ?? '';
      _categoryController.text = widget.product!.category;
      _brandController.text = widget.product!.brand;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.product == null ? 'Add Product' : 'Edit Product',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Product Name',
                controller: _nameController,
                validator: (v) => Validators.validateRequired(v, 'Name'),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Description',
                controller: _descriptionController,
                maxLines: 3,
                validator: (v) => Validators.validateRequired(v, 'Description'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Price',
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      validator: Validators.validatePrice,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'Discount Price',
                      controller: _discountPriceController,
                      keyboardType: TextInputType.number,
                      hint: 'Optional',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Stock Quantity',
                      controller: _stockController,
                      keyboardType: TextInputType.number,
                      validator: Validators.validateStock,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'Category',
                      controller: _categoryController,
                      validator: (v) => Validators.validateRequired(v, 'Category'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Brand',
                controller: _brandController,
                validator: (v) => Validators.validateRequired(v, 'Brand'),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Author (Optional)',
                controller: _authorController,
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: widget.product == null ? 'Add Product' : 'Update Product',
                isLoading: _isLoading,
                onPressed: _saveProduct,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final now = DateTime.now();
    final product = ProductModel(
      id: widget.product?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      description: _descriptionController.text,
      price: double.parse(_priceController.text),
      discountPrice: _discountPriceController.text.isNotEmpty
          ? double.parse(_discountPriceController.text)
          : null,
      category: _categoryController.text,
      brand: _brandController.text,
      author: _authorController.text.isNotEmpty ? _authorController.text : null,
      stockQuantity: int.parse(_stockController.text),
      images: widget.product?.images ?? [],
      isFeatured: widget.product?.isFeatured ?? false,
      isActive: widget.product?.isActive ?? true,
      createdAt: widget.product?.createdAt ?? now,
      updatedAt: now,
    );

    final success = widget.product == null
        ? await context.read<ProductProvider>().addProduct(product)
        : await context.read<ProductProvider>().updateProduct(product);

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        Navigator.pop(context);
        Helpers.showSnackBar(
          context,
          widget.product == null ? 'Product added!' : 'Product updated!',
        );
      } else {
        Helpers.showSnackBar(context, 'Operation failed', isError: true);
      }
    }
  }
}