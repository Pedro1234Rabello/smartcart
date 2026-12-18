import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";

import "../../../../app/theme/app_colors.dart";
import "../../shopping_item.dart";
import "../../domain/entities/shopping_list.dart";
import "../widgets/checkout_widget.dart";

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

  List<ShoppingItem> get _purchasedItems =>
      widget.shoppingList.items.where((item) => item.isPurchased).toList();

  List<ShoppingItem> get _pendingItems =>
      widget.shoppingList.items.where((item) => !item.isPurchased).toList();

  double get _total =>
      _purchasedItems.fold(0, (total, item) => total + (item.subtotal ?? 0));

  String _formatCurrency(double value) {
    return "R\$ ${value.toStringAsFixed(2).replaceAll(".", ",")}";
  }

  // VALIDAÇÃO DA COMPRA

  String? _validatePurchase() {
    if (_purchasedItems.isEmpty) {
      return "Marque pelo menos um produto como comprado.";
    }

    for (final item in _purchasedItems) {
      if (item.quantity <= 0) {
        return "A quantidade de ${item.name} precisa ser maior que zero.";
      }
      if (["un", "pacote", "caixa"].contains(item.unit) &&
          item.quantity != item.quantity.truncateToDouble()) {
        return "A quantidade de ${item.name} deve ser inteira para ${item.unit}.";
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

  // CONFIRMAÇÃO DA COMPRA

  Future<bool> _showConfirmation() async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: const Row(
                children: [
                  Icon(Icons.receipt_long_outlined, color: AppColors.primary),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Finalizar compra",
                      style: TextStyle(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Confira os dados antes de registrar sua compra.",
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 22),

                  CheckoutSummaryRow(
                    label: "Produtos comprados",
                    value: _purchasedItems.length.toString(),
                  ),

                  const SizedBox(height: 12),

                  CheckoutSummaryRow(
                    label: "Produtos pendentes",
                    value: _pendingItems.length.toString(),
                  ),

                  const Divider(height: 28),

                  CheckoutSummaryRow(
                    label: "Total real",
                    value: _formatCurrency(_total),
                    highlight: true,
                  ),

                  if (_pendingItems.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    const CheckoutNotice(
                      icon: Icons.info_outline,
                      message: "Os produtos pendentes não serão registrados no histórico.",
                    ),
                  ],
                ],
              ),
              actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text("Voltar"),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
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

  // FINALIZAÇÃO E GRAVAÇÃO NO FIRESTORE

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
          "productId": item.productId,
          "brand": item.brand,
          "imageUrl": item.imageUrl,
          "name": item.name,
          "quantity": item.quantity,
          "unit": item.unit,
          "unitPrice": item.unitPrice!,
          "category": item.category,
          "subtotal": item.subtotal!,
          "isPurchased": true,
        };
      }).toList();

      final total = _total;
      final itemsCount = _purchasedItems.length;

      await firestore.runTransaction((transaction) async {
        final listSnapshot = await transaction.get(listReference);

        if (!listSnapshot.exists) {
          throw Exception("Esta lista já foi finalizada ou não existe mais.");
        }

        final linkedItems = _purchasedItems
            .where((item) => item.productId != null)
            .toList();
        final productReferences = linkedItems
            .map((item) => userReference.collection("products").doc(item.productId))
            .toList();
        final productSnapshots = <DocumentSnapshot<Map<String, dynamic>>>[];
        for (final reference in productReferences) {
          productSnapshots.add(await transaction.get(reference));
        }

        transaction.set(historyReference, {
          "originalListId": widget.shoppingList.id,
          "name": widget.shoppingList.name,
          "supermarket": _supermarketController.text.trim(),
          "purchaseDate": FieldValue.serverTimestamp(),
          "total": total,
          "items": purchaseItems,
          "itemsCount": itemsCount,
        });

        for (var index = 0; index < linkedItems.length; index++) {
          final item = linkedItems[index];
          if (productSnapshots[index].exists) {
            transaction.update(productReferences[index], {
              "lastPaidPrice": item.unitPrice,
              "lastPaidUnit": item.unit,
              "lastPaidAt": FieldValue.serverTimestamp(),
              "updatedAt": FieldValue.serverTimestamp(),
            });
          }
        }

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

  // CONSTRUÇÃO DA TELA

  @override
  Widget build(BuildContext context) {
    final items = _purchasedItems;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "Finalizar compra",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primaryDark,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  CheckoutHeader(
                    listName: widget.shoppingList.name,
                    itemCount: items.length,
                  ),

                  const SizedBox(height: 26),

                  const CheckoutSectionTitle(
                    title: "Local da compra",
                    icon: Icons.store_outlined,
                  ),

                  const SizedBox(height: 12),

                  CheckoutSupermarketField(controller: _supermarketController),

                  const SizedBox(height: 28),

                  CheckoutSectionTitle(
                    title: "Produtos comprados",
                    icon: Icons.shopping_basket_outlined,
                    trailing: "${items.length} itens",
                  ),

                  const SizedBox(height: 14),

                  if (items.isEmpty)
                    const CheckoutEmptyState()
                  else
                    ...items.map(
                      (item) => CheckoutProductCard(
                        item: item,
                        formatCurrency: _formatCurrency,
                      ),
                    ),

                  if (_pendingItems.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    CheckoutNotice(
                      icon: Icons.info_outline,
                      message:
                          "${_pendingItems.length} produtos pendentes não entrarão no histórico.",
                    ),
                  ],

                  const SizedBox(height: 28),

                  CheckoutTotalCard(
                    purchasedCount: items.length,
                    pendingCount: _pendingItems.length,
                    total: _formatCurrency(_total),
                  ),
                ],
              ),
            ),

            CheckoutBottomButton(
              isFinalizing: _isFinalizing,
              onPressed: _finalizePurchase,
            ),
          ],
        ),
      ),
    );
  }
}
