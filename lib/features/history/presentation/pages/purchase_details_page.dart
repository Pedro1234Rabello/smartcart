import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:intl/intl.dart";

class PurchaseDetailsPage extends StatelessWidget {
  final Map<String, dynamic> purchase;

  const PurchaseDetailsPage({super.key, required this.purchase});

  String _currency(num value) =>
      NumberFormat.currency(locale: "pt_BR", symbol: "R\$").format(value);

  @override
  Widget build(BuildContext context) {
    final rawItems = purchase["items"] as List<dynamic>? ?? [];
    final items = rawItems.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    final dateValue = purchase["purchaseDate"];
    final date = dateValue is Timestamp
        ? dateValue.toDate()
        : dateValue is DateTime
            ? dateValue
            : DateTime.tryParse(dateValue?.toString() ?? "");
    final total = (purchase["total"] as num?)?.toDouble() ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text("Detalhes da compra")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            purchase["name"]?.toString() ?? "Compra",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(date == null ? "Data não informada" : DateFormat("dd/MM/yyyy 'às' HH:mm", "pt_BR").format(date)),
          if ((purchase["supermarket"] ?? "").toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text("Supermercado: ${purchase["supermarket"]}"),
            ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Total da compra"),
                  Text(_currency(total), style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text("Produtos", style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          ...items.map((item) {
            final quantity = (item["quantity"] as num?)?.toDouble() ?? 0;
            final unitPrice = (item["unitPrice"] as num?)?.toDouble() ?? 0;
            final subtotal = (item["subtotal"] as num?)?.toDouble() ?? quantity * unitPrice;
            return Card(
              child: ListTile(
                title: Text(item["name"]?.toString() ?? "Produto"),
                subtitle: Text(
                  "${quantity.toString().replaceAll(".", ",")} ${item["unit"] ?? "un"} × ${_currency(unitPrice)}",
                ),
                trailing: Text(_currency(subtotal), style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            );
          }),
        ],
      ),
    );
  }
}
