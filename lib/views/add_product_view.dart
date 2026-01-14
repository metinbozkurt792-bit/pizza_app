import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../services/db_service.dart';

class AddProductView extends StatefulWidget {
  final User user;
  final Product? productToEdit; 

  const AddProductView({super.key, required this.user, this.productToEdit});

  @override
  State<AddProductView> createState() => _AddProductViewState();
}

class _AddProductViewState extends State<AddProductView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();
  
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  bool get isEditing => widget.productToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _nameController.text = widget.productToEdit!.name;
      _priceController.text = widget.productToEdit!.price.toString();
      _descController.text = widget.productToEdit!.description;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  void _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (!isEditing && _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen bir ürün resmi seçin!"), backgroundColor: Colors.red),
      );
      return;
    }

    double? price = double.tryParse(_priceController.text.replaceAll(',', '.'));
    if (price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Geçersiz fiyat formatı!"), backgroundColor: Colors.red),
      );
      return;
    }

    String imagePath = _selectedImage?.path ?? (isEditing ? widget.productToEdit!.imagePath : '');

    final product = Product(
      id: isEditing ? widget.productToEdit!.id : null, 
      name: _nameController.text.trim(),
      price: price,
      description: _descController.text.trim(),
      imagePath: imagePath,
      storeId: widget.user.storeId!,
    );

    if (isEditing) {
      await DbService.instance.updateProduct(product);
    } else {
      await DbService.instance.addProduct(product);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isEditing ? "Ürün güncellendi!" : "Ürün eklendi!"), 
        backgroundColor: Colors.green
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider? imageProvider;
    if (_selectedImage != null) {
      imageProvider = FileImage(_selectedImage!);
    } else if (isEditing && widget.productToEdit!.imagePath.isNotEmpty) {
      imageProvider = FileImage(File(widget.productToEdit!.imagePath));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Ürünü Düzenle" : "Yeni Ürün Ekle"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.grey.shade400),
                    image: imageProvider != null
                        ? DecorationImage(
                            image: imageProvider,
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: imageProvider == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
                            SizedBox(height: 10),
                            Text("Fotoğrafı Değiştirmek İçin Dokun", style: TextStyle(color: Colors.grey)),
                          ],
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Ürün Adı", border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? "Boş bırakılamaz" : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: "Fiyat (₺)", border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? "Fiyat giriniz" : null,
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: "Açıklama", border: OutlineInputBorder()),
                validator: (value) => value!.isEmpty ? "Açıklama giriniz" : null,
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveProduct,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                  child: Text(
                    isEditing ? "GÜNCELLE" : "KAYDET", 
                    style: const TextStyle(fontSize: 18, color: Colors.white)
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}