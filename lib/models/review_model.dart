import 'dart:convert'; // JSON işlemleri için şart
import 'package:flutter/material.dart'; // Color sınıfı için şart

// ==========================================
// 1. REVIEW MODEL (YORUMLAR)
// ==========================================
class ReviewModel {
  final int? id;
  final String userName;
  final int rating;
  final String date;
  final String comment;

  ReviewModel({
    this.id,
    required this.userName,
    required this.rating,
    required this.date,
    required this.comment,
  });

  // Veritabanından (Map) -> Nesneye
  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: map['id'],
      userName: map['userName'],
      rating: map['rating'],
      date: map['date'],
      comment: map['comment'],
    );
  }

  // Nesneden -> Veritabanına (Map)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userName': userName,
      'rating': rating,
      'date': date,
      'comment': comment,
    };
  }
}

// ==========================================
// 2. POLL OPTION (ANKET SEÇENEĞİ)
// ==========================================
class PollOption {
  final String text;
  final double percent;
  final Color color;

  PollOption({
    required this.text,
    required this.percent,
    required this.color,
  });

  // Rengi sayısal koda (Int), nesneyi Map'e çevirir
  Map<String, dynamic> toMap() => {
    'text': text,
    'percent': percent,
    // GÜNCELLEME: .value yerine modern yöntem .toARGB32() kullanıldı
    'color': color.toARGB32(), 
  };

  // Map'ten nesneye çevirir (Sayıyı tekrar Renge dönüştürür)
  factory PollOption.fromMap(Map<String, dynamic> map) => PollOption(
    text: map['text'],
    percent: map['percent'],
    color: Color(map['color']),
  );
}

// ==========================================
// 3. POLL MODEL (ANKETİN KENDİSİ)
// ==========================================
class PollModel {
  final int? id; // Veritabanı ID'si eklendi
  final String question;
  final int totalVotes;
  final List<PollOption> options;

  PollModel({
    this.id,
    required this.question,
    required this.totalVotes,
    required this.options,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'totalVotes': totalVotes,
      'optionsJson': jsonEncode(options.map((e) => e.toMap()).toList()),
    };
  }

  factory PollModel.fromMap(Map<String, dynamic> map) {
    List<PollOption> optionsList = [];
    
    if (map['optionsJson'] != null) {
      var decoded = jsonDecode(map['optionsJson']) as List;
      optionsList = decoded.map((item) => PollOption.fromMap(item)).toList();
    }

    return PollModel(
      id: map['id'],
      question: map['question'],
      totalVotes: map['totalVotes'] ?? 0,
      options: optionsList,
    );
  }
}