import "package:flutter/material.dart";
import "package:intl/intl.dart";

class BudgetCard extends StatelessWidget {
  final double? budget;
  final double spent;
  final VoidCallback onEdit;

  const BudgetCard({
    super.key,
    required this.budget,
    required this.spent,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(locale: "pt_BR", symbol: "R\$");
    final remaining = budget == null ? null : budget! - spent;
    final progress = budget == null || budget! <= 0
        ? 0.0
        : (spent / budget!).clamp(0.0, 1.0).toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(child: Text("Orçamento mensal")),
                IconButton(onPressed: onEdit, icon: const Icon(Icons.edit_outlined)),
              ],
            ),
            if (budget == null)
              const Text("Nenhum orçamento definido.")
            else ...[
              Text("${money.format(spent)} de ${money.format(budget)}"),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 8),
              Text(
                remaining! < 0
                    ? "Limite ultrapassado em ${money.format(-remaining)}"
                    : remaining == 0
                        ? "Limite atingido."
                        : "Saldo: ${money.format(remaining)}",
              ),
            ],
          ],
        ),
      ),
    );
  }
}
