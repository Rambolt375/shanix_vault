import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shanix_vault/models/transaction.dart';
import 'package:shanix_vault/pages/setting.dart';
import 'package:shanix_vault/services/database_service.dart';
import 'package:intl/intl.dart';

class Home extends StatefulWidget {
  const new({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final DatabaseService _databaseService = DatabaseService.instance;

  String? _transaction;
  String? _type;
  String? _category;
  int? _amount;

  String _formatRp(int value) {
    final intVal = value.round();
    final str = intVal.abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write('.');
      buffer.write(str[i]);
    }
    return '${intVal < 0 ? '-' : ''}Rp ${buffer.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        leadingWidth: 40,
        leading: GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: Text('You sure wanna quit app?'),
                content: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    MaterialButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text('Cancel'),
                    ),
                    MaterialButton(
                      onPressed: () {
                        SystemNavigator.pop();
                      },
                      color: Theme.of(context).colorScheme.primary,
                      child: Text('Exit App'),
                    ),
                  ],
                ),
              ),
            );
          },
          child: Icon(
            Icons.arrow_back_ios,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
        title: Text(
          'Shanix Vault',
          style: TextStyle(color: Theme.of(context).colorScheme.secondary),
        ),
        actions: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => Setting()),
              ).then((_) => setState(() {}));
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: Icon(
                Icons.settings,
                size: 30,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FutureBuilder(
              future: _databaseService.getMasterBalance(),
              builder: (context, snapshot) {
                final balance = snapshot.data;
                return InkWell(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text('Current Balance'),
                          SizedBox(height: 5),
                          Text(
                            _formatRp(balance ?? 0),
                            style: TextStyle(fontSize: 46),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            SizedBox(height: 16),
            Expanded(
              child: FutureBuilder(
                future: _databaseService.fetchTransaction(),
                builder: (context, snapshot) {
                  return ListView.builder(
                    itemCount: snapshot.data?.length ?? 0,
                    itemBuilder: (context, index) {
                      TransactionModel transaction = snapshot.data![index];
                      return Dismissible(
                        key: ValueKey(transaction.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (direction) async {
                          await _databaseService.delTransaction(
                            transaction.id,
                            transaction.type,
                            transaction.amount,
                          );
                          setState(() {});
                        },
                        child: InkWell(
                          onTap: () {},
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                width: 1,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Theme.of(context)
                                        .primaryColor,
                                    child: Text(transaction.id.toString()),
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          transaction.title,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          DateFormat('dd MMM yyyy, HH:mm')
                                              .format(transaction.createdAt),
                                          style: TextStyle(fontSize: 10),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    transaction.type == 'income'
                                        ? '+ ${_formatRp(transaction.amount)}'
                                        : '- ${_formatRp(transaction.amount)}',
                                    style: TextStyle(
                                      color: transaction.type == 'income'
                                          ? Colors.green
                                          : Colors.red,
                                      fontSize: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.primary,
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
                  DropdownButtonFormField(
                    initialValue: _category = null,
                    decoration: const InputDecoration(
                      hintText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'transport',
                        child: Text('Transport'),
                      ),
                      DropdownMenuItem(value: 'food', child: Text('Food')),
                      DropdownMenuItem(
                        value: 'school',
                        child: Text('School Stuff'),
                      ),
                      DropdownMenuItem(value: 'hobby', child: Text('Hobby')),
                      DropdownMenuItem(
                        value: 'expense',
                        child: Text('Other Expense'),
                      ),
                      DropdownMenuItem(value: 'income', child: Text('Income')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _category = value;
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
        child: Icon(Icons.add, color: Theme.of(context).colorScheme.secondary),
      ),
    );
  }
}
