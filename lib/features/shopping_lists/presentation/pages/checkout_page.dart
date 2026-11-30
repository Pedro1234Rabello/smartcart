import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";

import "../../../../app/theme/app_colors.dart";
import "../../shopping_item.dart";
import "../../domain/entities/shopping_list.dart";

class CheckoutPage extends StatefulWidget {
  final ShoppingList shoppingList;

  const CheckoutPage({super.key, required this.shoppingList});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool _isFinalizing = false;

  List<ShoppingItem> get _purchasedItems {
    return widget.shoppingList.items.where((item) => item.isPurchased).toList();
  }

  double get _total {
    return _purchasedItems.fold(0, (total, item) => total + item.subtotal);
  }

  String _formatCurrency(double value) {
    return "R\$ ${value.toStringAsFixed(2).replaceAll(".", ",")}";
  }

  String? _validatePurchase() {
    if (_purchasedItems.isEmpty) {
      return "Marque pelo menos um produto como comprado.";
    }

    for (final item in _purchasedItems) {
      if (item.quantity <= 0) {
        return "A quantidade de ${item.name} precisa ser maior que zero.";
      }

      if (item.unit.trim().isEmpty) {
        return "Informe a unidade do produto ${item.name}.";
      }

      if (item.unitPrice < 0) {
        return "O preço de ${item.name} não pode ser negativo.";
      }
    }

    return null;
  }

  Future<void> _finalizePurchase() async {
    if (_isFinalizing) return;

    final validationError = _validatePurchase();

    if (validationError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(validationError)));
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Finalizar compra"),
          content: Text(
            "Deseja finalizar esta compra?\n\n"
            "Total: ${_formatCurrency(_total)}\n"
            "Produtos: ${_purchasedItems.length}\n\n"
            "A lista será movida para o histórico.",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text("Cancelar"),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text("Finalizar"),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isFinalizing = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception("Você precisa estar autenticado.");
      }

      final firestore = FirebaseFirestore.instance;

      final listReference = firestore
          .collection("users")
          .doc(user.uid)
          .collection("shopping_lists")
          .doc(widget.shoppingList.id);

      final historyReference = firestore
          .collection("users")
          .doc(user.uid)
          .collection("purchase_history")
          .doc();

      final purchaseItems = _purchasedItems.map((item) {
        return {
          "id": item.id,
          "name": item.name,
          "quantity": item.quantity,
          "unit": item.unit,
          "unitPrice": item.unitPrice,
          "category": item.category,
          "subtotal": item.subtotal,
        };
      }).toList();

      final batch = firestore.batch();

      batch.set(historyReference, {
        "originalListId": widget.shoppingList.id,
        "name": widget.shoppingList.name,
        "supermarket": widget.shoppingList.supermarket,
        "purchaseDate": FieldValue.serverTimestamp(),
        "total": _total,
        "items": purchaseItems,
      });

      batch.delete(listReference);

      await batch.commit();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Compra finalizada com sucesso!"),
          backgroundColor: AppColors.primary,
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Não foi possível finalizar a compra: $error"),
          backgroundColor: AppColors.error,
        ),
      );

      setState(() {
        _isFinalizing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _purchasedItems;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Finalizar compra"),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.shopping_bag_outlined,
                          color: AppColors.primary,
                          size: 32,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.shoppingList.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        if (widget.shoppingList.supermarket.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            widget.shoppingList.supermarket,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    "Produtos comprados",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark,
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          "Nenhum produto foi marcado como comprado.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    )
                  else
                    ...items.map((item) => _buildProductCard(item)),

                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        _buildSummaryRow(
                          "Produtos comprados",
                          items.length.toString(),
                        ),
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Total da compra",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            Text(
                              _formatCurrency(_total),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    "Somente os produtos marcados como comprados "
                    "serão registrados no histórico. Os demais "
                    "produtos não serão mantidos na lista ativa.",
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: _isFinalizing ? null : _finalizePurchase,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.primary.withValues(
                      alpha: 0.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: _isFinalizing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Text(
                    _isFinalizing ? "Finalizando..." : "Confirmar compra",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(ShoppingItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${item.quantity} ${item.unit} × "
                  "${_formatCurrency(item.unitPrice)}",
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _formatCurrency(item.subtotal),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primaryDark,
          ),
        ),
      ],
    );
  }
}
