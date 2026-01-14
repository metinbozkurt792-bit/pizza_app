import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';
import '../services/db_service.dart';
import '../models/store_model.dart';
import '../models/user_model.dart';

class WorkplaceView extends StatefulWidget {
  final User user;
  const WorkplaceView({super.key, required this.user});

  @override
  State<WorkplaceView> createState() => _WorkplaceViewState();
}

class _WorkplaceViewState extends State<WorkplaceView> {
  Store? _store;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isAddressLoading = false;

  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _descController = TextEditingController();

  final MapController _mapController = MapController();
  LatLng _currentLocation = const LatLng(41.0082, 28.9784);

  @override
  void initState() {
    super.initState();
    _loadStoreInfo();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _descController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _loadStoreInfo() async {
    if (widget.user.storeId == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    final store = await DbService.instance.getStore(widget.user.storeId!);
    
    if (!mounted) return;

    if (store != null) {
      setState(() {
        _store = store;
        _nameController.text = store.name;
        _addressController.text = store.address;
        _phoneController.text = store.phone;
        _descController.text = store.description;
        if (store.latitude != 0 && store.longitude != 0) {
          _currentLocation = LatLng(store.latitude, store.longitude);
        } else {
          _findLocationFromAddress("${store.address}, ${store.city}");
        }
        
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _findLocationFromAddress(String fullAddress) async {
    try {
      List<Location> locations = await locationFromAddress(fullAddress);
      if (locations.isNotEmpty && mounted) {
        setState(() {
          _currentLocation = LatLng(locations.first.latitude, locations.first.longitude);
        });
        Future.delayed(const Duration(milliseconds: 500), () {
           _mapController.move(_currentLocation, 15.0);
        });
      }
    } catch (_) {
    }
  }

  Future<void> _getAddressFromLatLng(LatLng point) async {
    setState(() => _isAddressLoading = true);
    
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        point.latitude, 
        point.longitude
      );

      if (!mounted) return;

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        
        String fullAddress = "${place.street ?? ''} ${place.thoroughfare ?? ''}, "
            "${place.subLocality ?? ''}, ${place.locality ?? ''}, "
            "${place.postalCode ?? ''} ${place.administrativeArea ?? ''}";

        fullAddress = fullAddress.replaceAll(RegExp(r',\s*,'), ','); 

        setState(() {
          _addressController.text = fullAddress.trim();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Adres bulunamadı: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAddressLoading = false);
      }
    }
  }

  Future<void> _saveChanges() async {
    if (_store == null) return;

    if (_nameController.text.isEmpty || _addressController.text.isEmpty) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("İsim ve Adres boş bırakılamaz!"), backgroundColor: Colors.red),
      );
      return;
    }

    final updatedStore = Store(
      id: _store!.id,
      name: _nameController.text.trim(),
      city: _store!.city, 
      address: _addressController.text.trim(),
      phone: _phoneController.text.trim(),
      description: _descController.text.trim(),
      latitude: _currentLocation.latitude,
      longitude: _currentLocation.longitude,
    );

    await DbService.instance.updateStore(updatedStore);

    if (!mounted) return;

    setState(() {
      _store = updatedStore;
      _isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Bilgiler Güncellendi!"), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("İşyerim"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            tooltip: _isEditing ? "Kaydet" : "Düzenle",
            onPressed: () {
              if (_isEditing) {
                _saveChanges();
              } else {
                setState(() => _isEditing = true);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Düzenleme modu aktif. Haritadan konum seçebilirsiniz."), duration: Duration(seconds: 2)),
                );
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SizedBox(
                  height: 300,
                  child: Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _currentLocation,
                          initialZoom: 15.0,
                          onTap: (tapPosition, point) async {
                            if (_isEditing) {
                              setState(() {
                                _currentLocation = point; 
                              });
                              await _getAddressFromLatLng(point);
                            }
                          },
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.pizza_app',
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: _currentLocation,
                                width: 80,
                                height: 80,
                                child: const Icon(Icons.location_on, color: Colors.red, size: 50),
                              ),
                            ],
                          ),
                        ],
                      ),
                      
                      if (_isAddressLoading)
                        const Center(
                          child: Card(
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(),
                            ),
                          ),
                        ),
                      if (_isEditing && !_isAddressLoading)
                        Positioned(
                          top: 10,
                          left: 10,
                          right: 10,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(8)
                            ),
                            child: const Text(
                              "Haritada bir yere tıklayarak konumu güncelleyebilirsiniz.",
                              style: TextStyle(color: Colors.white, fontSize: 12),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildEditableTile(Icons.store, "Şube Adı", _nameController),
                        const SizedBox(height: 10),
                        _buildEditableTile(Icons.location_on, "Adres", _addressController, maxLines: 3),
                        const SizedBox(height: 10),
                        _buildEditableTile(Icons.phone, "Telefon", _phoneController, isPhone: true),
                        const SizedBox(height: 10),
                        _buildEditableTile(Icons.info, "Açıklama", _descController, maxLines: 3),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildEditableTile(IconData icon, String label, TextEditingController controller, {int maxLines = 1, bool isPhone = false}) {
    return TextField(
      controller: controller,
      enabled: _isEditing,
      maxLines: maxLines,
      keyboardType: isPhone ? TextInputType.phone : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.orange),
        border: _isEditing ? const OutlineInputBorder() : InputBorder.none,
        filled: _isEditing,
        fillColor: Colors.orange.shade50,
      ),
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: _isEditing ? Colors.black : Colors.black87,
      ),
    );
  }
}