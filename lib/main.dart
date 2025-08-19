import 'package:flutter/material.dart';

// Main entry point for the Flutter application.
void main() {
  runApp(const ResponsiveApp());
}

// The root widget of the application.
class ResponsiveApp extends StatelessWidget {
  const ResponsiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Responsive Layout Demo',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// A simple data model for our list items.
class Item {
  final int id;
  final String title;
  final String detail;

  const Item({required this.id, required this.title, required this.detail});
}

// The main page widget, which is stateful to manage the selected item.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // A list of dummy items to display.
  final List<Item> _items = List.generate(
    20,
    (index) => Item(
      id: index,
      title: 'Item ${index + 1}',
      detail: 'This is the detailed description for Item ${index + 1}. '
              'Tapping on different items in the list will update this view '
              'with the corresponding details.',
    ),
  );

  // Holds the currently selected item.
  Item? _selectedItem;

  // Callback function to handle when an item is tapped.
  void _onItemTapped(Item item) {
    setState(() {
      _selectedItem = item;
    });
  }

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder is the key to responsiveness. It rebuilds when constraints change.
    return LayoutBuilder(
      builder: (context, constraints) {
        // Determine if we are on a small screen based on a breakpoint.
        final isPhone = constraints.maxWidth < 600;

        // We use a single Scaffold and conditionally build its parts.
        return Scaffold(
          appBar: AppBar(
            title: const Text('Responsive Layout'),
            elevation: 2.0,
          ),
          // The drawer is only built if we are on a phone-sized screen.
          // Otherwise, it's null, and the hamburger icon won't appear.
          drawer: isPhone
              ? Drawer(
                  child: ItemList(
                    items: _items,
                    onItemTapped: (item) {
                      _onItemTapped(item);
                      // Close the drawer after an item is tapped.
                      Navigator.pop(context);
                    },
                    selectedItem: _selectedItem,
                  ),
                )
              : null,
          // The body is also built conditionally.
          body: isPhone
              // On a phone, the body is just the details view.
              ? ItemDetails(item: _selectedItem)
              // On a larger screen, the body is a Row with the list and details.
              : Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: Material(
                        elevation: 4.0,
                        child: ItemList(
                          items: _items,
                          onItemTapped: _onItemTapped,
                          selectedItem: _selectedItem,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: ItemDetails(item: _selectedItem),
                    ),
                  ],
                ),
        );
      },
    );
  }
}


// A reusable widget that displays the list of items.
class ItemList extends StatelessWidget {
  final List<Item> items;
  final ValueChanged<Item> onItemTapped;
  final Item? selectedItem;

  const ItemList({
    super.key,
    required this.items,
    required this.onItemTapped,
    this.selectedItem,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return ListTile(
          title: Text(item.title),
          onTap: () => onItemTapped(item),
          // Highlight the selected item in the list.
          selected: selectedItem?.id == item.id,
          selectedTileColor: Colors.teal.withOpacity(0.2),
        );
      },
    );
  }
}

// A reusable widget that displays the details of a single item.
class ItemDetails extends StatelessWidget {
  final Item? item;

  const ItemDetails({super.key, this.item});

  @override
  Widget build(BuildContext context) {
    // If no item is selected, show a placeholder message.
    if (item == null) {
      return const Center(
        child: Text(
          'Select an item',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }

    // Otherwise, display the item's title and details.
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              item!.title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Text(
              item!.detail,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
