import 'package:flutter/material.dart';
import '../screens/products/ui_product.dart';

class ProductTile extends StatelessWidget {
  final UiProduct product;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ProductTile({
    super.key,
    required this.product,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  bool get isLowStock => product.quantity < product.minQuantity;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${product.reference} • ${product.category}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLowStock)
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child: Icon(Icons.warning_amber_rounded),
              ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Stock: ${product.quantity}'),
                Text('Min: ${product.minQuantity}', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'edit') onEdit();
                if (v == 'delete') onDelete();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Modifier')),
                PopupMenuItem(value: 'delete', child: Text('Supprimer')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
