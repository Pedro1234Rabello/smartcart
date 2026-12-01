import "package:flutter/material.dart";

import "../../../../app/theme/app_colors.dart";
import "../../domain/entities/shopping_list.dart";

class ShoppingTotals extends StatelessWidget {
  final ShoppingList shoppingList;

  const ShoppingTotals({super.key, required this.shoppingList});

  String _currency(double value) {
    return "R\$ ${value.toStringAsFixed(2).replaceAll(".", ",")}";
  }

  @override
  Widget build(BuildContext context) {
    final list = shoppingList;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Resumo da compra",
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 18),

          _summaryRow("Total estimado", _currency(list.estimatedTotal)),

          const SizedBox(height: 8),

          if (list.hasPartialEstimatedTotal)
            _partialMessage(
              "${list.itemsWithoutPriceCount} produto(s) sem preço. "
              "Total estimado parcial.",
            ),

          const SizedBox(height: 12),

          _summaryRow(
            "Total comprado",
            _currency(list.purchasedTotal),
            highlight: true,
          ),

          const SizedBox(height: 8),

          if (list.hasPartialPurchasedTotal)
            _partialMessage(
              "${list.purchasedItemsWithoutPriceCount} produto(s) "
              "comprado(s) sem preço.",
            ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Progresso",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                "${(list.progress * 100).toStringAsFixed(0)}%",
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: list.progress.clamp(0.0, 1.0).toDouble(),
              minHeight: 9,
              backgroundColor: Colors.white,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            "${list.purchasedItemsCount} de "
            "${list.items.length} itens comprados",
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: highlight ? AppColors.primaryDark : AppColors.textPrimary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: highlight ? AppColors.primary : AppColors.primaryDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _partialMessage(String message) {
    return Text(
      message,
      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
    );
  }
}
