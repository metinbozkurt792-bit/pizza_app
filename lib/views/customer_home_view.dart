import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart'; 
import 'package:geolocator/geolocator.dart'; 
import 'package:url_launcher/url_launcher.dart'; 

import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/review_model.dart';
import '../models/store_model.dart'; 
import '../services/db_service.dart';
import 'login_view.dart';

class CustomerHomeView extends StatefulWidget {
  const CustomerHomeView({super.key});

  @override
  State<CustomerHomeView> createState() => _CustomerHomeViewState();
}

class _CustomerHomeViewState extends State<CustomerHomeView> {
  List<Product> _displayedProducts = []; 
  final List<Product> _cart = [];
  bool _isLoading = true;

  String? _lastUsedPhone;
  String? _lastUsedName; 
  int? _customerId;

  final List<String> _cities = ["Tümü", "İstanbul", "Ankara", "İzmir", "Antalya"];
  String _selectedCity = "Tümü";

  double get _totalPrice => _cart.fold(0, (sum, item) => sum + item.price);

  @override
  void initState() {
    super.initState();
    _loadSession();
    _loadMenu();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _lastUsedPhone = prefs.getString('customer_phone');
        _lastUsedName = prefs.getString('customer_name') ?? "Değerli Müşterimiz";
        _customerId = prefs.getInt('customer_id');
      });
    }
  }

  Future<void> _saveSession(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('customer_phone', phone);
    setState(() => _lastUsedPhone = phone);
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('customer_phone');
    await prefs.remove('customer_id');
    await prefs.remove('customer_name');
    await prefs.remove('customer_email');
    
    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginView()));
    }
  }

  Future<void> _loadMenu() async {
    setState(() => _isLoading = true);
    final products = await DbService.instance.getProductsByCity(_selectedCity);
    if (mounted) {
      setState(() {
        _displayedProducts = products; 
        _isLoading = false;
      });
    }
  }

  void _onCityChanged(String newCity) {
    setState(() {
      _selectedCity = newCity;
    });
    _loadMenu();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
       content: Text("$newCity bölgesindeki ürünler yükleniyor..."),
       duration: const Duration(milliseconds: 800),
    ));
  }

  void _addToCart(Product product) {
    setState(() => _cart.add(product));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${product.name} sepete eklendi!"), duration: const Duration(milliseconds: 600), backgroundColor: Colors.orange),
    );
  }

  void _navigateToMap() {
    String cityToShow = _selectedCity == "Tümü" ? "İstanbul" : _selectedCity;
    
    Navigator.push(
      context, 
      MaterialPageRoute(builder: (context) => StoreMapPage(city: cityToShow))
    );
  }

  void _showPolls() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 500,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Aktif Anketler", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.orange)),
              const Divider(),
              Expanded(
                child: FutureBuilder<List<PollModel>>(
                  future: DbService.instance.getPollsByCity(_selectedCity),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                    if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("Bu bölgede aktif anket yok.", style: TextStyle(color: Colors.grey)));

                    final polls = snapshot.data!;
                    return ListView.builder(
                      itemCount: polls.length,
                      itemBuilder: (context, index) {
                        final poll = polls[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 20),
                          child: Padding(
                            padding: const EdgeInsets.all(15.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(poll.question, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 15),
                                
                                Wrap(
                                  spacing: 10, runSpacing: 10,
                                  children: List.generate(poll.options.length, (optIndex) {
                                    final option = poll.options[optIndex];
                                    
                                    return ActionChip(
                                      label: Text(option.text),
                                      backgroundColor: option.color.withValues(alpha: 0.1),
                                      labelStyle: TextStyle(
                                        color: option.color.withValues(alpha: 1.0),
                                        fontWeight: FontWeight.bold
                                      ),
                                      avatar: Icon(Icons.check_circle_outline, size: 18, color: option.color),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20), 
                                        side: BorderSide(color: option.color.withValues(alpha: 0.3))
                                      ),
                                      onPressed: () async {
                                        if (_customerId == null) {
                                          if (!context.mounted) return;
                                          Navigator.pop(context);
                                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Oy kullanmak için giriş yapmalısınız.")));
                                          return;
                                        }

                                        bool success = await DbService.instance.votePoll(poll.id!, optIndex, _customerId!);
                                        
                                        if (!context.mounted) return;
                                        Navigator.pop(context);

                                        if (success) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text("Oyunuz kaydedildi, teşekkürler!"), backgroundColor: Colors.green)
                                          );
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text("Bu ankette zaten oy kullandınız."), backgroundColor: Colors.red)
                                          );
                                        }
                                      },
                                    );
                                  }),
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMyReviews() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, controller) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Müşteri Yorumları", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text("Yorum Yaz"),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                        onPressed: () {
                          Navigator.pop(context);
                          _showAddReviewDialog();
                        },
                      )
                    ],
                  ),
                  const Divider(),
                  Expanded(
                    child: FutureBuilder<List<ReviewModel>>(
                      future: DbService.instance.getReviewsByCity(_selectedCity),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("Bu bölgede henüz yorum yapılmamış."));

                        final reviews = snapshot.data!;
                        return ListView.builder(
                          controller: controller,
                          itemCount: reviews.length,
                          itemBuilder: (context, index) {
                            final review = reviews[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.orange.shade100, 
                                  child: Text(review.rating.toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange))
                                ),
                                title: Text(review.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text(review.comment),
                                trailing: Text(review.date.length > 10 ? review.date.substring(0, 10) : review.date, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          }
        );
      },
    );
  }

  void _showAddReviewDialog() {
    final commentController = TextEditingController();
    double rating = 5.0;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (innerContext, setDialogState) {
            return AlertDialog(
              title: const Text("Deneyimini Paylaş"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Puanın:", style: TextStyle(fontWeight: FontWeight.bold)),
                  Slider(
                    value: rating,
                    min: 1, max: 5, divisions: 4,
                    activeColor: Colors.orange,
                    label: rating.round().toString(),
                    onChanged: (val) => setDialogState(() => rating = val),
                  ),
                  TextField(
                    controller: commentController,
                    decoration: const InputDecoration(labelText: "Yorumun", hintText: "Lezzet, hız vb.", border: OutlineInputBorder()),
                    maxLines: 3,
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("İptal")),
                ElevatedButton(
                  onPressed: () async {
                    if (commentController.text.isEmpty) return;
                    
                    final newReview = ReviewModel(
                      userName: _lastUsedName ?? "Misafir",
                      rating: rating.toInt(),
                      date: DateTime.now().toString(),
                      comment: commentController.text,
                    );

                    String targetCity = _selectedCity == "Tümü" ? "İstanbul" : _selectedCity;
                    await DbService.instance.addReview(newReview, targetCity);
                    
                    if (!mounted) return;
                    Navigator.of(context).pop(); 
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Yorumun yayınlandı!"), backgroundColor: Colors.green)
                    );
                  },
                  child: const Text("Gönder"),
                )
              ],
            );
          }
        );
      },
    );
  }

  // --- SİPARİŞ GEÇMİŞİ ---
  void _showMyOrders() async {
    if ((_customerId == null) && (_lastUsedPhone == null || _lastUsedPhone!.isEmpty)) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lütfen önce giriş yapın veya sipariş verin.")));
      return;
    }
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75,
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Text("Sipariş Geçmişi ($_lastUsedName)", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const Divider(),
              Expanded(
                child: FutureBuilder<List<OrderModel>>(
                  future: DbService.instance.getCustomerOrders(_customerId, _lastUsedPhone),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                    if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("Sipariş bulunamadı."));
                    
                    final orders = snapshot.data!;
                    return ListView.builder(
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        return Card(
                          child: ListTile(
                            leading: Icon(
                              Icons.receipt, 
                              color: order.status == 0 ? Colors.orange : (order.status == 1 ? Colors.blue : Colors.green)
                            ),
                            title: Text(order.itemsJson, maxLines: 2, overflow: TextOverflow.ellipsis),
                            subtitle: Text("${order.totalAmount} ₺ - ${order.status == 0 ? 'Hazırlanıyor' : (order.status == 1 ? 'Yolda' : 'Teslim Edildi')}"),
                            trailing: Text(order.orderDate.length > 10 ? order.orderDate.substring(0, 10) : ""),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCartSheet() {
    final addressController = TextEditingController();
    final phoneController = TextEditingController(text: _lastUsedPhone ?? "");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(sheetContext).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Sepet (${_cart.length} Ürün)", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Divider(),
              if (_cart.isNotEmpty) ...[
                 Container(
                   constraints: const BoxConstraints(maxHeight: 150),
                   child: ListView(shrinkWrap: true, children: _cart.map((e) => Text("• ${e.name} (${e.price} ₺)")).toList()),
                 ),
                 const SizedBox(height: 10),
                 TextField(controller: addressController, decoration: const InputDecoration(labelText: "Adres", border: OutlineInputBorder())),
                 const SizedBox(height: 10),
                 TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Telefon", border: OutlineInputBorder()), keyboardType: TextInputType.phone),
                 const SizedBox(height: 10),
                 ElevatedButton(
                   style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)),
                   onPressed: () async {
                     if (addressController.text.isEmpty || phoneController.text.isEmpty) return;
                     
                     int targetStoreId = 1; 
                     final allStores = await DbService.instance.getAllStores();
                     String cityToFind = _selectedCity == "Tümü" ? "İstanbul" : _selectedCity;
                     
                     try {
                        final foundStore = allStores.firstWhere(
                          (s) => (s.city ?? "").toLowerCase() == cityToFind.toLowerCase(),
                          orElse: () => allStores.first
                        );
                        targetStoreId = foundStore.id!;
                     } catch (e) {
                        debugPrint("Mağaza bulunamadı, varsayılan kullanılıyor.");
                     }

                     String itemsString = _cart.map((e) => e.name).join(", ");
                     OrderModel newOrder = OrderModel(
                       storeId: targetStoreId, 
                       customerName: _lastUsedName ?? "Misafir", 
                       customerId: _customerId, 
                       customerPhone: phoneController.text.trim(),
                       customerAddress: addressController.text, 
                       totalAmount: _totalPrice, 
                       itemsJson: itemsString, 
                       status: 0, 
                       orderDate: DateTime.now().toString()
                     );
                     
                     await DbService.instance.addOrder(newOrder);
                     if(!mounted) return;
                     await _saveSession(phoneController.text.trim());
                     if(!mounted) return;
                     Navigator.pop(context);
                     setState(() => _cart.clear());
                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Sipariş alındı!"), backgroundColor: Colors.green));
                   },
                   child: Text("SİPARİŞİ TAMAMLA (${_totalPrice.toStringAsFixed(2)} ₺)"),
                 )
              ] else const Text("Sepetiniz boş."),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lezzet Dünyası", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          Stack(
            children: [
              IconButton(icon: const Icon(Icons.shopping_basket, color: Colors.orange), onPressed: _cart.isNotEmpty ? _showCartSheet : null),
              if (_cart.isNotEmpty)
                Positioned(right: 5, top: 5, child: CircleAvatar(radius: 8, backgroundColor: Colors.red, child: Text("${_cart.length}", style: const TextStyle(fontSize: 10, color: Colors.white))))
            ],
          )
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Colors.orange),
              accountName: Text(_lastUsedName ?? "Misafir"),
              accountEmail: Text(_lastUsedPhone ?? "Telefon Kayıtlı Değil"),
              currentAccountPicture: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, color: Colors.orange)),
            ),
            ListTile(leading: const Icon(Icons.fastfood), title: const Text("Siparişlerim"), onTap: _showMyOrders),
            ListTile(leading: const Icon(Icons.rate_review), title: const Text("Değerlendirmelerim"), onTap: _showMyReviews),
            ListTile(leading: const Icon(Icons.poll), title: const Text("Anketler"), onTap: _showPolls),
            const Divider(),
            ListTile(leading: const Icon(Icons.map), title: const Text("Mağaza Haritası"), onTap: _navigateToMap),
            ListTile(leading: const Icon(Icons.logout, color: Colors.red), title: const Text("Çıkış Yap"), onTap: _clearSession),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _cities.length,
              itemBuilder: (context, index) {
                final city = _cities[index];
                final isSelected = _selectedCity == city;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: ChoiceChip(
                    label: Text(city),
                    selected: isSelected,
                    selectedColor: Colors.orange,
                    labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
                    onSelected: (selected) {
                      if (selected) {
                        _onCityChanged(city);
                      }
                    },
                  ),
                );
              },
            ),
          ),
          
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _displayedProducts.isEmpty 
                  ? const Center(child: Text("Bu bölgede henüz ürün bulunmuyor."))
                  : GridView.builder(
                    padding: const EdgeInsets.all(15),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 15, mainAxisSpacing: 15),
                    itemCount: _displayedProducts.length,
                    itemBuilder: (context, index) {
                      final product = _displayedProducts[index];
                      return Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        child: Column(
                          children: [
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade100,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                  image: product.imagePath.isNotEmpty ? DecorationImage(image: NetworkImage(product.imagePath), fit: BoxFit.cover) : null,
                                ),
                                child: product.imagePath.isEmpty ? const Center(child: Icon(Icons.local_pizza, size: 50, color: Colors.white)) : null,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text("${product.price} ₺", style: const TextStyle(fontWeight: FontWeight.bold)),
                                      InkWell(
                                        onTap: () => _addToCart(product),
                                        child: const Icon(Icons.add_circle, color: Colors.orange, size: 30),
                                      )
                                    ],
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class StoreMapPage extends StatefulWidget {
  final String city; 
  
  const StoreMapPage({super.key, required this.city});

  @override
  State<StoreMapPage> createState() => _StoreMapPageState();
}

class _StoreMapPageState extends State<StoreMapPage> {
  Store? _store;
  LatLng? _userLocation; 
  bool _isLoading = true;
  String _statusMessage = "Konum aranıyor...";
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _initMapProcess();
  }

  Future<void> _initMapProcess() async {
    await _findStore();
    if (_store != null) {
      await _getUserLocation();
    }
  }

  Future<void> _findStore() async {
    final allStores = await DbService.instance.getAllStores();
    try {
      final foundStore = allStores.firstWhere(
        (s) => (s.city ?? "").toLowerCase() == widget.city.toLowerCase(),
        orElse: () => allStores.first, 
      );
      if (mounted) {
        setState(() {
          _store = foundStore;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }
  Future<void> _getUserLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showError("Lütfen telefonunuzun konum servisini açın.");
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _showError("Konum izni reddedildi. Haritayı kullanamazsınız.");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _showError("Konum izni kalıcı olarak engellendi. Ayarlardan açmanız lazım.");
      return;
    }

    setState(() => _statusMessage = "Konumunuz alınıyor...");
    
    try {
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (mounted) {
        setState(() {
          _userLocation = LatLng(position.latitude, position.longitude);
          _isLoading = false; 
        });
      }
    } catch (e) {
      _showError("Konum alınamadı: $e");
    }
  }

  void _showError(String message) {
    if (mounted) {
      setState(() {
        _isLoading = false; 
        _statusMessage = message; 
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.city} Yol Tarifi"), 
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: _isLoading 
        ? Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
              Text(_statusMessage, style: const TextStyle(color: Colors.grey)),
            ],
          ))
        : (_store == null || _userLocation == null)
          ? Center(child: Text(_statusMessage.contains("Konum") ? _statusMessage : "Mağaza veya Konum bulunamadı."))
          : Column(
              children: [
                Expanded(
                  flex: 3, 
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _userLocation!, 
                      initialZoom: 15.0, 
                      initialRotation: 0.0, 
                      
                      initialCameraFit: CameraFit.bounds(
                        bounds: LatLngBounds(
                          LatLng(_store!.latitude, _store!.longitude),
                          _userLocation!,
                        ),
                        padding: const EdgeInsets.all(60), 
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.pizza_app',
                      ),
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: [_userLocation!, LatLng(_store!.latitude, _store!.longitude)],
                            strokeWidth: 6.0, 
                            color: Colors.blue.withValues(alpha: 0.8), 
                            borderColor: Colors.blue.shade900, 
                            borderStrokeWidth: 2.0,
                          ),
                        ],
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(_store!.latitude, _store!.longitude),
                            width: 80,
                            height: 80,
                            child: const Column(
                              children: [
                                Icon(Icons.flag, color: Colors.red, size: 40),
                                Text("Hedef", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                              ],
                            ),
                          ),
                          Marker(
                            point: _userLocation!,
                            width: 60,
                            height: 60,
                            child: const Column(
                              children: [
                                Icon(Icons.my_location, color: Colors.blue, size: 30), // GPS İkonu
                                Text("Ben", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                      boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12, offset: Offset(0, -5))]
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.directions_car, color: Colors.blue, size: 30),
                            const SizedBox(width: 10),
                            Expanded(child: Text("Hedef: ${_store!.name}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                          ],
                        ),
                        const SizedBox(height: 10),
                        
                        Text(_store!.address, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                        const Spacer(),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                            ),
                            icon: const Icon(Icons.map),
                            label: const Text("Google Maps ile Aç"),
                            onPressed: () async {
                              final Uri url = Uri.parse("https://www.google.com/maps/dir/?api=1&destination=${_store!.latitude},${_store!.longitude}");
                              
                              try {
                                if (await canLaunchUrl(url)) {
                                  await launchUrl(url, mode: LaunchMode.externalApplication);
                                } else {
                                  if(!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Google Haritalar uygulaması bulunamadı."), backgroundColor: Colors.red)
                                  );
                                }
                              } catch (e) {
                                debugPrint(e.toString());
                              }
                            },
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}