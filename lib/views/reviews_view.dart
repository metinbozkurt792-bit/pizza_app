import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/review_model.dart';
import '../services/db_service.dart';

class ReviewsView extends StatefulWidget {
  final User user;
  const ReviewsView({super.key, required this.user});

  @override
  State<ReviewsView> createState() => _ReviewsViewState();
}

class _ReviewsViewState extends State<ReviewsView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Veriler
  List<ReviewModel> _reviews = [];
  List<PollModel> _polls = [];
  bool _isLoading = true;
  bool get _isAdmin => widget.user.role == 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging && mounted) {
        setState(() {}); 
      }
    });

    _loadData(); 
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (widget.user.storeId == null) {
      setState(() => _isLoading = false);
      return;
    }

    setState(() => _isLoading = true);
    final storeId = widget.user.storeId!;
    
    final reviewsFuture = DbService.instance.getReviewsByStore(storeId);
    final pollsFuture = DbService.instance.getPollsByStore(storeId);

    final results = await Future.wait([reviewsFuture, pollsFuture]);

    if (mounted) {
      setState(() {
        _reviews = results[0] as List<ReviewModel>;
        _polls = results[1] as List<PollModel>;
        _isLoading = false;
      });
    }
  }
  Future<void> _deleteReview(int reviewId) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Yorumu Sil"),
        content: const Text("Bu yorumu kalıcı olarak silmek istediğinize emin misiniz?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("İptal")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Sil", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await DbService.instance.deleteReview(reviewId);
      await _loadData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Yorum silindi.")));
      }
    }
  }
  void _showAddPollDialog() {
    final questionCtrl = TextEditingController();
    final option1Ctrl = TextEditingController();
    final option2Ctrl = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Yeni Anket Ekle"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: questionCtrl, decoration: const InputDecoration(labelText: "Soru", hintText: "Örn: Favori Sos?")),
            const SizedBox(height: 10),
            TextField(controller: option1Ctrl, decoration: const InputDecoration(labelText: "Seçenek 1", prefixIcon: Icon(Icons.looks_one, color: Colors.orange))),
            const SizedBox(height: 10),
            TextField(controller: option2Ctrl, decoration: const InputDecoration(labelText: "Seçenek 2", prefixIcon: Icon(Icons.looks_two, color: Colors.blue))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("İptal")),
          ElevatedButton(
            onPressed: () async {
              if (questionCtrl.text.isEmpty || option1Ctrl.text.isEmpty || option2Ctrl.text.isEmpty) return;
              if (widget.user.storeId == null) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Hata: Mağaza bilgisi yok!")));
                return;
              }
              final newPoll = PollModel(
                question: questionCtrl.text,
                totalVotes: 0,
                options: [
                  PollOption(text: option1Ctrl.text, percent: 0.0, color: Colors.orange),
                  PollOption(text: option2Ctrl.text, percent: 0.0, color: Colors.blue),
                ],
              );
              final navigator = Navigator.of(dialogContext);
              await DbService.instance.addPoll(newPoll, widget.user.storeId!);
              
              await _loadData();

              navigator.pop();

              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Anket yayınlandı!")));
            },
            child: const Text("Yayınla"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Müşteri Görüşleri"),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.star), text: "Yorumlar"),
            Tab(icon: Icon(Icons.poll), text: "Anket Sonuçları"),
          ],
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : TabBarView(
            controller: _tabController,
            children: [
              _reviews.isEmpty 
                  ? const Center(child: Text("Henüz yorum yapılmamış."))
                  : _buildReviewsList(),
              _polls.isEmpty 
                  ? const Center(child: Text("Aktif anket bulunmuyor."))
                  : _buildPollsList(),
            ],
          ),
      floatingActionButton: _isAdmin && _tabController.index == 1
          ? FloatingActionButton.extended(
              onPressed: _showAddPollDialog,
              label: const Text("Anket Ekle"),
              icon: const Icon(Icons.add_chart),
              backgroundColor: Colors.purple,
              foregroundColor: Colors.white,
            )
          : null,
    );
  }
  Widget _buildReviewsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _reviews.length,
      itemBuilder: (context, index) {
        final review = _reviews[index];
        final displayDate = review.date.length > 10 ? review.date.substring(0, 10) : review.date;

        return Card(
          elevation: 3,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(review.userName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Row(
                      children: [
                        Text(displayDate, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        if (_isAdmin) 
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                            onPressed: () => _deleteReview(review.id!),
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.only(left: 8),
                          ),
                      ],
                    ),
                  ],
                ),
                _buildStarRating(review.rating),
                const SizedBox(height: 10),
                Text(review.comment, style: const TextStyle(fontSize: 14, color: Colors.black87)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStarRating(int rating) {
    return Row(
      children: List.generate(5, (index) => Icon(
        index < rating ? Icons.star : Icons.star_border,
        color: Colors.amber, size: 20,
      )),
    );
  }

  Widget _buildPollsList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 80), 
      itemCount: _polls.length,
      itemBuilder: (context, index) {
        final poll = _polls[index];
        return Card(
          elevation: 4,
          margin: const EdgeInsets.only(bottom: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(poll.question, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.purple.shade50, borderRadius: BorderRadius.circular(8)),
                      child: Text("${poll.totalVotes} Oy", style: TextStyle(color: Colors.purple.shade800, fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
                const Divider(height: 25),
                ...poll.options.map((option) => Padding(
                  padding: const EdgeInsets.only(bottom: 15.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(option.text, style: const TextStyle(fontWeight: FontWeight.w500)),
                          Text("%${(option.percent * 100).toInt()}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: option.percent,
                          backgroundColor: Colors.grey.shade200,
                          color: option.color.withValues(alpha: 1.0), 
                          minHeight: 10,
                        ),
                      ),
                    ],
                  ),
                )),
              ],
            ),
          ),
        );
      },
    );
  }
}