import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:intl/intl.dart";

import "../../../shopping_lists/domain/entities/shopping_list.dart";
import "../../../shopping_lists/shopping_item.dart";
import "purchase_details_page.dart";

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  DateTimeRange? _period;
  bool _duplicating = false;

  String _currency(num value) =>
      NumberFormat.currency(locale: "pt_BR", symbol: "R\$").format(value);

  CollectionReference<Map<String, dynamic>>? get _history {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("purchase_history");
  }

  Future<void> _selectPeriod() async {
    final now = DateTime.now();
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDateRange: _period,
      helpText: "Filtrar compras por período",
    );
    if (selected != null) setState(() => _period = selected);
  }

  Future<void> _duplicate(Map<String, dynamic> purchase) async {
    if (_duplicating) return;
    setState(() => _duplicating = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("Faça login novamente.");
      final rawItems = purchase["items"] as List<dynamic>? ?? [];
      final items = rawItems.whereType<Map>().map((raw) {
        final item = Map<String, dynamic>.from(raw);
        return ShoppingItem(
          id: DateTime.now().microsecondsSinceEpoch.toString() + item["name"].toString().hashCode.toString(),
          productId: item["productId"]?.toString(),
          brand: item["brand"]?.toString(),
          imageUrl: item["imageUrl"]?.toString(),
          name: item["name"]?.toString() ?? "",
          quantity: (item["quantity"] as num?)?.toDouble() ?? 1,
          unit: item["unit"]?.toString() ?? "un",
          unitPrice: (item["unitPrice"] as num?)?.toDouble(),
          category: item["category"]?.toString() ?? "Outros",
          isPurchased: false,
        );
      }).toList();

      final list = ShoppingList(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: "${purchase["name"] ?? "Compra"} (cópia)",
        supermarket: purchase["supermarket"]?.toString() ?? "",
        createdAt: DateTime.now(),
        items: items,
      );
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("shopping_lists")
          .doc(list.id)
          .set(list.toMap());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Compra duplicada como uma nova lista aberta.")),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Não foi possível duplicar esta compra.")),
      );
    } finally {
      if (mounted) setState(() => _duplicating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = _history;
    if (history == null) {
      return const Scaffold(body: Center(child: Text("Entre na sua conta para consultar o histórico.")));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Histórico de compras"),
        actions: [
          IconButton(
            tooltip: "Filtrar por período",
            onPressed: _selectPeriod,
            icon: const Icon(Icons.filter_alt_outlined),
          ),
          if (_period != null)
            IconButton(
              tooltip: "Limpar filtro",
              onPressed: () => setState(() => _period = null),
              icon: const Icon(Icons.filter_alt_off_outlined),
            ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: history.orderBy("purchaseDate", descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Não foi possível carregar o histórico."),
                  TextButton(onPressed: () => setState(() {}), child: const Text("Tentar novamente")),
                ],
              ),
            );
          }
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs.where((doc) {
            if (_period == null) return true;
            final raw = doc.data()["purchaseDate"];
            final date = raw is Timestamp ? raw.toDate() : DateTime.tryParse(raw?.toString() ?? "");
            if (date == null) return false;
            final start = DateTime(_period!.start.year, _period!.start.month, _period!.start.day);
            final end = DateTime(_period!.end.year, _period!.end.month, _period!.end.day, 23, 59, 59);
            return !date.isBefore(start) && !date.isAfter(end);
          }).toList();

          if (docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.history, size: 54),
                    const SizedBox(height: 12),
                    Text(_period == null ? "Nenhuma compra finalizada" : "Nenhuma compra neste período"),
                    const SizedBox(height: 6),
                    const Text("As compras concluídas aparecerão aqui.", textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();
              final rawDate = data["purchaseDate"];
              final date = rawDate is Timestamp ? rawDate.toDate() : DateTime.tryParse(rawDate?.toString() ?? "");
              final total = (data["total"] as num?)?.toDouble() ?? 0;
              final supermarket = data["supermarket"]?.toString() ?? "";
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: const CircleAvatar(child: Icon(Icons.shopping_bag_outlined)),
                  title: Text(data["name"]?.toString() ?? "Compra"),
                  subtitle: Text([
                    if (date != null) DateFormat("dd/MM/yyyy", "pt_BR").format(date),
                    if (supermarket.isNotEmpty) supermarket,
                    "${data["itemsCount"] ?? 0} produtos",
                  ].join(" • ")),
                  trailing: Text(_currency(total), style: const TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PurchaseDetailsPage(purchase: data)),
                  ),
                  onLongPress: _duplicating ? null : () => _duplicate(data),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: _duplicating
          ? const FloatingActionButton(onPressed: null, child: CircularProgressIndicator())
          : null,
    );
  }
}
