import "package:flutter/material.dart";
import "package:intl/intl.dart";

class MonthlyExpensesCard extends StatelessWidget {
  final double total;
  const MonthlyExpensesCard({super.key, required this.total});

  @override
  Widget build(BuildContext context) {
    final value = NumberFormat.currency(locale: "pt_BR", symbol: "R\$").format(total);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Gastos deste mês"),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
          ],
        ),
      ),
    );
  }
}
