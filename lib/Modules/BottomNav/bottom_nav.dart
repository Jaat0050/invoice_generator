import 'package:flutter/material.dart';
import '../../AppData/local/constants.dart';
import '../../AppFunctions/app_colors.dart';
import '../../AppFunctions/app_navigation_methods.dart';
import '../Customers/view/customer_list_screen.dart';
import '../Dashboard/view/dashboard_screen.dart';
import '../Invoices/view/create_invoice_wizard_screen.dart';
import '../Invoices/view/invoice_list_screen.dart';
import '../Settings/view/more_menu_screen.dart';

class BottomNavScreen extends StatefulWidget {
  final int initialIndex;

  const BottomNavScreen({super.key, this.initialIndex = 0});

  @override
  State<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen> {
  late int _currentIndex;
  final Set<int> _initializedTabs = {};

  final ValueNotifier<int> _homeRefresh = ValueNotifier<int>(0);
  final ValueNotifier<int> _invoicesRefresh = ValueNotifier<int>(0);
  final ValueNotifier<int> _customersRefresh = ValueNotifier<int>(0);
  final ValueNotifier<int> _moreRefresh = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 3);
    _initializedTabs.add(_currentIndex);
  }

  @override
  void dispose() {
    _homeRefresh.dispose();
    _invoicesRefresh.dispose();
    _customersRefresh.dispose();
    _moreRefresh.dispose();
    super.dispose();
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
      _initializedTabs.add(index);
    });
    _flushDirtyFlagsForTab(index);
  }

  void _flushDirtyFlagsForTab(int index) {
    if (index == 0 && constant.isHomeChanged) {
      constant.isHomeChanged = false;
      _homeRefresh.value++;
    } else if (index == 1 && constant.isInvoicesChanged) {
      constant.isInvoicesChanged = false;
      _invoicesRefresh.value++;
    } else if (index == 2 && constant.isCustomersChanged) {
      constant.isCustomersChanged = false;
      _customersRefresh.value++;
    } else if (index == 3 && constant.isBusinessChanged) {
      constant.isBusinessChanged = false;
      _moreRefresh.value++;
    }
  }

  Future<void> _openCreateInvoice() async {
    await appNavigationMethods.pushNavigation(context, const CreateInvoiceWizardScreen());
    if (mounted) {
      _flushDirtyFlagsForTab(_currentIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _initializedTabs.contains(0)
              ? DashboardScreen(
                  refreshTrigger: _homeRefresh,
                  onViewAllInvoices: () => _onTabSelected(1),
                )
              : const SizedBox.shrink(),
          _initializedTabs.contains(1)
              ? InvoiceListScreen(refreshTrigger: _invoicesRefresh)
              : const SizedBox.shrink(),
          _initializedTabs.contains(2)
              ? CustomerListScreen(refreshTrigger: _customersRefresh)
              : const SizedBox.shrink(),
          _initializedTabs.contains(3)
              ? MoreMenuScreen(refreshTrigger: _moreRefresh)
              : const SizedBox.shrink(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateInvoice,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        tooltip: 'Create Invoice',
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabSelected,
        backgroundColor: AppColors.surface,
        elevation: 8,
        indicatorColor: AppColors.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded, color: AppColors.primary),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded, color: AppColors.primary),
            label: 'Invoices',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded, color: AppColors.primary),
            label: 'Clients',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_rounded),
            selectedIcon: Icon(Icons.menu_rounded, color: AppColors.primary),
            label: 'More',
          ),
        ],
      ),
    );
  }
}
