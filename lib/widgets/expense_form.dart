import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:week9/widgets/ValidateDialog.dart';

import '../../models/expense.dart';

class ExpenseForm extends StatefulWidget {
  const ExpenseForm({super.key});

  @override
  State<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<ExpenseForm> {
  final titleControler = TextEditingController();
  final amountControler = TextEditingController();
  Category _selectedCategory = Category.leisure;
  DateTime _selectedDate = DateTime.now();

  @override
  void dispose() {
    super.dispose();
    titleControler.dispose();
    amountControler.dispose();
  }

  Future<void> _presentDatePicker() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (pickedDate == null) return;

    setState(() {
      _selectedDate = pickedDate;
    });
  }


  void onCreate() {
    final title = titleControler.text.trim();
    final amountText = amountControler.text;

    if (title.isEmpty && amountText.isEmpty) {
      onDisplayDialog("Please enter a title and amount!");
      return;
    }

    if (title.isEmpty) {
      onDisplayDialog("Please enter a title!");
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      onDisplayDialog("Please enter a valid amount!");
      return;
    }

    final newExpense = Expense(
      title: title,
      amount: amount,
      date: _selectedDate,
      category: _selectedCategory,
    );

    Navigator.pop(context, newExpense);
  }


  void onCancel() {
    Navigator.pop(context);
  }

  void onDisplayDialog(String message) {
    print("message $message");
    showDialog(
      context: context, 
      builder: (c) => ValidateDialog(message: message,),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: titleControler,
            decoration: InputDecoration(label: Text("Title")),
            maxLength: 50,
          ),
          SizedBox(height: 20),
          TextField(
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            controller: amountControler,
            decoration: InputDecoration(
              label: Text("Amount"),
              prefix: Text('\$ '),
            ),
            maxLength: 50,
          ),
          DropdownButton<Category>(
            value: _selectedCategory,
            items: Category.values.map((category) {
              return DropdownMenuItem(
                value: category,
                child: Text(
                  category.name.toUpperCase(), // ✅ uppercase
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _selectedCategory = value;
              });
            },
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Selected date: ${_selectedDate.toLocal().toString().split(' ')[0]}',
                ),
              ),
              IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: _presentDatePicker,
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(onPressed: onCancel, child: Text("Cancel")),
              SizedBox(width: 16,),
              ElevatedButton(onPressed: onCreate, child: Text("Create")),
            ],
          ),
        ],
      ),
    );
  }
}
