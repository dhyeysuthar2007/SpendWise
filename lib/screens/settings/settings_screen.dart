
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../providers/currency_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/transaction_provider.dart';

import '../currency/currency_picker_screen.dart';
import '../auth/login_screen.dart';

import '../../services/export_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Fetch current user's customer profile
  Future<Map<String, dynamic>?> _getCustomerProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return null;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('application')
        .doc('profile')
        .get();

    return doc.data();
  }

  // Logout
  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Are you sure you want to logout?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency =
        context.watch<CurrencyProvider>().selectedCurrency;

    final theme = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),

      appBar: AppBar(
        title: const Text("Settings"),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [

          // CUSTOMER PROFILE CARD
          FutureBuilder<Map<String, dynamic>?>(
            future: _getCustomerProfile(),

            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(25),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                );
              }

              final profile = snapshot.data;

              final user =
                  FirebaseAuth.instance.currentUser;

              final name =
                  profile?['name'] ?? 'Customer';

              final email =
                  profile?['email'] ?? user?.email ?? '';

              final phone =
                  profile?['phone'] ?? '';

              final dob =
                  profile?['dob'] ?? '';

              final address =
                  profile?['address'] ?? '';

              return Container(
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Row(
                      children: [

                        const CircleAvatar(
                          radius: 35,
                          backgroundColor: Colors.blue,
                          child: Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 35,
                          ),
                        ),

                        const SizedBox(width: 20),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,

                            children: [

                              Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                email,
                                style: const TextStyle(
                                  color: Colors.grey,
                                ),
                              ),

                              if (phone.toString().isNotEmpty)
                                Text(
                                  phone,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    if (snapshot.hasError)
                      const Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: Text(
                          'Unable to load customer profile.',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),

                    if (profile != null) ...[

                      const Divider(height: 30),

                      _profileDetail(
                        'Date of Birth',
                        dob,
                      ),

                      _profileDetail(
                        'Address',
                        address,
                      ),
                    ],
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 30),

          // PREFERENCES
          const Text(
            "Preferences",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),

          const SizedBox(height: 12),

          _tile(
            context,
            Icons.public,
            "Currency",
            "${currency.flag} ${currency.name} (${currency.symbol})",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const CurrencyPickerScreen(),
                ),
              );
            },
          ),

          _tile(
            context,
            Icons.palette_outlined,
            "Theme",
            theme.themeName,
            onTap: () {
              _showThemeDialog(context);
            },
          ),

          _tile(
            context,
            Icons.notifications_none,
            "Notifications",
            "Enabled",
          ),

          const SizedBox(height: 30),

          // DATA
          const Text(
            "Data",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),

          const SizedBox(height: 12),

          _tile(
            context,
            Icons.cloud_upload_outlined,
            "Backup & Restore",
            "",
          ),

          _tile(
            context,
            Icons.download,
            "Export Transactions",
            "",
            onTap: () {
              _showExportDialog(context);
            },
          ),

          _tile(
            context,
            Icons.delete_outline,
            "Clear Data",
            "",
          ),

          const SizedBox(height: 30),

          // ABOUT
          const Text(
            "About",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),

          const SizedBox(height: 12),

          _tile(
            context,
            Icons.star_outline,
            "Rate App",
            "",
          ),

          _tile(
            context,
            Icons.privacy_tip_outlined,
            "Privacy Policy",
            "",
          ),

          _tile(
            context,
            Icons.info_outline,
            "About SpendWise",
            "",
          ),

          const SizedBox(height: 30),

          // LOGOUT BUTTON
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout),
              label: const Text("Logout"),

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                ),
              ),
            ),
          ),

          const SizedBox(height: 30),

          const Center(
            child: Text(
              "Version 1.0.0",
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // PROFILE DETAIL
  static Widget _profileDetail(
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          Expanded(
            child: Text(value.toString()),
          ),
        ],
      ),
    );
  }

  // SETTINGS TILE
  static Widget _tile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return Card(
      elevation: 1,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),

      child: ListTile(
        leading: Icon(
          icon,
          color: Colors.blue,
        ),

        title: Text(title),

        subtitle: subtitle.isNotEmpty
            ? Text(subtitle)
            : null,

        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),

        onTap: onTap,
      ),
    );
  }

  // THEME DIALOG
  static void _showThemeDialog(
    BuildContext context,
  ) {
    final provider = context.read<ThemeProvider>();

    showModalBottomSheet(
      context: context,

      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [

            ListTile(
              leading: const Icon(Icons.light_mode),
              title: const Text("Light"),

              onTap: () {
                provider.changeTheme(ThemeMode.light);
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: const Icon(Icons.dark_mode),
              title: const Text("Dark"),

              onTap: () {
                provider.changeTheme(ThemeMode.dark);
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: const Icon(Icons.phone_android),
              title: const Text("System"),

              onTap: () {
                provider.changeTheme(ThemeMode.system);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  // EXPORT DIALOG
  static void _showExportDialog(
    BuildContext context,
  ) {
    showModalBottomSheet(
      context: context,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),

      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [

                const Text(
                  "Export Transactions",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 25),

                ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.picture_as_pdf),
                  ),

                  title: const Text("PDF Report"),

                  subtitle: const Text(
                    "Beautiful printable report",
                  ),

                  onTap: () async {
                    final provider =
                        context.read<TransactionProvider>();

                    final currency =
                        context.read<CurrencyProvider>();

                    Navigator.pop(context);

                    try {
                      await ExportService.exportPdf(
                        transactions: provider.transactions,
                        totalIncome: provider.totalIncome,
                        totalExpense: provider.totalExpense,
                        balance: provider.balance,
                        currencySymbol:
                            currency.selectedCurrency.symbol,
                      );
                    } catch (e, s) {
                      debugPrint("ERROR: $e");
                      debugPrint(s.toString());

                      if (context.mounted) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          SnackBar(
                            content: Text(e.toString()),
                          ),
                        );
                      }
                    }
                  },
                ),

                ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.table_chart),
                  ),

                  title: const Text("CSV File"),

                  subtitle: const Text("Open in Excel"),

                  onTap: () {
                    Navigator.pop(context);
                  },
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }
}
