import 'package:flutter/material.dart';
import 'ui_product.dart';

class ProductFormPage extends StatefulWidget {
  final UiProduct? existing;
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

  int _parseInt(String v) => int.tryParse(v.trim()) ?? 0;
  double _parseDouble(String v) => double.tryParse(v.trim()) ?? 0;

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final created = UiProduct(
      id: widget.existing?.id ?? DateTime.now().millisecondsSinceEpoch,
      name: _name.text.trim(),
      reference: _ref.text.trim(),
      category: _cat.text.trim(),
      quantity: _parseInt(_qty.text),
      minQuantity: _parseInt(_min.text),
      price: _parseDouble(_price.text),
    );

    Navigator.of(context).pop(created);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Modifier produit' : 'Ajouter produit')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Nom', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nom obligatoire' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ref,
                decoration: const InputDecoration(labelText: 'Référence', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Référence obligatoire' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cat,
                decoration: const InputDecoration(labelText: 'Catégorie', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Catégorie obligatoire' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _qty,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Quantité', border: OutlineInputBorder()),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        if (n == null) return 'Nombre invalide';
                        if (n < 0) return 'Doit être ≥ 0';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _min,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Stock minimum', border: OutlineInputBorder()),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').trim());
                        if (n == null) return 'Nombre invalide';
                        if (n < 0) return 'Doit être ≥ 0';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Prix', border: OutlineInputBorder()),
                validator: (v) {
                  final n = double.tryParse((v ?? '').trim());
                  if (n == null) return 'Nombre invalide';
                  if (n < 0) return 'Doit être ≥ 0';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: Text(isEdit ? 'Mettre à jour' : 'Enregistrer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
