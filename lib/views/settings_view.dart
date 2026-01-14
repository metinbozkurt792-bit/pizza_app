import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_model.dart';
import '../services/db_service.dart';

class SettingsView extends StatefulWidget {
  final User user;
  const SettingsView({super.key, required this.user});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  String? _currentImagePath;
  final ImagePicker _picker = ImagePicker();

  final _formKey = GlobalKey<FormState>();
  final _oldPassController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _currentImagePath = widget.user.profileImagePath;
  }
  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _currentImagePath = image.path;
        });
        if (widget.user.id != null) {
          await DbService.instance.updateProfileImage(widget.user.id!, image.path);
          
          if(mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Profil resmi güncellendi!"), backgroundColor: Colors.green),
            );
          }
        }
      }
    } catch (e) {
      debugPrint("Resim seçme hatası: $e");
    }
  }
  Future<void> _changePassword() async {
    if (_formKey.currentState!.validate()) {
      if (_oldPassController.text != widget.user.password) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Mevcut şifreniz hatalı!"), backgroundColor: Colors.red),
        );
        return;
      }
      if (_newPassController.text != _confirmPassController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Yeni şifreler uyuşmuyor!"), backgroundColor: Colors.red),
        );
        return;
      }

      setState(() => _isLoading = true);
      await DbService.instance.changePassword(widget.user.id!, _newPassController.text);

      setState(() => _isLoading = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Şifreniz başarıyla değiştirildi."), backgroundColor: Colors.green),
        );
        _oldPassController.clear();
        _newPassController.clear();
        _confirmPassController.clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ayarlar"),
        backgroundColor: Colors.grey,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey.shade300,
                    backgroundImage: _currentImagePath != null 
                        ? FileImage(File(_currentImagePath!)) 
                        : null,
                    child: _currentImagePath == null 
                        ? const Icon(Icons.person, size: 60, color: Colors.white) 
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: InkWell(
                      onTap: _pickImage,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(widget.user.fullName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(widget.user.email, style: const TextStyle(color: Colors.grey)),

            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text("Şifre Değiştir", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 15),
            
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _oldPassController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "Mevcut Şifre",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (value) => value!.isEmpty ? "Lütfen mevcut şifrenizi girin" : null,
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: _newPassController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "Yeni Şifre",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock),
                    ),
                    validator: (value) => value!.length < 3 ? "Şifre en az 3 karakter olmalı" : null,
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: _confirmPassController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "Yeni Şifre (Tekrar)",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock),
                    ),
                    validator: (value) => value!.isEmpty ? "Lütfen şifreyi onaylayın" : null,
                  ),
                  const SizedBox(height: 25),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _changePassword,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: _isLoading 
                          ? const CircularProgressIndicator(color: Colors.white) 
                          : const Text("ŞİFREYİ GÜNCELLE"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}