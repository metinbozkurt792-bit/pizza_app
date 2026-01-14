import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';
import '../models/store_model.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/review_model.dart';
import '../models/customer_model.dart'; 

class DbService {

  static const String _dbName = 'pizza_app_v19.db'; 
  static const int _dbVersion = 1;
  static const String _tblUsers = 'users';
  static const String _tblCustomers = 'customers';
  static const String _tblStores = 'stores';
  static const String _tblProducts = 'products';
  static const String _tblOrders = 'orders';
  static const String _tblReviews = 'reviews';
  static const String _tblPolls = 'polls';
  static const String _tblPollVotes = 'poll_votes';

  static final DbService instance = DbService._init();
  static Database? _database;

  DbService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(_dbName);
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await _createTables(db);
    await _seedDummyData(db);
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE $_tblUsers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fullName TEXT,
        email TEXT,
        password TEXT,
        role INTEGER,
        storeId INTEGER,
        profileImagePath TEXT 
      )
    ''');

    await db.execute('''
      CREATE TABLE $_tblCustomers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        googleId TEXT, 
        name TEXT,
        email TEXT,
        phone TEXT,
        address TEXT,
        profileImageUrl TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE $_tblStores (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        city TEXT,
        address TEXT,
        phone TEXT,
        description TEXT,
        latitude REAL,
        longitude REAL
      )
    ''');


    await db.execute('''
      CREATE TABLE $_tblProducts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        price REAL,
        description TEXT,
        imagePath TEXT,
        storeId INTEGER
      )
    ''');


    await db.execute('''
      CREATE TABLE $_tblOrders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        storeId INTEGER,
        customerId INTEGER, 
        customerName TEXT,
        customerPhone TEXT,
        customerAddress TEXT,
        totalAmount REAL,
        itemsJson TEXT,
        status INTEGER,
        orderDate TEXT
      )
    ''');


    await db.execute('''
      CREATE TABLE $_tblReviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userName TEXT,
        rating INTEGER,
        date TEXT,
        comment TEXT,
        storeId INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE $_tblPolls (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        question TEXT,
        totalVotes INTEGER,
        optionsJson TEXT,
        storeId INTEGER
      )
    ''');


    await db.execute('''
      CREATE TABLE $_tblPollVotes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pollId INTEGER,
        customerId INTEGER
      )
    ''');
  }

  Future<void> _seedDummyData(Database db) async {
  
    await db.insert(_tblStores, {
      'name': 'Kadıköy Merkez', 'city': 'İstanbul', 'address': 'Moda Cad. No:1',
      'latitude': 40.9901, 'longitude': 29.0291
    }); 

    await db.insert(_tblStores, {
      'name': 'Alsancak Şube', 'city': 'İzmir', 'address': 'Kıbrıs Şehitleri Cad.',
      'latitude': 38.4382, 'longitude': 27.1418
    }); 

    await db.insert(_tblStores, {
      'name': 'Çankaya Şube', 'city': 'Ankara', 'address': 'Tunalı Hilmi Cad.',
      'latitude': 39.9080, 'longitude': 32.8630
    }); 

    await db.insert(_tblStores, {
      'name': 'Konyaaltı Şube', 'city': 'Antalya', 'address': 'Atatürk Bulvarı',
      'latitude': 36.8700, 'longitude': 30.6000
    }); 

    await db.insert(_tblUsers, {'fullName': 'Ahmet İstanbul', 'email': 'ist@pizza.com', 'password': '123', 'role': 1, 'storeId': 1});
    await db.insert(_tblUsers, {'fullName': 'Mehmet İzmir', 'email': 'izmir@pizza.com', 'password': '123', 'role': 1, 'storeId': 2});
    await db.insert(_tblUsers, {'fullName': 'Ayşe Ankara', 'email': 'ankara@pizza.com', 'password': '123', 'role': 1, 'storeId': 3});
    await db.insert(_tblUsers, {'fullName': 'Can Antalya', 'email': 'antalya@pizza.com', 'password': '123', 'role': 1, 'storeId': 4});


    await db.insert(_tblCustomers, {
      'name': 'Veli Müşteri', 'email': 'veli@gmail.com', 'phone': '05559998877', 'address': 'Ev', 'googleId': null
    });


    await db.insert(_tblProducts, {'name': 'Margarita (İst)', 'price': 120.0, 'description': 'Klasik.', 'imagePath': '', 'storeId': 1});
    await db.insert(_tblProducts, {'name': 'Sucuklu (İst)', 'price': 160.0, 'description': 'Bol malzemeli.', 'imagePath': '', 'storeId': 1});

    await db.insert(_tblProducts, {'name': 'İzmir Bomba', 'price': 150.0, 'description': 'Tatlı.', 'imagePath': '', 'storeId': 2});
    await db.insert(_tblProducts, {'name': 'Kumru Pizza', 'price': 180.0, 'description': 'Sosis, salam.', 'imagePath': '', 'storeId': 2});
  
    await db.insert(_tblProducts, {'name': 'Ankara Kavurmalı', 'price': 200.0, 'description': 'Kavurmalı.', 'imagePath': '', 'storeId': 3});
    await db.insert(_tblProducts, {'name': 'Aspava Pizza', 'price': 190.0, 'description': 'Soslu dönerli.', 'imagePath': '', 'storeId': 3});
  
    await db.insert(_tblProducts, {'name': 'Akdeniz Pizza', 'price': 220.0, 'description': 'Deniz ürünlü.', 'imagePath': '', 'storeId': 4});
    await db.insert(_tblProducts, {'name': 'Hafif Sebzeli', 'price': 140.0, 'description': 'Yaz sıcaklarına özel.', 'imagePath': '', 'storeId': 4});-
    await db.insert(_tblReviews, {'userName': 'Ali K.', 'rating': 5, 'date': '2023-10-01', 'comment': 'Kadıköy şubesi süper!', 'storeId': 1});
    await db.insert(_tblReviews, {'userName': 'Ceren S.', 'rating': 4, 'date': '2023-10-02', 'comment': 'İzmir bombası efsane.', 'storeId': 2});
  }

  Future<User?> login(String email, String password) async {
    final db = await instance.database;
    final result = await db.query(_tblUsers, where: 'email = ? AND password = ?', whereArgs: [email, password]);
    return result.isNotEmpty ? User.fromMap(result.first) : null;
  }
  Future<int> changePassword(int userId, String newPassword) async => await (await instance.database).update(_tblUsers, {'password': newPassword}, where: 'id = ?', whereArgs: [userId]);
  Future<int> updateProfileImage(int userId, String imagePath) async => await (await instance.database).update(_tblUsers, {'profileImagePath': imagePath}, where: 'id = ?', whereArgs: [userId]);

  Future<CustomerModel?> addOrUpdateGoogleCustomer(CustomerModel customer) async {
    final db = await instance.database;
    final result = await db.query(_tblCustomers, where: 'googleId = ?', whereArgs: [customer.googleId]);
    final resultByEmail = await db.query(_tblCustomers, where: 'email = ?', whereArgs: [customer.email]);

    if (result.isNotEmpty || resultByEmail.isNotEmpty) {
      final existingRecord = result.isNotEmpty ? result.first : resultByEmail.first;
      final existingId = existingRecord['id'] as int;
      final customerMap = customer.toMap(); customerMap.remove('id');
      await db.update(_tblCustomers, customerMap, where: 'id = ?', whereArgs: [existingId]);
      return customer.copyWith(id: existingId); 
    } else {
      final id = await db.insert(_tblCustomers, customer.toMap());
      return customer.copyWith(id: id);
    }
  }
  Future<int> addCustomer(CustomerModel customer) async => await (await instance.database).insert(_tblCustomers, customer.toMap());
  Future<CustomerModel?> getCustomerByEmail(String email) async {
    final db = await instance.database;
    final result = await db.query(_tblCustomers, where: 'email = ?', whereArgs: [email]);
    return result.isNotEmpty ? CustomerModel.fromMap(result.first) : null;
  }
  Future<int> updateCustomer(CustomerModel customer) async => await (await instance.database).update(_tblCustomers, customer.toMap(), where: 'id = ?', whereArgs: [customer.id]);

  Future<List<Product>> getProductsByStore(int storeId) async {
    final db = await instance.database;
    final result = await db.query(_tblProducts, where: 'storeId = ?', whereArgs: [storeId], orderBy: 'id DESC');
    return result.map((json) => Product.fromMap(json)).toList();
  }
  Future<List<Product>> getProductsByCity(String city) async {
    final db = await instance.database;
    if (city == "Tümü") {
      final result = await db.query(_tblProducts, orderBy: 'id DESC');
      return result.map((json) => Product.fromMap(json)).toList();
    }
    final result = await db.rawQuery('SELECT p.* FROM $_tblProducts p INNER JOIN $_tblStores s ON p.storeId = s.id WHERE s.city = ? ORDER BY p.id DESC', [city]);
    return result.map((json) => Product.fromMap(json)).toList();
  }
  Future<int> addProduct(Product product) async => await (await instance.database).insert(_tblProducts, product.toMap());
  Future<int> deleteProduct(int id) async => await (await instance.database).delete(_tblProducts, where: 'id = ?', whereArgs: [id]);
  Future<int> updateProduct(Product product) async => await (await instance.database).update(_tblProducts, product.toMap(), where: 'id = ?', whereArgs: [product.id]);
  Future<int> addOrder(OrderModel order) async => await (await instance.database).insert(_tblOrders, order.toMap());
  Future<List<OrderModel>> getOrdersByStore(int storeId) async {
    final db = await instance.database;
    final result = await db.query(_tblOrders, where: 'storeId = ?', whereArgs: [storeId], orderBy: 'status ASC, id DESC');
    return result.map((json) => OrderModel.fromMap(json)).toList();
  }
  Future<List<OrderModel>> getCustomerOrders(int? customerId, String? phone) async {
    final db = await instance.database;
    if (customerId != null) {
      final result = await db.query(_tblOrders, where: 'customerId = ?', whereArgs: [customerId], orderBy: 'id DESC');
      if (result.isNotEmpty) return result.map((json) => OrderModel.fromMap(json)).toList();
    }
    if (phone != null && phone.isNotEmpty) {
      String cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
      if (cleanPhone.startsWith('0')) cleanPhone = cleanPhone.substring(1);
      final result = await db.query(_tblOrders, where: "customerPhone LIKE ?", whereArgs: ['%$cleanPhone%'], orderBy: 'id DESC');
      return result.map((json) => OrderModel.fromMap(json)).toList();
    }
    return [];
  }
  Future<int> updateOrderStatus(int id, int newStatus) async => await (await instance.database).update(_tblOrders, {'status': newStatus}, where: 'id = ?', whereArgs: [id]);

  Future<List<ReviewModel>> getReviewsByCity(String city) async {
    final db = await instance.database;
    if (city == "Tümü") {
      final result = await db.query(_tblReviews, orderBy: 'id DESC');
      return result.map((json) => ReviewModel.fromMap(json)).toList();
    }
    final result = await db.rawQuery('''
      SELECT r.* FROM $_tblReviews r
      INNER JOIN $_tblStores s ON r.storeId = s.id
      WHERE s.city = ?
      ORDER BY r.id DESC
    ''', [city]);
    return result.map((json) => ReviewModel.fromMap(json)).toList();
  }

  Future<List<ReviewModel>> getReviewsByStore(int storeId) async {
    final db = await instance.database;
    final result = await db.query(_tblReviews, where: 'storeId = ?', whereArgs: [storeId], orderBy: 'id DESC');
    return result.map((json) => ReviewModel.fromMap(json)).toList();
  }


  Future<int> addReview(ReviewModel review, String city) async {
    final db = await instance.database;
    final storeResult = await db.query(_tblStores, where: 'city = ?', whereArgs: [city], limit: 1);
    int targetStoreId = 1; 
    if (storeResult.isNotEmpty) targetStoreId = storeResult.first['id'] as int;

    final reviewMap = review.toMap();
    reviewMap['storeId'] = targetStoreId; 
    return await db.insert(_tblReviews, reviewMap);
  }
  
  Future<int> deleteReview(int id) async => await (await instance.database).delete(_tblReviews, where: 'id = ?', whereArgs: [id]);

  Future<List<PollModel>> getPollsByCity(String city) async {
    final db = await instance.database;
    if (city == "Tümü") {
      final result = await db.query(_tblPolls, orderBy: 'id DESC');
      return result.map((json) => PollModel.fromMap(json)).toList();
    }
    final result = await db.rawQuery('''
      SELECT p.* FROM $_tblPolls p
      INNER JOIN $_tblStores s ON p.storeId = s.id
      WHERE s.city = ?
      ORDER BY p.id DESC
    ''', [city]);
    return result.map((json) => PollModel.fromMap(json)).toList();
  }

  Future<List<PollModel>> getPollsByStore(int storeId) async {
    final db = await instance.database;
    final result = await db.query(_tblPolls, where: 'storeId = ?', whereArgs: [storeId], orderBy: 'id DESC');
    return result.map((json) => PollModel.fromMap(json)).toList();
  }

  Future<int> addPoll(PollModel poll, int storeId) async {
    final db = await instance.database;
    final pollMap = poll.toMap();
    pollMap['storeId'] = storeId;
    return await db.insert(_tblPolls, pollMap);
  }
  
  Future<bool> votePoll(int pollId, int optionIndex, int customerId) async {
    final db = await instance.database;
    final existingVote = await db.query(_tblPollVotes, where: 'pollId = ? AND customerId = ?', whereArgs: [pollId, customerId]);
    if (existingVote.isNotEmpty) return false; 

    final result = await db.query(_tblPolls, where: 'id = ?', whereArgs: [pollId]);
    if (result.isEmpty) return false;

    PollModel poll = PollModel.fromMap(result.first);
    int currentTotal = poll.totalVotes;
    int newTotal = currentTotal + 1;
    List<PollOption> newOptions = [];

    for (int i = 0; i < poll.options.length; i++) {
      double estimatedVotes = currentTotal * poll.options[i].percent;
      if (i == optionIndex) estimatedVotes += 1;
      double newPercent = estimatedVotes / newTotal;
      newOptions.add(PollOption(text: poll.options[i].text, percent: newPercent, color: poll.options[i].color));
    }

    final updatedPoll = PollModel(id: poll.id, question: poll.question, totalVotes: newTotal, options: newOptions);
    await db.update(_tblPolls, updatedPoll.toMap(), where: 'id = ?', whereArgs: [pollId]);
    await db.insert(_tblPollVotes, {'pollId': pollId, 'customerId': customerId});
    return true;
  }

  Future<Store?> getStore(int id) async {
    final db = await instance.database;
    final result = await db.query(_tblStores, where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? Store.fromMap(result.first) : null;
  }
  Future<List<Store>> getAllStores() async {
    final db = await instance.database;
    final result = await db.query(_tblStores);
    return result.map((json) => Store.fromMap(json)).toList();
  }
  Future<int> updateStore(Store store) async => await (await instance.database).update(_tblStores, store.toMap(), where: 'id = ?', whereArgs: [store.id]);
  Future<List<ReviewModel>> getReviews() async => await getReviewsByCity("Tümü");
  Future<List<PollModel>> getPolls() async => await getPollsByCity("Tümü");
  Future<int> addReviewLegacy(ReviewModel review) async => await addReview(review, "İstanbul"); 
  Future<int> addPollLegacy(PollModel poll) async => await addPoll(poll, 1);
}