import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/order_model.dart';
import '../services/db_service.dart';

class DeliveredOrdersView extends StatefulWidget {
  final User user;
  const DeliveredOrdersView({super.key, required this.user});

  @override
  State<DeliveredOrdersView> createState() => _DeliveredOrdersViewState();
}

class _DeliveredOrdersViewState extends State<DeliveredOrdersView> {
  List<OrderModel> _historyOrders = [];
  double _dailyTotal = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDailyHistory();
  }

  Future<void> _loadDailyHistory() async {
    if (widget.user.storeId == null) return;
    final allOrders = await DbService.instance.getOrdersByStore(widget.user.storeId!);
    String todayStr = DateTime.now().toString().substring(0, 10);

    List<OrderModel> filteredList = [];
    double totalMoney = 0.0;

    for (var order in allOrders) {
      String orderDateStr = order.orderDate.length >= 10 
          ? order.orderDate.substring(0, 10) 
          : "";

      if (orderDateStr == todayStr) {
        if (order.status == 2 || order.status == 4) {
          filteredList.add(order);
          if (order.status == 2) {
            totalMoney += order.totalAmount;
          }
        }
      }
    }

    filteredList = filteredList.reversed.toList();

    if (mounted) {
      setState(() {
        _historyOrders = filteredList;
        _dailyTotal = totalMoney;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Günün Özeti"),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildSummaryCard(),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                const Icon(Icons.history, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  "Bugünün Geçmişi (${_historyOrders.length} İşlem)",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadDailyHistory,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _historyOrders.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: _historyOrders.length,
                          itemBuilder: (context, index) {
                            return _buildHistoryItem(_historyOrders[index]);
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade800, Colors.green.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.3), 
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Günlük Toplam Kazanç",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            "${_dailyTotal.toStringAsFixed(2)} ₺",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "* İptal edilen siparişler toplama dahil değildir.",
            style: TextStyle(color: Colors.white54, fontSize: 12, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(OrderModel order) {
    bool isDelivered = order.status == 2;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isDelivered ? Colors.green.shade100 : Colors.red.shade100,
          child: Icon(
            isDelivered ? Icons.check : Icons.close,
            color: isDelivered ? Colors.green : Colors.red,
          ),
        ),
        title: Text(
          order.customerName,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: isDelivered ? null : TextDecoration.lineThrough,
            color: isDelivered ? Colors.black : Colors.grey,
          ),
        ),
        subtitle: Text(
          "${order.orderDate.length > 16 ? order.orderDate.substring(11, 16) : order.orderDate} • ${isDelivered ? 'Teslim Edildi' : 'İptal Edildi'}",
          style: TextStyle(color: isDelivered ? Colors.green : Colors.red),
        ),
        trailing: Text(
          "${order.totalAmount} ₺",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDelivered ? Colors.green.shade700 : Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.15),
        const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.receipt_long, size: 80, color: Colors.grey),
              SizedBox(height: 10),
              Text("Bugün henüz tamamlanan sipariş yok.", style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }
}