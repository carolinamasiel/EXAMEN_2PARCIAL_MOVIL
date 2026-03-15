import 'package:flutter/material.dart';
import '../models/brand.dart';
import '../services/firestore_service.dart';

class BrandsScreen extends StatefulWidget {
  const BrandsScreen({super.key});

  @override
  State<BrandsScreen> createState() => _BrandsScreenState();
}

class _BrandsScreenState extends State<BrandsScreen> {
  final FirestoreService service = FirestoreService();

  void showBrandDialog({Brand? brand}) {
    final codeController = TextEditingController(text: brand?.code ?? '');
    final nameController = TextEditingController(text: brand?.name ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(brand == null ? 'Agregar Marca' : 'Editar Marca'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: codeController,
                decoration: const InputDecoration(labelText: 'Código'),
                validator: (value) => value == null || value.isEmpty ? 'Ingrese código' : null,
                enabled: brand == null,
              ),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (value) => value == null || value.isEmpty ? 'Ingrese nombre' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;

              final newBrand = Brand(
                id: brand?.id ?? codeController.text.trim(),
                code: codeController.text.trim(),
                name: nameController.text.trim(),
              );

              if (brand == null) {
                await service.addBrand(newBrand);
              } else {
                await service.updateBrand(newBrand);
              }

              if (mounted) Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> deleteBrand(String id) async {
    await service.deleteBrand(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Marcas'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showBrandDialog(),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Brand>>(
        stream: service.getBrands(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final brands = snapshot.data!;

          if (brands.isEmpty) {
            return const Center(child: Text('No hay marcas registradas'));
          }

          return ListView.builder(
            itemCount: brands.length,
            itemBuilder: (context, index) {
              final brand = brands[index];

              return Card(
  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  child: ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    title: Text(
      brand.name,
      style: const TextStyle(fontWeight: FontWeight.bold),
    ),
    subtitle: Text('Código: ${brand.code}'),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.edit_rounded),
          onPressed: () => showBrandDialog(brand: brand),
        ),
        IconButton(
          icon: const Icon(Icons.delete_rounded),
          onPressed: () => deleteBrand(brand.id),
        ),
      ],
    ),
  ),
);
            },
          );
        },
      ),
    );
  }
}