import "package:flutter/material.dart";
import "package:intl/intl.dart";

class CategoryChart extends StatelessWidget {
  final Map<String, double> totals;
  const CategoryChart({super.key, required this.totals});

  @override
  Widget build(BuildContext context) {
    final total = totals.values.fold<double>(0, (sum, value) => sum + value);
    final entries = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final money = NumberFormat.currency(locale: "pt_BR", symbol: "R\$");
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Gastos por categoria", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            if (entries.isEmpty) const Text("Sem gastos por categoria neste mês."),
            ...entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(child: Text(entry.key)),
                    Text(money.format(entry.value)),
                  ]),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: total == 0 ? 0 : entry.value / total,
                    minHeight: 6,
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}
