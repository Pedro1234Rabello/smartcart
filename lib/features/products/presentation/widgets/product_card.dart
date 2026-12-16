import "package:flutter/material.dart";

import "../../../../app/theme/app_colors.dart";
import "../../domain/entities/product.dart";

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final VoidCallback? onDelete;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onFavorite,
    this.onDelete,
  });

  String _formatPrice(double price) {
    return "R\$ ${price.toStringAsFixed(2).replaceAll(".", ",")}";
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _buildImage(),
              const SizedBox(width: 13),

              Expanded(child: _buildInformation()),

              const SizedBox(width: 4),

              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: onFavorite,
                    tooltip: product.isFavorite
                        ? "Remover dos favoritos"
                        : "Adicionar aos favoritos",
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      product.isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: product.isFavorite
                          ? AppColors.error
                          : AppColors.textSecondary,
                    ),
                  ),

                  if (onDelete != null)
                    IconButton(
                      onPressed: onDelete,
                      tooltip: "Excluir produto",
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(13),
      ),
      child: product.imageUrl != null && product.imageUrl!.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Image.network(
                product.imageUrl!,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) {
                  return _imagePlaceholder();
                },
              ),
            )
          : _imagePlaceholder(),
    );
  }

  Widget _imagePlaceholder() {
    return const Center(
      child: Icon(
        Icons.shopping_basket_outlined,
        size: 34,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildInformation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          product.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.darkBackground,
          ),
        ),

        if (product.brand != null && product.brand!.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text(
            product.brand!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],

        const SizedBox(height: 5),

        Text(
          "${product.category} • ${product.defaultUnit}",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),

        const SizedBox(height: 7),

        if (product.lastPaidPrice != null)
          Text(
            "Último preço: ${_formatPrice(product.lastPaidPrice!)}",
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          )
        else
          const Text(
            "Sem histórico de preço",
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
      ],
    );
  }
}
