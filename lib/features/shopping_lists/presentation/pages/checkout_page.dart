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

  late final TextEditingController _supermarketController;

  @override
  void initState() {
    super.initState();

    _supermarketController = TextEditingController(
      text: widget.shoppingList.supermarket,
    );
  }

  @override
  void dispose() {
    _supermarketController.dispose();
    super.dispose();
  }

  List<ShoppingItem> get _purchasedItems {
    return widget.shoppingList.items.where((item) => item.isPurchased).toList();
  }

  List<ShoppingItem> get _pendingItems {
    return widget.shoppingList.items
        .where((item) => !item.isPurchased)
        .toList();
  }

  double get _total {
    return _purchasedItems.fold(
      0,
      (total, item) => total + (item.subtotal ?? 0),
    );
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

      if (item.unitPrice == null) {
        return "Informe o preço de ${item.name} antes de finalizar.";
      }

      if (item.unitPrice! < 0) {
        return "O preço de ${item.name} não pode ser negativo.";
      }
    }

    return null;
  }

  Future<bool> _showConfirmation() async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text("Finalizar compra"),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Confira os dados antes de finalizar."),
                    const SizedBox(height: 18),
                    _buildSummaryRow(
                      "Produtos comprados",
                      _purchasedItems.length.toString(),
                    ),
                    const SizedBox(height: 10),
                    _buildSummaryRow(
                      "Produtos pendentes",
                      _pendingItems.length.toString(),
                    ),
                    const Divider(height: 24),
                    _buildSummaryRow(
                      "Total real",
                      _formatCurrency(_total),
                      highlight: true,
                    ),
                    if (_pendingItems.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          "Atenção: os produtos pendentes não "
                          "serão registrados no histórico nem "
                          "contabilizados nos gastos.",
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    const Text(
                      "Deseja confirmar a finalização?",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text("Voltar"),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text("Confirmar"),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  Future<void> _finalizePurchase() async {
    if (_isFinalizing) return;

    final validationError = _validatePurchase();

    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(validationError),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final confirmed = await _showConfirmation();

    if (!confirmed || !mounted) return;

    setState(() {
      _isFinalizing = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception("Você precisa estar autenticado.");
      }

      final firestore = FirebaseFirestore.instance;

      final userReference = firestore.collection("users").doc(user.uid);

      final listReference = userReference
          .collection("shopping_lists")
          .doc(widget.shoppingList.id);

      final historyReference = userReference
          .collection("purchase_history")
          .doc();

      final purchaseItems = _purchasedItems.map((item) {
        return {
          "id": item.id,
          "name": item.name,
          "quantity": item.quantity,
          "unit": item.unit,
          "unitPrice": item.unitPrice!,
          "category": item.category,
          "subtotal": item.subtotal!,
          "isPurchased": true,
        };
      }).toList();

      await firestore.runTransaction((transaction) async {
        final listSnapshot = await transaction.get(listReference);

        if (!listSnapshot.exists) {
          throw Exception("Esta lista já foi finalizada ou não existe mais.");
        }

        transaction.set(historyReference, {
          "originalListId": widget.shoppingList.id,
          "name": widget.shoppingList.name,
          "supermarket": _supermarketController.text.trim(),
          "purchaseDate": FieldValue.serverTimestamp(),
          "total": _total,
          "items": purchaseItems,
          "itemsCount": _purchasedItems.length,
        });

        transaction.delete(listReference);
      });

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
                        const SizedBox(height: 14),
                        Text(
                          widget.shoppingList.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "${items.length} produtos comprados",
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    "Supermercado",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _supermarketController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      hintText: "Nome do supermercado (opcional)",
                      prefixIcon: const Icon(Icons.store_outlined),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Produtos comprados",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      Text(
                        "${items.length} itens",
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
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
                    ...items.map(_buildProductCard),
                  if (_pendingItems.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "${_pendingItems.length} produtos pendentes "
                              "não entrarão no histórico.",
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
                        _buildSummaryRow(
                          "Produtos pendentes",
                          _pendingItems.length.toString(),
                        ),
                        const Divider(height: 28),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Total real",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            Text(
                              _formatCurrency(_total),
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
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
    final price = item.unitPrice;
    final subtotal = item.subtotal;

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
                const SizedBox(height: 5),
                Text(
                  price == null
                      ? "${item.quantity} ${item.unit} • Preço não informado"
                      : "${item.quantity} ${item.unit} × "
                            "${_formatCurrency(price)}",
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
            subtotal == null ? "—" : _formatCurrency(subtotal),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool highlight = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: highlight ? AppColors.primaryDark : AppColors.textSecondary,
            fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: highlight ? AppColors.primary : AppColors.primaryDark,
          ),
        ),
      ],
    );
  }
}
