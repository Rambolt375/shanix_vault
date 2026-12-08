import 'package:flutter/material.dart';
import 'package:shanix_vault/services/database_service.dart';

class Wishlist extends StatefulWidget {
  const new({super.key});

  @override
  State<Wishlist> createState() => _WishlistState();
}

class _WishlistState extends State<Wishlist> {
  final DatabaseService _databaseService = DatabaseService.instance;

  String? _transaction;
  String? _type;
  String? _category;
  int? _amount;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        title: Text(
          'Wishlist',
          style: TextStyle(color: Theme.of(context).colorScheme.secondary),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.secondary,
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: Text('Add Transaction'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextField(
                    onChanged: (value) {
                      setState(() {
                        _transaction = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Transaction',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 10),
                  DropdownButtonFormField(
                    initialValue: _type = null,
                    decoration: const InputDecoration(
                      hintText: 'Type',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'income', child: Text('Income')),
                      DropdownMenuItem(
                        value: 'expense',
                        child: Text('Expense'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _type = value;
                      });
                    },
                  ),
                  SizedBox(height: 10),
                  TextField(
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      setState(() {
                        _amount = int.tryParse(value);
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Amount',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  MaterialButton(
                    onPressed: () async {
                      if (_transaction == null ||
                          _type == null ||
                          _category == null ||
                          _amount == null) {
                        return;
                      }
                      await _databaseService.addTransaction(
                        _transaction!,
                        _type!,
                        _category!,
                        _amount!,
                      );
                      setState(() {
                        _transaction == null;
                        _type == null;
                        _amount == null;
                      });
                      if (context.mounted) Navigator.pop(context);
                    },
                    color: Theme.of(context).colorScheme.primary,
                    child: Text(
                      'Save',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        child: Icon(Icons.add, color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}
