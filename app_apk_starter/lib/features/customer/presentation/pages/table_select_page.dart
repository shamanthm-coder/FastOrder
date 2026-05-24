import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_mesh_background.dart';
import '../../../../shell/home_shell.dart';
import '../../../onboarding/presentation/pages/welcome_page.dart';
import '../../../orders/presentation/state/orders_controller.dart';
import '../../../bill/presentation/state/bills_scope.dart';
import '../../../cart/presentation/state/cart_scope.dart';
import '../state/customer_table_scope.dart';

class TableSelectPage extends StatelessWidget {
  const TableSelectPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tableSession = CustomerTableScope.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute<void>(builder: (_) => const WelcomePage()),
              (_) => false,
            );
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AppMeshBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/images/fast_order_logo.png',
                      height: 52,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select your table',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tap the table you are seated at.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.55),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: GridView.builder(
                      padding: EdgeInsets.zero,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.18,
                      ),
                      itemCount: OrdersController.tableCount,
                      itemBuilder: (context, index) {
                        final tableNumber = index + 1;
                        return _TableTile(
                          number: tableNumber,
                          onTap: () {
                            final bills = BillsScope.of(context);
                            final cart = CartScope.of(context);
                            tableSession.selectTable(tableNumber);
                            cart.clearSession();
                            final unpaid = bills.unpaidBillForTable(tableNumber);
                            if (unpaid != null) {
                              cart.restoreBill(unpaid);
                            }
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute<void>(
                                builder: (_) => const HomeShell(),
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
          ),
        ],
      ),
    );
  }
}

class _TableTile extends StatelessWidget {
  const _TableTile({required this.number, required this.onTap});

  final int number;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1E1C24),
                Color(0xFF15141A),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.table_restaurant_rounded,
                  color: AppColors.brandOrange.withValues(alpha: 0.9),
                  size: 22,
                ),
                const SizedBox(height: 6),
                Text(
                  'Table',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.45),
                    fontWeight: FontWeight.w500,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$number',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
