import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'login_view.dart';
import 'workplace_view.dart';
import 'menu_view.dart'; 
import 'orders_view.dart'; 
import 'deliveredorders_view.dart'; 
import 'reviews_view.dart';
import 'settings_view.dart';

class DashboardView extends StatelessWidget {
  final User user; 

  const DashboardView({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pizza Yönetim Paneli"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              color: Colors.orange.shade50,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.orange,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text("Merhaba, ${user.fullName}", style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(user.role == 1 ? "Şube Müdürü" : "Personel"),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [
                  _buildMenuCard(context, "İşyerim", Icons.store, Colors.blue),
                  _buildMenuCard(context, "Menülerim", Icons.restaurant_menu, Colors.orange),
                  _buildMenuCard(context, "Siparişlerim", Icons.shopping_basket, Colors.green),
                  _buildMenuCard(context, "Teslim Edilen", Icons.check_circle, Colors.teal),
                  _buildMenuCard(context, "Anket & Yorum", Icons.star, Colors.purple), // <-- Artık çalışıyor
                  _buildMenuCard(context, "Ayarlar", Icons.settings, Colors.grey),
                  _buildMenuCard(context, "Oturumu Kapat", Icons.exit_to_app, Colors.red, isLogout: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildMenuCard(BuildContext context, String title, IconData icon, Color color, {bool isLogout = false}) {
    return InkWell(
      onTap: () {
        if (isLogout) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginView()),
          );
        } else if (title == "İşyerim") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => WorkplaceView(user: user)),
          );
        } else if (title == "Menülerim") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => MenuView(user: user)),
          );
        } else if (title == "Siparişlerim") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => OrdersView(user: user)),
          );
        } else if (title == "Teslim Edilen") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DeliveredOrdersView(user: user)),
          );
        } else if (title == "Anket & Yorum") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ReviewsView(user: user)),
          );
        }else if (title == "Ayarlar") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SettingsView(user: user)),
          );
        } else {
          // --- HAZIR OLMAYANLAR ---
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("$title sayfasına gidiliyor... (Yakında)")),
          );
        }
      },
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}