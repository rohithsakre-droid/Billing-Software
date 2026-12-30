import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'models/invoice.dart';
import 'screens/billing_screen.dart';
import 'screens/customers_screen.dart';
import 'screens/history_screen.dart';
import 'screens/ledger_screen.dart';
import 'screens/products_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SQLite for Desktop (macOS, Windows, Linux)
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const BillingApp());
}

class BillingApp extends StatelessWidget {
  const BillingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Infobyte Billing Systems',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorSchemeSeed: const Color(0xFF1E3A8A), // Professional navy blue
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF1E293B),
          titleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0.5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: Colors.grey.shade200),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          hintStyle: TextStyle(
            color: Colors.grey.shade400,
            fontWeight: FontWeight.normal,
          ),
        ),
      ),
      home: const MainHomeScreen(),
    );
  }
}

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _selectedIndex = 0;
  Invoice? _invoiceToEdit;
  final List<int> _tabRefreshTicks = [0, 0, 0, 0, 0, 0];

  void _onSelectInvoiceToEdit(Invoice invoice) {
    setState(() {
      _invoiceToEdit = invoice;
      _selectedIndex = 0; // Switch to Billing Screen
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      BillingScreen(
        key: ValueKey(_invoiceToEdit?.id ?? 'new_invoice'),
        initialInvoice: _invoiceToEdit,
        refreshTick: _tabRefreshTicks[0],
      ),
      HistoryScreen(
        onSelectInvoice: _onSelectInvoiceToEdit,
        refreshTick: _tabRefreshTicks[1],
      ),
      ProductsScreen(refreshTick: _tabRefreshTicks[2]),
      CustomersScreen(refreshTick: _tabRefreshTicks[3]),
      LedgerScreen(refreshTick: _tabRefreshTicks[4]),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: Row(
        children: [
          // Desktop Navigation Rail
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (idx) {
              setState(() {
                if (idx != 0) {
                  _invoiceToEdit = null;
                }
                _tabRefreshTicks[idx]++;
                _selectedIndex = idx;
              });
            },
            extended: MediaQuery.of(context).size.width > 1100,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (MediaQuery.of(context).size.width > 1100) ...[
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'INFOBYTE',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          'Billing Systems',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.edit_document),
                selectedIcon: Icon(Icons.edit_document, color: Color(0xFF1E3A8A)),
                label: Text('Create Bill'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.history),
                selectedIcon: Icon(Icons.history, color: Color(0xFF1E3A8A)),
                label: Text('Invoices Archive'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2, color: Color(0xFF1E3A8A)),
                label: Text('Products Catalog'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people, color: Color(0xFF1E3A8A)),
                label: Text('Customers Catalog'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.account_balance_wallet_outlined),
                selectedIcon:
                    Icon(Icons.account_balance_wallet, color: Color(0xFF1E3A8A)),
                label: Text('Khata / Ledger'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings, color: Color(0xFF1E3A8A)),
                label: Text('Settings'),
              ),
            ],
          ),
          const VerticalDivider(width: 1, thickness: 1),

          // Main Screen Content
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: pages,
            ),
          ),
        ],
      ),
    );
  }
}
