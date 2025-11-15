// QuickBites - Variant A
import 'package:flutter/material.dart';
import 'dart:math';

void main() => runApp(QuickBitesApp());

enum OrderStatus { Received, Preparing, Ready, Delivered }

class OrderItem {
  final String name;
  int qty;
  OrderItem({required this.name, this.qty = 1});
}

class Order {
  final String id;
  final List<OrderItem> items;
  String note;
  OrderStatus status;
  DateTime createdAt;

  Order({
    required this.id,
    required this.items,
    this.note = '',
    this.status = OrderStatus.Received,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  int get totalItems => items.fold(0, (s, it) => s + it.qty);
}

class QuickBitesApp extends StatefulWidget {
  @override
  State<QuickBitesApp> createState() => _QuickBitesAppState();
}

class _QuickBitesAppState extends State<QuickBitesApp> {
  final List<Order> _orders = [];
  final List<String> _menu = [
    'Margherita Pizza',
    'Pepperoni Pizza',
    'Garlic Bread',
    'Cola',
    'Caesar Salad',
    'Chocolate Cake'
  ];

  String _generateOrderId() {
    final rnd = Random().nextInt(9000) + 1000;
    return 'B${rnd.toString()}'; // different prefix B
  }

  void _addOrder(List<OrderItem> items, String note) {
    final id = _generateOrderId();
    final order = Order(id: id, items: items, note: note);
    setState(() => _orders.insert(0, order));
  }

  Order? _findOrderById(String id) {
    try {
      return _orders.firstWhere((o) => o.id.toLowerCase() == id.toLowerCase());
    } catch (e) {
      return null;
    }
  }

  void _advanceStatus(String id) {
    final order = _findOrderById(id);
    if (order == null) return;
    setState(() {
      if (order.status == OrderStatus.Received) order.status = OrderStatus.Preparing;
      else if (order.status == OrderStatus.Preparing) order.status = OrderStatus.Ready;
      else if (order.status == OrderStatus.Ready) order.status = OrderStatus.Delivered;
    });
  }

  bool _cancelOrder(String id) {
    final order = _findOrderById(id);
    if (order == null) return false;
    if (order.status == OrderStatus.Received) {
      setState(() => _orders.remove(order));
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuickBites',
      theme: ThemeData(primarySwatch: Colors.orange),
      home: HomeScreen(
        orders: _orders,
        menu: _menu,
        addOrder: _addOrder,
        advanceStatus: _advanceStatus,
        findOrder: _findOrderById,
        cancelOrder: _cancelOrder,
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final List<Order> orders;
  final List<String> menu;
  final void Function(List<OrderItem>, String) addOrder;
  final void Function(String) advanceStatus;
  final Order? Function(String) findOrder;
  final bool Function(String) cancelOrder;

  HomeScreen({
    required this.orders,
    required this.menu,
    required this.addOrder,
    required this.advanceStatus,
    required this.findOrder,
    required this.cancelOrder,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('QuickBites — Kitchen Proto'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ModeCard(
              icon: Icons.kitchen,
              title: 'Staff',
              subtitle: 'Fast order entry (pizza-focused)',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StaffScreen(
                      menu: menu,
                      orders: orders,
                      addOrder: addOrder,
                      advanceStatus: advanceStatus,
                      cancelOrder: cancelOrder,
                    ),
                  ),
                );
              },
            ),
            SizedBox(height: 12),
            ModeCard(
              icon: Icons.local_pizza,
              title: 'Customer',
              subtitle: 'Track your pizza order',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CustomerScreen(findOrder: findOrder),
                  ),
                );
              },
            ),
            Spacer(),
            Text(
              'Tip: Create sample pizza orders from Staff, phir Customer side pe ID dal ke check karo.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class ModeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 36),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: Icon(Icons.arrow_forward),
        onTap: onTap,
      ),
    );
  }
}

/// StaffScreen & CustomerScreen same logic as original (only small text tweaks)
class StaffScreen extends StatefulWidget {
  final List<String> menu;
  final List<Order> orders;
  final void Function(List<OrderItem>, String) addOrder;
  final void Function(String) advanceStatus;
  final bool Function(String) cancelOrder;

  StaffScreen({
    required this.menu,
    required this.orders,
    required this.addOrder,
    required this.advanceStatus,
    required this.cancelOrder,
  });

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  List<OrderItem> currentItems = [];
  final TextEditingController noteCtrl = TextEditingController();

  void _addMenuItem(String name) {
    final found = currentItems.indexWhere((it) => it.name == name);
    setState(() {
      if (found >= 0) currentItems[found].qty++;
      else currentItems.add(OrderItem(name: name, qty: 1));
    });
  }

  void _removeItem(OrderItem item) {
    setState(() {
      currentItems.remove(item);
    });
  }

  void _changeQty(OrderItem item, int delta) {
    setState(() {
      final idx = currentItems.indexOf(item);
      if (idx < 0) return;
      final newQty = currentItems[idx].qty + delta;
      if (newQty <= 0) currentItems.removeAt(idx);
      else currentItems[idx].qty = newQty;
    });
  }

