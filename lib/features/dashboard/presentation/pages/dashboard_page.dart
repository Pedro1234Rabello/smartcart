import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:intl/intl.dart";

import "../../../../app/theme/app_colors.dart";
import "../../../history/presentation/pages/purchase_details_page.dart";

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  String _currency(num value) =>
      NumberFormat.currency(locale: "pt_BR", symbol: "R\$").format(value);

  DateTime? _date(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.tryParse(value?.toString() ?? "");
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Entre na sua conta para continuar.")),
      );
    }

    final userRef = FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid);

    final historyRef = userRef.collection("purchase_history");

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Smartcart",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Center(
              child: Text(
                "Olá, ${user.displayName?.split(" ").first ?? "bem-vindo"}",
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: historyRef
            .orderBy("purchaseDate", descending: true)
            .snapshots(),
        builder: (context, historySnapshot) {
          if (historySnapshot.hasError) {
            return _ErrorView(onRetry: () {});
          }

          if (!historySnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final purchases = historySnapshot.data!.docs
              .map((doc) => doc.data())
              .toList();

          final now = DateTime.now();

          final currentMonth = purchases.where((purchase) {
            final date = _date(purchase["purchaseDate"]);

            return date != null &&
                date.year == now.year &&
                date.month == now.month;
          }).toList();

          final monthTotal = currentMonth.fold<double>(
            0,
            (total, purchase) =>
                total + ((purchase["total"] as num?)?.toDouble() ?? 0),
          );

          final monthlyValues = List<double>.generate(6, (index) {
            final month = DateTime(now.year, now.month - (5 - index));

            return purchases
                .where((purchase) {
                  final date = _date(purchase["purchaseDate"]);

                  return date != null &&
                      date.year == month.year &&
                      date.month == month.month;
                })
                .fold<double>(
                  0,
                  (total, purchase) =>
                      total + ((purchase["total"] as num?)?.toDouble() ?? 0),
                );
          });

          final categoryTotals = <String, double>{};

          for (final purchase in currentMonth) {
            final items = purchase["items"] as List<dynamic>? ?? [];

            for (final raw in items) {
              if (raw is! Map) continue;

              final item = Map<String, dynamic>.from(raw);
              final category = item["category"]?.toString() ?? "Outros";

              categoryTotals[category] =
                  (categoryTotals[category] ?? 0) +
                  ((item["subtotal"] as num?)?.toDouble() ?? 0);
            }
          }

          final sortedCategories = categoryTotals.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: userRef.snapshots(),
            builder: (context, userSnapshot) {
              final budget =
                  (userSnapshot.data?.data()?["monthlyBudget"] as num?)
                      ?.toDouble();

              final remaining = budget == null ? null : budget - monthTotal;

              final usage = budget == null || budget <= 0
                  ? 0.0
                  : (monthTotal / budget).clamp(0.0, 1.0).toDouble();

              return LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 900;

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                    children: [
                      Text(
                        "Resumo das suas compras",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      _MonthExpenseCard(total: monthTotal, currency: _currency),
                      const SizedBox(height: 14),
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _BudgetCard(
                                budget: budget,
                                spent: monthTotal,
                                remaining: remaining,
                                usage: usage,
                                currency: _currency,
                                onEdit: () =>
                                    _editBudget(context, userRef, budget),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _MonthlyChart(
                                values: monthlyValues,
                                currency: _currency,
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _BudgetCard(
                          budget: budget,
                          spent: monthTotal,
                          remaining: remaining,
                          usage: usage,
                          currency: _currency,
                          onEdit: () => _editBudget(context, userRef, budget),
                        ),
                        const SizedBox(height: 14),
                        _MonthlyChart(
                          values: monthlyValues,
                          currency: _currency,
                        ),
                      ],
                      const SizedBox(height: 14),
                      _CategoryCard(
                        entries: sortedCategories,
                        currency: _currency,
                      ),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Últimas compras",
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            "${purchases.length} no histórico",
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (purchases.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(
                              child: Text(
                                "Suas compras finalizadas aparecerão aqui.",
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        )
                      else
                        ...historySnapshot.data!.docs.take(5).map((doc) {
                          final purchase = doc.data();
                          final date = _date(purchase["purchaseDate"]);
                          final market =
                              purchase["supermarket"]?.toString() ?? "";

                          return Card(
                            child: ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.shopping_bag_outlined),
                              ),
                              title: Text(
                                purchase["name"]?.toString() ?? "Compra",
                              ),
                              subtitle: Text(
                                [
                                  if (date != null)
                                    DateFormat(
                                      "dd/MM/yyyy",
                                      "pt_BR",
                                    ).format(date),
                                  if (market.isNotEmpty) market,
                                ].join(" • "),
                              ),
                              trailing: Text(
                                _currency(
                                  (purchase["total"] as num?)?.toDouble() ?? 0,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PurchaseDetailsPage(purchase: purchase),
                                ),
                              ),
                            ),
                          );
                        }),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _editBudget(
    BuildContext context,
    DocumentReference<Map<String, dynamic>> userRef,
    double? current,
  ) async {
    final controller = TextEditingController(
      text: current == null
          ? ""
          : current.toStringAsFixed(2).replaceAll(".", ","),
    );

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Orçamento mensal"),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: "Limite em reais",
            prefixText: "R\$ ",
          ),
        ),
        actions: [
          if (current != null)
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, "remove"),
              child: const Text("Remover"),
            ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancelar"),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text("Salvar"),
          ),
        ],
      ),
    );

    controller.dispose();

    if (result == null) return;

    if (result == "remove") {
      await userRef.set({
        "monthlyBudget": FieldValue.delete(),
      }, SetOptions(merge: true));
      return;
    }

    final value = double.tryParse(
      result.replaceAll(".", "").replaceAll(",", "."),
    );

    if (value == null || value <= 0) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Informe um orçamento maior que zero.")),
      );

      return;
    }

    await userRef.set({"monthlyBudget": value}, SetOptions(merge: true));
  }
}

