import 'order_model.dart';
import 'review_model.dart'; 

class CustomerModel {
  final int? id;
  final String? googleId;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final String? profileImageUrl;
  final List<OrderModel>? orders;
  final List<ReviewModel>? reviews;

  CustomerModel({
    this.id,
    this.googleId,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.profileImageUrl,
    this.orders,
    this.reviews,
  });

  factory CustomerModel.fromMap(Map<String, dynamic> map) {
    return CustomerModel(
      id: map['id'],
      googleId: map['googleId'],
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'],
      address: map['address'],
      profileImageUrl: map['profileImageUrl'],
      orders: map['orders'] != null 
          ? (map['orders'] as List).map((x) => OrderModel.fromMap(x)).toList()
          : [],
          
      reviews: map['reviews'] != null 
          ? (map['reviews'] as List).map((x) => ReviewModel.fromMap(x)).toList()
          : [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'googleId': googleId,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'profileImageUrl': profileImageUrl,
    };
  }

  CustomerModel copyWith({
    int? id,              
    String? googleId,    
    String? name,
    String? email,
    String? phone,
    String? address,
    String? profileImageUrl,
    List<OrderModel>? orders,
    List<ReviewModel>? reviews,
  }) {
    return CustomerModel(
      id: id ?? this.id, 
      googleId: googleId ?? this.googleId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      orders: orders ?? this.orders,
      reviews: reviews ?? this.reviews,
    );
  }
}