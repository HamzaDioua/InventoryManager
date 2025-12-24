import 'package:flutter/material.dart';
import '../../models/product.dart';

class ProductFormPage extends StatefulWidget {
  final Product? existing;
  const ProductFormPage({super.key, this.existing});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _ref;
  late final TextEditingController _cat;
  late final TextEditingController _qty;
  late final TextEditingController _min;
  late final TextEditingController _price;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _name = TextEditingController(text: p?.name ?? '');
    _ref = TextEditingController(text: p?.reference ?? '');
    _cat = TextEditingController(text: p?.category ?? '');
    _qty = TextEditingController(text: (p?.quantity ?? 0).toString());
    _min = TextEditingController(text: (p?.minQuantity ?? 0).toString());
    _price = TextEditingController(text: (p?.price ?? 0).toString());
  }

  @override
  void dispose() {
    _name.dispose();
    _ref.dispose();
    _cat.dispose();
    _qty.dispose();
    _min.dispose();
    _price.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final name = _name.text.trim();
    final reference = _ref.text.trim();
    final category = _cat.text.trim().isEmpty ? 'Other' : _cat.text.trim();

    final quantity = int.tryParse(_qty.text.trim()) ?? 0;
    final minQty = int.tryParse(_min.text.trim()) ?? 0;

    final price = double.tryParse(_price.text.trim().replaceAll(',', '.')) ?? 0.0;

    final old = widget.existing;

    final product = Product(
      id: old?.id,
      name: name,
      reference: reference,
      category: category,
      quantity: quantity,
      minQuantity: minQty,
      price: price,
      imagePath: old?.imagePath ?? '',
      // offline : au début on peut mettre qrData = reference
      qrData: (old?.qrData.isNotEmpty == true) ? old!.qrData : reference,
    );

    Navigator.pop(context, product);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier produit' : 'Ajouter produit'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Nom'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nom requis' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _ref,
                decoration: const InputDecoration(labelText: 'Référence'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Référence requise' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _cat,
                decoration: const InputDecoration(labelText: 'Catégorie'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _qty,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Quantité'),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        if (n == null || n < 0) return 'Quantité invalide';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _min,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Min'),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        if (n == null || n < 0) return 'Min invalide';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _price,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Prix'),
                validator: (v) {
                  final n = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
                  if (n == null || n < 0) return 'Prix invalide';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check),
                label: Text(isEdit ? 'Enregistrer' : 'Ajouter'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
