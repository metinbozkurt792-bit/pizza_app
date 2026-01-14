import 'dart:io';
import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import 'add_product_view.dart';

class MenuView extends StatefulWidget {
  final User user;
  const MenuView({super.key, required this.user});

  @override
  State<MenuView> createState() => _MenuViewState();
}

class _MenuViewState extends State<MenuView> {
  List<Product> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  void _loadProducts() async {
    if (widget.user.storeId == null) return;

    final products = await DbService.instance.getProductsByStore(widget.user.storeId!);
    
    if (mounted) {
      setState(() {
        _products = products;
        _isLoading = false;
      });
    }
  }

  void _deleteProduct(int id) async {
    await DbService.instance.deleteProduct(id);
    _loadProducts(); 
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ürün menüden kaldırıldı"), backgroundColor: Colors.red),
      );
    }
  }

  void _navigateToAddProduct() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddProductView(user: widget.user)),
    );

    if (result == true) {
      _loadProducts();
    }
  }

  void _showDeleteDialog(Product product) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Silinsin mi?"),
        content: Text("${product.name} menüden kaldırılacak."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("İptal", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); 
              _deleteProduct(product.id!); 
            },
            child: const Text("SİL", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Menülerim"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      
      // ÜRÜN EKLEME BUTONU
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddProduct,
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: _products.length,
                  itemBuilder: (context, index) {
                    final product = _products[index];
                    return _buildProductCard(product);
                  },
                ),
    );
  }

  // Boş durum tasarımı
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant_menu, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 10),
          const Text("Henüz menüye ürün eklenmemiş.", style: TextStyle(color: Colors.grey)),
          const Text("Artı butonuna basarak başlayın.", style: TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        
        // --- RESİM ---
        leading: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.orange.shade100,
            borderRadius: BorderRadius.circular(10),
            image: product.imagePath.isNotEmpty
                ? DecorationImage(
                    image: FileImage(File(product.imagePath)),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: product.imagePath.isEmpty
              ? const Icon(Icons.local_pizza, color: Colors.orange)
              : null,
        ),

        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product.description, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 5),
            Text(
              "${product.price.toStringAsFixed(2)} ₺",
              style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),

        trailing: Row(
          mainAxisSize: MainAxisSize.min, 
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddProductView(
                      user: widget.user, 
                      productToEdit: product 
                    )
                  ),
                );
                if (result == true) {
                  _loadProducts();
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: () => _showDeleteDialog(product),
            ),
          ],
        ),
      ),
    );
  }
}