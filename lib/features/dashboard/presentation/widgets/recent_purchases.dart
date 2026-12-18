import "package:flutter/material.dart";
import "package:intl/intl.dart";

class RecentPurchaseData {
  final String name;
  final String supermarket;
  final DateTime? date;
  final double total;
  final VoidCallback? onTap;

  const RecentPurchaseData({
    required this.name,
    this.supermarket = "",
    this.date,
    required this.total,
    this.onTap,
  });
}

class RecentPurchases extends StatelessWidget {
  final List<RecentPurchaseData> purchases;
  const RecentPurchases({super.key, required this.purchases});

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(locale: "pt_BR", symbol: "R\$");
    return Column(
      children: purchases.map((purchase) => Card(
        child: ListTile(
          title: Text(purchase.name),
          subtitle: Text([
            if (purchase.date != null) DateFormat("dd/MM/yyyy").format(purchase.date!),
            if (purchase.supermarket.isNotEmpty) purchase.supermarket,
          ].join(" • ")),
          trailing: Text(money.format(purchase.total)),
          onTap: purchase.onTap,
        ),
      )).toList(),
    );
  }
}
