class ApiRoute {
  // Auth
  static const login       = '/vendors/auth/login';
  static const requestOtp  = '/vendors/auth/login/request-code';
  static const verifyOtp   = '/vendors/auth/login';
  static const signup      = '/vendors/auth/signup';
  static const setupAccount = '/vendors/auth/setup-account';
  static const refreshAuth = '/vendors/auth/refresh-token';
  static const userProfile = '/vendors/my-profile';
  static const updateProfile = '/vendors/update';
  static const checkEmailAvailability = '/vendors/auth/check-email';
  static const verifyPhone = '/vendors/auth/verify-phone';
  static const resendPhoneOTP = '/vendors/auth/verify-phone/resend';
  static const verifyEmail = '/vendors/auth/verify-email';
  static const resendEmailOTP = '/vendors/auth/verify-email/resend';
  static const requestPasswordReset = '/vendors/auth/request-password-reset';
  static const resetPassword = '/vendors/auth/reset-password';

  // Orders
  static const getOrders        = '/vendors/orders';
  static String getOrderById(String id) => '/vendors/orders/$id';
  static String acceptOrder(String id)  => '/vendors/orders/$id/accept';
  static String rejectOrder(String id)  => '/vendors/orders/$id/reject';
  static String readyOrder(String id)   => '/vendors/orders/$id/ready';
  static String completeOrder(
    String businessId,
    String outletId,
    String orderId,
  ) => '/business/$businessId/outlets/$outletId/orders/$orderId/complete';

  // Products / Menu
  static const getProducts       = '/vendors/products';
  static const createProduct     = '/vendors/products';
  static String updateProduct(String id) => '/vendors/products/$id';
  static String deleteProduct(String id) => '/vendors/products/$id';
  static String toggleProduct(String id) => '/vendors/products/$id/toggle';

  // Categories
  static const getCategories     = '/vendors/categories';
  static const createCategory    = '/vendors/categories';
  static String updateCategory(String id) => '/vendors/categories/$id';
  static String deleteCategory(String id) => '/vendors/categories/$id';

  // Outlet
  static const getOutlet         = '/vendors/outlet';
  static const updateOutlet      = '/vendors/outlet';
  static const updateOpeningHours = '/vendors/outlet/opening-hours';
  static String updateBusinessOutlet(String businessId, String outletId) =>
      '/business/$businessId/outlets/$outletId';

  // Dashboard / Metrics
  static String businessOutletsMetrics(String businessId) =>
      '/business/$businessId/outlets/all/metrics';
  static String outletMetrics(String businessId, String outletId) =>
      '/business/$businessId/outlets/$outletId/metrics';
  static String businessDashboardStats(String businessId) =>
      '/business/$businessId/dashboard/stats';

  // Vendor Activity Logs
  static const vendorActivityLogs = '/vendor-activity-logs';
  static String businessActivityLogs(String businessId) =>
      '/vendor-activity-logs/business/$businessId';
  static String activityLogById(String id) => '/vendor-activity-logs/$id';
  static String activityStats(String businessId) =>
      '/vendor-activity-logs/stats/$businessId';
  static String entityHistory(String entityType, String entityId) =>
      '/vendor-activity-logs/entity/$entityType/$entityId';

  // Earnings / Wallet
  static const getEarnings       = '/vendors/earnings';
  static const getTransactions   = '/vendors/wallet/transactions';
  static const requestWithdrawal = '/vendors/wallet/withdraw';
  static String outletCommissionDetail(String businessId, String outletId) =>
      '/business/$businessId/outlets/$outletId/earnings/commission';

  // Notifications
  static String getNotifications(String businessId, String outletId) => 
    '/business/$businessId/outlets/$outletId/notifications';
  static String markNotificationsRead(String businessId, String outletId) => 
    '/business/$businessId/outlets/$outletId/notifications/mark-read';

  // Uploads
  static const uploadImage       = '/uploads';

  // Staff Management
  static String staffList(String businessId) => '/business/$businessId/staff';
  static String staffInvite(String businessId) =>
      '/business/$businessId/staff/auth/invite';
  static String staffDetail(String businessId, String staffId) =>
      '/business/$businessId/staff/$staffId';
  static String staffUpdate(String businessId, String staffId) =>
      '/business/$businessId/staff/$staffId';
  static String staffDelete(String businessId, String staffId) =>
      '/business/$businessId/staff/$staffId';
  static const staffResetPassword = '/staff/auth/request-password-reset';

  // Outlet Staff
  static String outletStaffList(String businessId, String outletId) =>
      '/business/$businessId/outlets/$outletId/staff';
  static String assignStaffToOutlet(String businessId, String outletId) =>
      '/business/$businessId/outlets/$outletId/staff';
  static String removeStaffFromOutlet(
    String businessId,
    String outletId,
    String staffId,
  ) => '/business/$businessId/outlets/$outletId/staff/$staffId';

  // Roles
  static String getRoles(String businessId) => '/business/$businessId/roles';

  // Location / Address
  static const getAddressByLatLng = '/address/get-address-by-latlng';
  static const resolveBankAccount = '/verification/banks/resolve';

  // Business Information / Registration
  static const setupBusinessInfo  = '/business/onboarding/setup-business-info';
  static const setupKycDetails    = '/business/onboarding/setup-kyc-details';
  static const updateVerificationStep = '/business/onboarding/update-verification-step';
  static const setupBankDetails   = '/business/onboarding/setup-bank-details';
  static const ownerVerification  = '/vendors/owner-verification';
  static const businessDocuments  = '/vendors/business-documents';
  static const submitRegistration = '/vendors/submit-registration';
  static const registrationStatus = '/vendors/registration-status';
  static const getVendorBusiness  = '/business';
}