class _MonthExpenseCard extends StatelessWidget {
  final double total;
  final String Function(num) currency;

  const _MonthExpenseCard({required this.total, required this.currency});

  @override
  Widget build(BuildContext context) => Card(
    color: AppColors.primary,
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Gastos deste mês",
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            currency(total),
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            "Considera apenas compras finalizadas.",
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    ),
  );
}

class _BudgetCard extends StatelessWidget {
  final double? budget;
  final double spent;
  final double? remaining;
  final double usage;
  final String Function(num) currency;
  final VoidCallback onEdit;

  const _BudgetCard({
    required this.budget,
    required this.spent,
    required this.remaining,
    required this.usage,
    required this.currency,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  "Orçamento mensal",
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
                tooltip: "Definir orçamento",
              ),
            ],
          ),
          if (budget == null) ...[
            const Text("Nenhum limite definido."),
            TextButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.add),
              label: const Text("Definir orçamento"),
            ),
          ] else ...[
            Text("${currency(spent)} gastos de ${currency(budget!)}"),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: usage,
              minHeight: 9,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 8),
            Text(
              remaining! < 0
                  ? "Limite ultrapassado em ${currency(-remaining!)}"
                  : remaining == 0
                  ? "Limite mensal atingido."
                  : "Saldo: ${currency(remaining!)}",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: remaining! <= 0
                    ? Theme.of(context).colorScheme.error
                    : null,
              ),
            ),
            Text(
              "${(spent / budget! * 100).toStringAsFixed(1).replaceAll(".", ",")}% utilizado",
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    ),
  );
}

class _MonthlyChart extends StatelessWidget {
  final List<double> values;
  final String Function(num) currency;

  const _MonthlyChart({required this.values, required this.currency});

  @override
  Widget build(BuildContext context) {
    const months = [
      "Jan",
      "Fev",
      "Mar",
      "Abr",
      "Mai",
      "Jun",
      "Jul",
      "Ago",
      "Set",
      "Out",
      "Nov",
      "Dez",
    ];

    final now = DateTime.now();

    final maxValue = values.fold<double>(
      0,
      (largest, value) => largest > value ? largest : value,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Gastos nos últimos 6 meses",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(6, (index) {
                  final month = DateTime(now.year, now.month - 5 + index);

                  final value = values[index];

                  final height = maxValue == 0
                      ? 4.0
                      : (value / maxValue * 85).clamp(4.0, 85.0).toDouble();

                  final formattedValue = value == 0
                      ? "—"
                      : currency(value).replaceAll("R\$", "").trim();

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 22,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                formattedValue,
                                maxLines: 1,
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: height,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            months[month.month - 1],
                            maxLines: 1,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final List<MapEntry<String, double>> entries;
  final String Function(num) currency;

  const _CategoryCard({required this.entries, required this.currency});

  @override
  Widget build(BuildContext context) {
    final total = entries.fold<double>(
      0,
      (accumulated, entry) => accumulated + entry.value,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Gastos por categoria",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 14),
            if (entries.isEmpty)
              const Text("Ainda não há gastos por categoria neste mês.")
            else
              ...entries.map((entry) {
                final portion = total == 0 ? 0.0 : entry.value / total;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(entry.key)),
                          Text(
                            currency(entry.value),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      LinearProgressIndicator(
                        value: portion,
                        minHeight: 7,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text("Não foi possível carregar o Dashboard."),
        TextButton(onPressed: onRetry, child: const Text("Tentar novamente")),
      ],
    ),
  );
}
