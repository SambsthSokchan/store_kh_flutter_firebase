import 'package:go_router/go_router.dart';

import '../../core/services/firebase/firestore_models.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_step1_screen.dart';
import '../../features/auth/presentation/register_step2_screen.dart';
import '../../features/auth/presentation/register_step3_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/auth/presentation/widgets/registration_draft.dart';
import '../../features/owner/presentation/add_edit_product_screen.dart';
import '../../features/owner/presentation/create_sale_order_screen.dart';
import '../../features/owner/presentation/customers_unpaid_cod_screen.dart';
import '../../features/owner/presentation/digital_e_receipt_screen.dart';
import '../../features/owner/presentation/notifications_screen.dart';
import '../../features/owner/presentation/order_details_packing_screen.dart';
import '../../features/owner/presentation/orders_list_screen.dart';
import '../../features/owner/presentation/owner_dashboard_screen.dart';
import '../../features/owner/presentation/product_detail_ledger_screen.dart';
import '../../features/owner/presentation/profile_security_screen.dart';
import '../../features/owner/presentation/sales_profit_report_screen.dart';
import '../../features/owner/presentation/staff_management_screen.dart';
import '../../features/owner/presentation/stock_list_screen.dart';
import '../../features/owner/presentation/store_settings_screen.dart';
import '../../features/owner/presentation/widgets/owner_shell.dart';
import '../../features/sales_staff/presentation/customer_profile_history_screen.dart';
import '../../features/sales_staff/presentation/daily_shift_handover_screen.dart';
import '../../features/sales_staff/presentation/quick_share_product_card_screen.dart';
import '../../features/sales_staff/presentation/sales_staff_dashboard_screen.dart';
import '../../features/stock_keeper/presentation/barcode_qr_scanner_screen.dart';
import '../../features/stock_keeper/presentation/cod_return_restock_screen.dart';
import '../../features/stock_keeper/presentation/locked_reports_screen.dart';
import '../../features/stock_keeper/presentation/stock_count_audit_screen.dart';
import '../../features/stock_keeper/presentation/stock_keeper_dashboard_screen.dart';
import '../../features/stock_keeper/presentation/widgets/stock_keeper_shell.dart';
import '../../features/super_admin/presentation/super_admin_all_stores_screen.dart';
import '../../features/super_admin/presentation/super_admin_approvals_screen.dart';
import '../../features/super_admin/presentation/super_admin_overview_screen.dart';
import '../../features/super_admin/presentation/super_admin_promos_broadcast_screen.dart';
import '../../features/super_admin/presentation/widgets/super_admin_shell.dart';
import 'app_routes.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    // Auth & Onboarding
    GoRoute(
      path: AppRoutes.splash,
      builder: (_, _) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.welcome,
      builder: (_, _) => const WelcomeScreen(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (_, _) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (_, _) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: AppRoutes.registerStep1,
      builder: (_, state) => RegisterStep1Screen(
        staffOnly: state.uri.queryParameters['mode'] == 'staff',
      ),
    ),
    GoRoute(
      path: AppRoutes.registerStep2,
      builder: (_, state) => RegisterStep2Screen(
        draft: state.extra as RegistrationDraft?,
      ),
    ),
    GoRoute(
      path: AppRoutes.registerStep3,
      builder: (_, state) => RegisterStep3Screen(
        draft: state.extra as RegistrationDraft?,
      ),
    ),

    // Owner 4-Tab Shell
    StatefulShellRoute.indexedStack(
      builder: (_, _, navigationShell) => OwnerShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.ownerDashboard,
              builder: (_, _) => const OwnerDashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.ownerStock,
              builder: (_, _) => const StockListScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.ownerOrders,
              builder: (_, _) => const OrdersListScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.ownerReports,
              builder: (_, _) => const SalesProfitReportScreen(),
            ),
          ],
        ),
      ],
    ),

    // Owner Sub-Routes
    GoRoute(
      path: AppRoutes.ownerSettings,
      builder: (_, _) => const StoreSettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.ownerNotifications,
      builder: (_, _) => const NotificationsScreen(),
    ),
    GoRoute(
      path: AppRoutes.ownerProfileSecurity,
      builder: (_, _) => const ProfileSecurityScreen(),
    ),
    GoRoute(
      path: AppRoutes.ownerAddEditProduct,
      builder: (_, _) => const AddEditProductScreen(),
    ),
    GoRoute(
      path: AppRoutes.ownerProductDetail,
      builder: (_, state) => ProductDetailLedgerScreen(
        product: state.extra as ProductModel?,
      ),
    ),
    GoRoute(
      path: AppRoutes.ownerOrderDetails,
      builder: (_, _) => const OrderDetailsPackingScreen(),
    ),
    GoRoute(
      path: AppRoutes.ownerCreateOrder,
      builder: (_, _) => const CreateSaleOrderScreen(),
    ),
    GoRoute(
      path: AppRoutes.ownerDigitalReceipt,
      builder: (_, _) => const DigitalEReceiptScreen(),
    ),
    GoRoute(
      path: AppRoutes.ownerCustomersCod,
      builder: (_, _) => const CustomersUnpaidCodScreen(),
    ),
    GoRoute(
      path: AppRoutes.ownerStaff,
      builder: (_, _) => const StaffManagementScreen(),
    ),

    // Stock Keeper 4-Tab Shell (Warehouse Blue)
    StatefulShellRoute.indexedStack(
      builder: (_, _, navigationShell) => StockKeeperShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.stockKeeperDashboard,
              builder: (_, _) => const StockKeeperDashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.stockKeeperAudit,
              builder: (_, _) => const StockCountAuditScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.stockKeeperCodReturn,
              builder: (_, _) => const CodReturnRestockScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.stockKeeperLockedReports,
              builder: (_, _) => const LockedReportsScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.stockKeeperScanner,
      builder: (_, _) => const BarcodeQrScannerScreen(),
    ),

    // Sales Staff Routes
    GoRoute(
      path: AppRoutes.salesStaffDashboard,
      builder: (_, _) => const SalesStaffDashboardScreen(),
    ),
    GoRoute(
      path: AppRoutes.salesStaffHandover,
      builder: (_, _) => const DailyShiftHandoverScreen(),
    ),
    GoRoute(
      path: AppRoutes.salesStaffCustomer,
      builder: (_, _) => const CustomerProfileHistoryScreen(),
    ),
    GoRoute(
      path: AppRoutes.salesStaffShareProduct,
      builder: (_, _) => const QuickShareProductCardScreen(),
    ),

    // Super Admin 4-Tab Shell (Dark Slate)
    StatefulShellRoute.indexedStack(
      builder: (_, _, navigationShell) => SuperAdminShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.superAdminOverview,
              builder: (_, _) => const SuperAdminOverviewScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.superAdminApprovals,
              builder: (_, _) => const SuperAdminApprovalsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.superAdminStores,
              builder: (_, _) => const SuperAdminAllStoresScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.superAdminPromos,
              builder: (_, _) => const SuperAdminPromosBroadcastScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
