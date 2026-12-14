/// Centralized route paths for Stock KH.
abstract final class AppRoutes {
  // Auth & Onboarding
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String registerStep1 = '/register/step-1';
  static const String registerStep2 = '/register/step-2';
  static const String registerStep3 = '/register/step-3';

  // Owner (4-tab shell + sub-routes)
  static const String ownerDashboard = '/owner/dashboard';
  static const String ownerStock = '/owner/stock';
  static const String ownerOrders = '/owner/orders';
  static const String ownerSettings = '/owner/settings';
  static const String ownerNotifications = '/owner/notifications';
  static const String ownerProfileSecurity = '/owner/profile-security';
  static const String ownerAddEditProduct = '/owner/stock/edit';
  static const String ownerProductDetail = '/owner/stock/detail';
  static const String ownerOrderDetails = '/owner/orders/details';
  static const String ownerCreateOrder = '/owner/orders/create';
  static const String ownerDigitalReceipt = '/owner/orders/receipt';
  static const String ownerCustomersCod = '/owner/customers-cod';
  static const String ownerStaff = '/owner/staff';
  static const String ownerReports = '/owner/reports';

  // Stock Keeper (Warehouse Blue)
  static const String stockKeeperDashboard = '/stock-keeper/dashboard';
  static const String stockKeeperAudit = '/stock-keeper/audit';
  static const String stockKeeperCodReturn = '/stock-keeper/cod-return';
  static const String stockKeeperScanner = '/stock-keeper/scanner';
  static const String stockKeeperLockedReports = '/stock-keeper/reports-locked';

  // Sales Staff (Emerald Light)
  static const String salesStaffDashboard = '/sales-staff/dashboard';
  static const String salesStaffHandover = '/sales-staff/handover';
  static const String salesStaffCustomer = '/sales-staff/customer';
  static const String salesStaffShareProduct = '/sales-staff/share-product';

  // Super Admin (Dark Slate)
  static const String superAdminOverview = '/super-admin/overview';
  static const String superAdminApprovals = '/super-admin/approvals';
  static const String superAdminStores = '/super-admin/stores';
  static const String superAdminPromos = '/super-admin/promos';
}
