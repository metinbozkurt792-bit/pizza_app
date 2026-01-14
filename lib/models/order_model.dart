class OrderModel {
  final int? id;
  final int? storeId;
  final int? customerId;
  final String customerName;
  final String customerPhone;
  final double totalAmount;
  final String customerAddress;
  final String itemsJson;
  final String orderDate;
  
  int status; 

  OrderModel({
    this.id,
    this.storeId,
    this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.totalAmount,
    required this.customerAddress,
    required this.itemsJson,
    required this.status,
    required this.orderDate,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'],
      storeId: map['storeId'],
      customerId: map['customerId'],
      customerName: map['customerName'] ?? '',
      customerPhone: map['customerPhone'] ?? '',
      totalAmount: (map['totalAmount'] as num).toDouble(),
      customerAddress: map['customerAddress'] ?? '',
      itemsJson: map['itemsJson'] ?? '',
      status: map['status'] ?? 0,
      orderDate: map['orderDate'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'storeId': storeId,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'totalAmount': totalAmount,
      'customerAddress': customerAddress,
      'itemsJson': itemsJson,
      'status': status,
      'orderDate': orderDate,
    };
  }
}