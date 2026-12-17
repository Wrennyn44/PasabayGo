/// Static application copy, labels, and API endpoint constants.
class AppStrings {
  AppStrings._();

  static const String appName = 'PASABAYGO';
  static const String tagline = 'Your Local Delivery and Errand Partner.';
  static const String riderTagline = 'Deliver. Assist. Make Every Trip Count.';

  // Future Django REST Framework base URL and endpoints
  static const String apiBaseUrl = 'https://api.pasabaygo.example.com';
  static const String endpointRegister = '/api/auth/register/';
  static const String endpointLogin = '/api/auth/login/';
  static const String endpointTokenRefresh = '/api/auth/token/refresh/';
  static const String endpointProfile = '/api/customers/profile/';
  static const String endpointRequests = '/api/requests/';
  static const String endpointSchedulesAvailable = '/api/schedules/available/';
  static const String endpointNotifications = '/api/notifications/';
  static const String endpointReviews = '/api/reviews/';

  // Rider Django REST Framework endpoints
  static const String endpointRiderProfile = '/api/riders/profile/';
  static const String endpointRiderVehicle = '/api/riders/vehicle/';
  static const String endpointRiderAvailability = '/api/riders/availability/';
  static const String endpointRiderTasks = '/api/riders/tasks/';
  static const String endpointRiderSchedule = '/api/riders/schedule/';
  static const String endpointRiderEarnings = '/api/riders/earnings/';
  static const String endpointRiderEarningsHistory =
      '/api/riders/earnings/history/';
  static const String endpointRiderReviews = '/api/riders/reviews/';

  // Currency
  static const String currencySymbol = '₱';

  // Demo credentials hint
  static const String demoEmail = 'juan.delacruz@email.com';
  static const String demoPassword = 'password123';
  static const String demoRiderEmail = 'kerwin.noja@pasabaygo.local';
  static const String demoRiderPassword = 'riderpassword123';
  static const String demoAdminEmail = 'admin@pasabaygo.local';
  static const String demoAdminPassword = 'adminpassword123';

  // Admin Django REST Framework endpoints
  static const String endpointAdminDashboard = '/api/admin/dashboard/';
  static const String endpointAdminCustomers = '/api/admin/customers/';
  static const String endpointAdminRiders = '/api/admin/riders/';
  static const String endpointAdminRequests = '/api/admin/requests/';
  static const String endpointAdminAssignments = '/api/admin/assignments/';
  static const String endpointAdminMonitoring = '/api/admin/monitoring/';
  static const String endpointAdminSchedules = '/api/admin/schedules/';
  static const String endpointAdminPayments = '/api/admin/payments/';
  static const String endpointAdminPricing = '/api/admin/pricing/';
  static const String endpointAdminReports = '/api/admin/reports/';
  static const String endpointAdminReviews = '/api/admin/reviews/';
  static const String endpointAdminNotifications = '/api/admin/notifications/';
  static const String endpointAdminActivityLogs = '/api/admin/activity-logs/';
}