  void _confirmOrder() {
    if (currentItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Add at least one item.')));
      return;
    }
    widget.addOrder(currentItems.map((e) => OrderItem(name: e.name, qty: e.qty)).toList(), noteCtrl.text.trim());
    setState(() {
      currentItems.clear();
      noteCtrl.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order created.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Staff — QuickBites Entry'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Align(alignment: Alignment.centerLeft, child: Text('Menu:', style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: widget.menu.map((m) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ElevatedButton(
                      onPressed: () => _addMenuItem(m),
                      child: Text(m),
                    ),
                  );
                }).toList(),
              ),
            ),
            SizedBox(height: 12),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: currentItems.isEmpty
                      ? Center(child: Text('No items added. Tap a menu item to add.'))
                      : ListView(
                    children: currentItems.map((it) {
                      return ListTile(
                        title: Text('${it.name}'),
                        subtitle: Text('Qty: ${it.qty}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(onPressed: () => _changeQty(it, -1), icon: Icon(Icons.remove)),
                            IconButton(onPressed: () => _changeQty(it, 1), icon: Icon(Icons.add)),
                            IconButton(onPressed: () => _removeItem(it), icon: Icon(Icons.delete)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: noteCtrl,
              decoration: InputDecoration(labelText: 'Note (e.g., extra cheese)', border: OutlineInputBorder()),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: ElevatedButton(onPressed: _confirmOrder, child: Text('Create Order'))),
              ],
            ),
            SizedBox(height: 12),
            Align(alignment: Alignment.centerLeft, child: Text('Recent Orders:', style: TextStyle(fontWeight: FontWeight.bold))),
            SizedBox(height: 8),
            Container(
              height: 180,
              child: widget.orders.isEmpty
                  ? Center(child: Text('No orders yet.'))
                  : ListView.builder(
                itemCount: widget.orders.length,
                itemBuilder: (_, i) {
                  final o = widget.orders[i];
                  return Card(
                    child: ListTile(
                      title: Text('${o.id} — ${o.totalItems} items'),
                      subtitle: Text('${o.note.isEmpty ? 'No note' : o.note}\nStatus: ${o.status.name}'),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'advance') widget.advanceStatus(o.id);
                          if (v == 'cancel') {
                            final ok = widget.cancelOrder(o.id);
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Order cancelled' : 'Cannot cancel')));
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(value: 'advance', child: Text('Advance Status')),
                          PopupMenuItem(value: 'cancel', child: Text('Cancel (if Received)')),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomerScreen extends StatefulWidget {
  final Order? Function(String) findOrder;
  CustomerScreen({required this.findOrder});
  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  final TextEditingController idCtrl = TextEditingController();
  Order? _found;
  String _message = '';

  void _checkOrder() {
    final id = idCtrl.text.trim();
    if (id.isEmpty) {
      setState(() => _message = 'Enter an Order ID.');
      return;
    }
    final o = widget.findOrder(id);
    setState(() {
      _found = o;
      _message = o == null ? 'Order not found.' : '';
    });
  }

  Widget _statusSteps(OrderStatus status) {
    final steps = [
      {'label': 'Received', 's': OrderStatus.Received},
      {'label': 'Preparing', 's': OrderStatus.Preparing},
      {'label': 'Ready', 's': OrderStatus.Ready},
      {'label': 'Delivered', 's': OrderStatus.Delivered},
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: steps.map((step) {
        final isActive = step['s'] == status;
        final shown = (step['s'] as OrderStatus).index <= status.index;
        return Column(
          children: [
            CircleAvatar(
              radius: 16,
              child: Text(shown ? '✓' : (isActive ? '•' : '')),
            ),
            SizedBox(height: 6),
            Text(step['label'] as String, style: TextStyle(fontSize: 12)),
          ],
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Customer — Track Order'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: idCtrl,
              decoration: InputDecoration(labelText: 'Order ID (e.g., B1234)', border: OutlineInputBorder()),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: ElevatedButton(onPressed: _checkOrder, child: Text('Check'))),
              ],
            ),
            SizedBox(height: 12),
            if (_message.isNotEmpty) Text(_message, style: TextStyle(color: Colors.red)),
            if (_found != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order ${_found!.id}', style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height: 6),
                      Text('Placed: ${_found!.createdAt}'),
                      SizedBox(height: 6),
                      Text('Note: ${_found!.note.isEmpty ? '—' : _found!.note}'),
                      SizedBox(height: 8),
                      Text('Items:', style: TextStyle(fontWeight: FontWeight.bold)),
                      ..._found!.items.map((it) => Text('- ${it.name} x${it.qty}')),
                      SizedBox(height: 12),
                      _statusSteps(_found!.status),
                      SizedBox(height: 12),
                      if (_found!.status == OrderStatus.Received)
                        Text('You may cancel this order (from Staff only).', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
