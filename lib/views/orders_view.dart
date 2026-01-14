import 'dart:async'; 
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/order_model.dart';
import '../services/db_service.dart';

class OrdersView extends StatefulWidget {
  final User user;
  const OrdersView({super.key, required this.user});

  @override
  State<OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<OrdersView> {
  List<OrderModel> _orders = [];
  bool _isLoading = true;

  final Map<int, Timer> _cancelTimers = {};
  final Map<int, int> _cancelCountdowns = {};

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  @override
  void dispose() {
    for (var timer in _cancelTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }
  Future<void> _loadOrders() async {
    if (widget.user.storeId == null) {
      if(mounted) setState(() => _isLoading = false);
      return;
    }

    final orders = await DbService.instance.getOrdersByStore(widget.user.storeId!);
    final activeOrders = orders.where((o) => o.status < 2).toList(); 

    if (mounted) {
      setState(() {
        _orders = activeOrders;
        _isLoading = false;
      });
    }
  }
  Future<void> _updateStatus(OrderModel order, int newStatus) async {
    try {
       await DbService.instance.updateOrderStatus(order.id!, newStatus);
    } catch (e) {
      debugPrint("DB Hatası: $e");
    }

    if (mounted) {
      setState(() {
        if (newStatus == 2 || newStatus == 4) {
          _orders.removeWhere((element) => element.id == order.id);
          
          String mesaj = newStatus == 2 ? "Sipariş Teslim Edildi! 🟢" : "Sipariş İptal Edildi! 🔴";
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(mesaj),
              backgroundColor: newStatus == 2 ? Colors.green : Colors.red,
              duration: const Duration(seconds: 2),
            ),
          );
        } else {
          order.status = newStatus;
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Durum güncellendi: ${_getStatusText(newStatus)}"),
              backgroundColor: _getStatusColor(newStatus),
              duration: const Duration(seconds: 1),
            ),
          );
        }
      });
    }
  }
  void _startCancelTimer(OrderModel order) {
    setState(() {
      _cancelCountdowns[order.id!] = 120; 
    });

    _cancelTimers[order.id!] = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_cancelCountdowns[order.id!]! > 0) {
          _cancelCountdowns[order.id!] = _cancelCountdowns[order.id!]! - 1;
        } else {
          _commitCancel(order);
        }
      });
    });
  }

  void _commitCancel(OrderModel order) {
    _cancelTimers[order.id!]?.cancel();
    _cancelTimers.remove(order.id!);
    _cancelCountdowns.remove(order.id!);
    
    _updateStatus(order, 4); 
  }

  void _undoCancel(OrderModel order) {
    _cancelTimers[order.id!]?.cancel();
    setState(() {
      _cancelTimers.remove(order.id!);
      _cancelCountdowns.remove(order.id!);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
       const SnackBar(content: Text("İptal işlemi geri alındı!"), backgroundColor: Colors.green),
    );
  }
  String _getStatusText(int status) {
    switch (status) {
      case 0: return "Hazırlanıyor";
      case 1: return "Yolda";       
      case 2: return "Teslim Edildi";
      case 4: return "İptal";
      default: return "Onay Bekliyor";
    }
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 0: return Colors.orange;
      case 1: return Colors.purple; 
      case 2: return Colors.green;  
      case 4: return Colors.red;    
      default: return Colors.grey;
    }
  }

  IconData _getStatusIcon(int status) {
    switch (status) {
      case 0: return Icons.soup_kitchen;
      case 1: return Icons.delivery_dining;
      case 2: return Icons.check_circle;
      case 4: return Icons.cancel;
      default: return Icons.access_time;
    }
  }

  void _showStatusDialog(OrderModel order) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Sipariş Durumunu Değiştir", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Divider(),
              
              _buildStatusOption(order, 0, "Hazırlanıyor", Icons.soup_kitchen, Colors.orange), 
              _buildStatusOption(order, 1, "Yola Çıkar", Icons.delivery_dining, Colors.purple), 
              _buildStatusOption(order, 2, "Teslim Et", Icons.check_circle, Colors.green),      
              _buildStatusOption(order, 4, "İptal Et", Icons.cancel, Colors.red),               
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusOption(OrderModel order, int status, String text, IconData icon, Color color) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(text),
      onTap: () {
        Navigator.pop(context);
        if (status == 4) {
          _startCancelTimer(order);
        } else {
          _updateStatus(order, status);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gelen Siparişler"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _loadOrders,
        color: Colors.orange,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _orders.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _orders.length,
                    itemBuilder: (context, index) {
                      final order = _orders[index];
                      if (_cancelTimers.containsKey(order.id)) {
                        return _buildCancelingCard(order);
                      }
                      return _buildOrderCard(order);
                    },
                  ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.3),
        const Center(
          child: Column(
            children: [
              Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey),
              SizedBox(height: 10),
              Text("Şu an aktif sipariş yok.", style: TextStyle(color: Colors.grey, fontSize: 16)),
              Text("(Listeyi yenilemek için aşağı kaydırın)", style: TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCancelingCard(OrderModel order) {
    final remainingTime = _cancelCountdowns[order.id!] ?? 0;
    
    return Card(
      color: Colors.red.shade50,
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.red, width: 2)
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.red),
                SizedBox(width: 8),
                Text("Sipariş İptal Ediliyor!", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
            const SizedBox(height: 10),
            Text("${order.customerName} siparişi silinecek.", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            Text(
              "$remainingTime saniye kaldı",
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _commitCancel(order),
                    icon: const Icon(Icons.delete_forever),
                    label: const Text("Hemen Sil"),
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _undoCancel(order),
                    icon: const Icon(Icons.undo),
                    label: const Text("GERİ AL"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    final statusColor = _getStatusColor(order.status);

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(_getStatusIcon(order.status), color: statusColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      _getStatusText(order.status),
                      style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Text(
                  order.orderDate.length > 10 ? order.orderDate.substring(11, 16) : "", 
                  style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(order.customerName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(
                      "${order.totalAmount} ₺",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(child: Text(order.customerAddress, style: const TextStyle(color: Colors.black54))),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.phone, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(order.customerPhone, style: const TextStyle(color: Colors.black54)),
                  ],
                ),
                const Divider(height: 20),
                Text(order.itemsJson, style: const TextStyle(fontSize: 16, color: Colors.black87)),
              ],
            ),
          ),
          if (order.status < 2) 
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: statusColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _showStatusDialog(order),
                  child: const Text("DURUMU GÜNCELLE"),
                ),
              ),
            ),
        ],
      ),
    );
  }
}