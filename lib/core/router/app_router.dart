import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:finance_manager/features/dashboard/screens/dashboard_screen.dart';
import 'package:finance_manager/features/transactions/screens/transactions_screen.dart';
import 'package:finance_manager/features/transactions/screens/transaction_filters_screen.dart';
import 'package:finance_manager/features/transactions/screens/add_transaction_screen.dart';
import 'package:finance_manager/features/transactions/screens/transaction_details_screen.dart';
import 'package:finance_manager/features/splash/screens/splash_screen.dart';
import 'package:finance_manager/features/reports/screens/reports_screen.dart';
import 'package:finance_manager/features/reports/screens/cash_flow_timeline_screen.dart';
import 'package:finance_manager/features/insights/screens/smart_insights_screen.dart';
import 'package:finance_manager/features/forecast/screens/forecast_screen.dart';
import 'package:finance_manager/features/monthly_plan/screens/monthly_money_plan_screen.dart';
import 'package:finance_manager/features/income_calendar/screens/income_calendar_screen.dart';
import 'package:finance_manager/features/more/screens/more_screen.dart';
import 'package:finance_manager/features/search/screens/global_search_screen.dart';
import 'package:finance_manager/features/todo/screens/todo_list_screen.dart';
import 'package:finance_manager/features/todo/screens/todo_details_screen.dart';
import '../widgets/app_bottom_nav.dart';

import 'package:flutter/foundation.dart';
import 'package:finance_manager/features/accounts/screens/accounts_screen.dart';
import 'package:finance_manager/features/accounts/screens/add_account_screen.dart';
import 'package:finance_manager/features/accounts/screens/account_details_screen.dart';
import 'package:finance_manager/features/categories/screens/categories_screen.dart';
import 'package:finance_manager/features/categories/screens/add_category_screen.dart';
import 'package:finance_manager/features/goals/screens/goals_screen.dart';
import 'package:finance_manager/features/goals/screens/goal_details_screen.dart';
import 'package:finance_manager/features/goals/screens/add_goal_screen.dart';
import 'package:finance_manager/features/budgets/screens/budgets_screen.dart';
import 'package:finance_manager/features/budgets/screens/budget_details_screen.dart';
import 'package:finance_manager/features/budgets/screens/add_budget_screen.dart';
import 'package:finance_manager/features/investments/screens/investments_screen.dart';
import 'package:finance_manager/features/investments/screens/investment_details_screen.dart';
import 'package:finance_manager/features/investments/screens/add_investment_screen.dart';
import 'package:finance_manager/features/wishlist/screens/wishlist_screen.dart';
import 'package:finance_manager/features/wishlist/screens/wishlist_details_screen.dart';
import 'package:finance_manager/features/wishlist/screens/add_wishlist_screen.dart';
import 'package:finance_manager/features/travel/screens/travel_list_screen.dart';
import 'package:finance_manager/features/travel/screens/travel_details_screen.dart';
import 'package:finance_manager/features/travel/screens/add_travel_screen.dart';
import 'package:finance_manager/features/travel/screens/add_travel_booking_screen.dart';
import 'package:finance_manager/features/calendar/screens/spending_calendar_screen.dart';
import 'package:finance_manager/features/cash_audit/screens/cash_audit_screen.dart';
import '../../features/people_money/screens/people_money_screen.dart';
import '../../features/people_money/screens/add_people_money_screen.dart';
import '../../features/people_money/screens/person_details_screen.dart';
import 'package:finance_manager/features/business/screens/business_dashboard_screen.dart';
import 'package:finance_manager/features/business/screens/clients_screen.dart';
import 'package:finance_manager/features/business/screens/client_details_screen.dart';
import 'package:finance_manager/features/business/screens/add_client_screen.dart';
import 'package:finance_manager/features/business/screens/projects_screen.dart';
import 'package:finance_manager/features/business/screens/project_details_screen.dart';
import 'package:finance_manager/features/business/screens/add_project_screen.dart';
import '../../features/business/followups/screens/business_followups_screen.dart';
import '../../features/business/followups/screens/add_business_followup_screen.dart';
import '../../features/business/followups/screens/business_followup_details_screen.dart';

import 'package:finance_manager/features/life_areas/screens/life_areas_screen.dart';
import 'package:finance_manager/features/bills/screens/bills_screen.dart';
import 'package:finance_manager/features/bills/screens/bill_details_screen.dart';
import 'package:finance_manager/features/bills/screens/add_bill_screen.dart';
import 'package:finance_manager/features/subscriptions/screens/subscriptions_screen.dart';
import 'package:finance_manager/features/subscriptions/screens/subscription_details_screen.dart';
import 'package:finance_manager/features/subscriptions/screens/add_subscription_screen.dart';
import 'package:finance_manager/features/pending/screens/pending_payments_screen.dart';
import 'package:finance_manager/features/pending/screens/pending_payment_details_screen.dart';
import 'package:finance_manager/features/pending/screens/add_pending_payment_screen.dart';
import 'package:finance_manager/features/purchases/screens/purchase_log_screen.dart';
import 'package:finance_manager/features/trading/screens/trading_screen.dart';
import 'package:finance_manager/features/settings/screens/settings_screen.dart';
import 'package:finance_manager/features/currency/screens/currency_settings_screen.dart';
import 'package:finance_manager/features/currency/screens/currency_converter_screen.dart';
import 'package:finance_manager/features/settings/screens/app_lock_settings_screen.dart';
import 'package:finance_manager/features/settings/screens/clear_data_screen.dart';
import 'package:finance_manager/features/settings/screens/backup_restore_screen.dart';
import 'package:finance_manager/features/settings/screens/data_health_screen.dart';
import 'package:finance_manager/features/settings/screens/developer_tools_screen.dart';
import 'package:finance_manager/features/settings/screens/money_rules_screen.dart';
import 'package:finance_manager/features/ai/screens/ai_settings_screen.dart';
import 'package:finance_manager/features/ai/screens/ask_moneypilot_screen.dart';
import 'package:finance_manager/features/secure_vault/screens/secure_vault_screen.dart';
import 'package:finance_manager/features/secure_vault/screens/vault_setup_screen.dart';
import 'package:finance_manager/features/secure_vault/screens/vault_unlock_screen.dart';
import 'package:finance_manager/features/secure_vault/screens/add_vault_item_screen.dart';
import 'package:finance_manager/features/secure_vault/screens/vault_item_details_screen.dart';
import 'package:finance_manager/features/secure_vault/screens/vault_settings_screen.dart';
import 'package:finance_manager/features/secure_vault/screens/vault_change_password_screen.dart';
import 'package:finance_manager/features/secure_vault/screens/vault_export_screen.dart';
import 'package:finance_manager/features/secure_vault/screens/vault_import_screen.dart';
import 'package:finance_manager/features/notes/screens/notes_screen.dart';
import 'package:finance_manager/features/notes/screens/add_note_screen.dart';
import 'package:finance_manager/features/notes/screens/note_details_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Page Not Found')),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'No route defined for ${state.uri}',
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go('/'),
            child: const Text('Go Home'),
          ),
        ],
      ),
    ),
  ),
  routes: [
    GoRoute(
      path: '/splash',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/search',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const GlobalSearchScreen(),
    ),
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return AppBottomNav(child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/transactions',
          builder: (context, state) =>
              TransactionsScreen(queryParams: state.uri.queryParameters),
        ),
        GoRoute(
          path: '/reports',
          builder: (context, state) => const ReportsScreen(),
        ),
        GoRoute(path: '/more', builder: (context, state) => const MoreScreen()),
      ],
    ),

    // ── Insights & Forecast ──
    GoRoute(
      path: '/insights',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SmartInsightsScreen(),
    ),
    GoRoute(
      path: '/forecast',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ForecastScreen(),
    ),
    GoRoute(
      path: '/cash-flow',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const CashFlowTimelineScreen(),
    ),

    // ── Monthly Money Plan ──
    GoRoute(
      path: '/monthly-money-plan',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const MonthlyMoneyPlanScreen(),
    ),

    // ── Income Calendar ──
    GoRoute(
      path: '/income-calendar',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const IncomeCalendarScreen(),
    ),

    // ── Add Transaction ──
    GoRoute(
      path: '/add-transaction',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        return AddTransactionScreen(
          transactionIdToEdit: state.uri.queryParameters['transactionIdToEdit'],
          transactionIdToDuplicate:
              state.uri.queryParameters['transactionIdToDuplicate'],
          initialMoneyAction: state.uri.queryParameters['moneyAction'],
          initialType: state.uri.queryParameters['type'],
          initialContext: state.uri.queryParameters['context'],
          initialAccountId: state.uri.queryParameters['accountId'],
          initialToAccountId: state.uri.queryParameters['toAccountId'],
          initialCategoryId: state.uri.queryParameters['categoryId'],
          initialAmount: double.tryParse(
            state.uri.queryParameters['amount'] ?? '',
          ),
          initialTitle: state.uri.queryParameters['title'],
          initialNote: state.uri.queryParameters['note'],
          initialLifeArea: state.uri.queryParameters['lifeArea'],
          linkedBillId: state.uri.queryParameters['linkedBillId'],
          linkedSubscriptionId:
              state.uri.queryParameters['linkedSubscriptionId'],
          linkedInvestmentId: state.uri.queryParameters['linkedInvestmentId'],
          linkedWishlistId: state.uri.queryParameters['linkedWishlistId'],
          linkedPendingPaymentId:
              state.uri.queryParameters['linkedPendingPaymentId'],
          linkedTravelId: state.uri.queryParameters['linkedTravelId'],
          linkedTravelBookingId:
              state.uri.queryParameters['linkedTravelBookingId'],
          linkedClientId: state.uri.queryParameters['linkedClientId'],
          linkedProjectId: state.uri.queryParameters['linkedProjectId'],
          linkedGoalId: state.uri.queryParameters['linkedGoalId'],
          initialPurchaseItemName:
              state.uri.queryParameters['purchaseItemName'],
          initialShop: state.uri.queryParameters['shop'],
          initialNeedWantType: state.uri.queryParameters['needWantType'],
          initialSpendingNature: state.uri.queryParameters['spendingNature'],
        );
      },
    ),
    GoRoute(
      path: '/add_transaction', // alias used in code
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        return AddTransactionScreen(
          transactionIdToEdit: state.uri.queryParameters['transactionIdToEdit'],
          transactionIdToDuplicate:
              state.uri.queryParameters['transactionIdToDuplicate'],
          initialMoneyAction: state.uri.queryParameters['moneyAction'],
          initialType: state.uri.queryParameters['type'],
          initialContext: state.uri.queryParameters['context'],
          initialAccountId: state.uri.queryParameters['accountId'],
          initialToAccountId: state.uri.queryParameters['toAccountId'],
          initialCategoryId: state.uri.queryParameters['categoryId'],
          initialAmount: double.tryParse(
            state.uri.queryParameters['amount'] ?? '',
          ),
          initialTitle: state.uri.queryParameters['title'],
          initialNote: state.uri.queryParameters['note'],
          initialLifeArea: state.uri.queryParameters['lifeArea'],
          linkedBillId: state.uri.queryParameters['linkedBillId'],
          linkedSubscriptionId:
              state.uri.queryParameters['linkedSubscriptionId'],
          linkedInvestmentId: state.uri.queryParameters['linkedInvestmentId'],
          linkedWishlistId: state.uri.queryParameters['linkedWishlistId'],
          linkedPendingPaymentId:
              state.uri.queryParameters['linkedPendingPaymentId'],
          linkedTravelId: state.uri.queryParameters['linkedTravelId'],
          linkedTravelBookingId:
              state.uri.queryParameters['linkedTravelBookingId'],
          linkedClientId: state.uri.queryParameters['linkedClientId'],
          linkedProjectId: state.uri.queryParameters['linkedProjectId'],
          linkedGoalId: state.uri.queryParameters['linkedGoalId'],
          initialPurchaseItemName:
              state.uri.queryParameters['purchaseItemName'],
          initialShop: state.uri.queryParameters['shop'],
          initialNeedWantType: state.uri.queryParameters['needWantType'],
          initialSpendingNature: state.uri.queryParameters['spendingNature'],
        );
      },
    ),
    GoRoute(
      path: '/transactions/filters',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const TransactionFiltersScreen(),
    ),
    GoRoute(
      path: '/transactions/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        return AddTransactionScreen(
          transactionIdToEdit: state.pathParameters['id'],
        );
      },
    ),
    GoRoute(
      path: '/transactions/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          TransactionDetailsScreen(transactionId: state.pathParameters['id']!),
    ),

    // ── Accounts ──
    GoRoute(
      path: '/accounts',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AccountsScreen(),
    ),
    GoRoute(
      path: '/accounts/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddAccountScreen(initialType: state.uri.queryParameters['type']),
    ),
    GoRoute(
      path: '/accounts/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddAccountScreen(accountId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/accounts/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AccountDetailsScreen(accountId: state.pathParameters['id']!),
    ),

    // ── Goals ──
    GoRoute(
      path: '/goals',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const GoalsScreen(),
    ),
    GoRoute(
      path: '/goals/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddGoalScreen(),
    ),
    GoRoute(
      path: '/goals/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddGoalScreen(goalId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/goals/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          GoalDetailsScreen(goalId: state.pathParameters['id']!),
    ),

    // ── People Money ──
    GoRoute(
      path: '/people-money',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const PeopleMoneyScreen(),
    ),
    GoRoute(
      path: '/people-money/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddPeopleMoneyScreen(),
    ),
    GoRoute(
      path: '/people-money/person/:personKey',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          PersonDetailsScreen(personKey: state.pathParameters['personKey']!),
    ),

    // ── Budgets ──
    GoRoute(
      path: '/budgets',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const BudgetsScreen(),
    ),
    GoRoute(
      path: '/budgets/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddBudgetScreen(),
    ),
    GoRoute(
      path: '/budgets/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddBudgetScreen(budgetId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/budgets/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          BudgetDetailsScreen(budgetId: state.pathParameters['id']!),
    ),

    // ── Investments ──
    GoRoute(
      path: '/investments',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const InvestmentsScreen(),
    ),
    GoRoute(
      path: '/investments/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddInvestmentScreen(),
    ),
    GoRoute(
      path: '/investments/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddInvestmentScreen(investmentId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/investments/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          InvestmentDetailsScreen(investmentId: state.pathParameters['id']!),
    ),

    // ── Wishlist ──
    GoRoute(
      path: '/wishlist',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const WishlistScreen(),
    ),
    GoRoute(
      path: '/wishlist/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddWishlistScreen(),
    ),
    GoRoute(
      path: '/wishlist/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddWishlistScreen(wishlistId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/wishlist/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          WishlistDetailsScreen(wishlistId: state.pathParameters['id']!),
    ),

    // ── Travel ──
    GoRoute(
      path: '/travel',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const TravelListScreen(),
    ),
    GoRoute(
      path: '/travel/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddTravelScreen(),
    ),
    GoRoute(
      path: '/travel/booking/add/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddTravelBookingScreen(travelId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/travel/details/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          TravelDetailsScreen(travelId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/travel/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          TravelDetailsScreen(travelId: state.pathParameters['id']!),
    ),

    // ── Calendar ──
    GoRoute(
      path: '/calendar',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SpendingCalendarScreen(),
    ),

    // ── Cash Audit ──
    GoRoute(
      path: '/cash-audit',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const CashAuditScreen(),
    ),

    // ── Business ──
    GoRoute(
      path: '/business',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const BusinessDashboardScreen(),
    ),
    GoRoute(
      path: '/business/follow-ups',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const BusinessFollowupsScreen(),
    ),
    GoRoute(
      path: '/business/follow-ups/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => AddBusinessFollowupScreen(
        prefillClientId: state.uri.queryParameters['linkedClientId'],
        prefillProjectId: state.uri.queryParameters['linkedProjectId'],
      ),
    ),
    GoRoute(
      path: '/business/follow-ups/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddBusinessFollowupScreen(id: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/business/follow-ups/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          BusinessFollowupDetailsScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/clients',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ClientsScreen(),
    ),
    GoRoute(
      path: '/clients/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddClientScreen(),
    ),
    GoRoute(
      path: '/clients/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddClientScreen(clientId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/clients/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          ClientDetailsScreen(clientId: state.pathParameters['id']!),
    ),

    GoRoute(
      path: '/projects',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ProjectsScreen(),
    ),
    GoRoute(
      path: '/projects/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddProjectScreen(),
    ),
    GoRoute(
      path: '/projects/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddProjectScreen(projectId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/projects/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          ProjectDetailsScreen(projectId: state.pathParameters['id']!),
    ),

    // ── Categories ──
    GoRoute(
      path: '/categories',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const CategoriesScreen(),
    ),
    GoRoute(
      path: '/categories/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final type = state.uri.queryParameters['type'];
        return AddCategoryScreen(initialType: type);
      },
    ),
    GoRoute(
      path: '/categories/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddCategoryScreen(categoryId: state.pathParameters['id']),
    ),

    // ── Life Areas ──
    GoRoute(
      path: '/life-areas',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const LifeAreasScreen(),
    ),

    // ── Bills ──
    GoRoute(
      path: '/bills',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const BillsScreen(),
    ),
    GoRoute(
      path: '/bills/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddBillScreen(),
    ),
    GoRoute(
      path: '/bills/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddBillScreen(billId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/bills/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          BillDetailsScreen(billId: state.pathParameters['id']!),
    ),

    // ── Subscriptions ──
    GoRoute(
      path: '/subscriptions',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SubscriptionsScreen(),
    ),
    GoRoute(
      path: '/subscriptions/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddSubscriptionScreen(),
    ),
    GoRoute(
      path: '/subscriptions/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddSubscriptionScreen(subscriptionId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/subscriptions/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => SubscriptionDetailsScreen(
        subscriptionId: state.pathParameters['id']!,
      ),
    ),

    // ── Pending Payments ──
    GoRoute(
      path: '/pending-payments',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const PendingPaymentsScreen(),
    ),
    GoRoute(
      path: '/pending-payments/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        return AddPendingPaymentScreen(
          linkedTravelId: state.uri.queryParameters['linkedTravelId'],
          linkedProjectId: state.uri.queryParameters['linkedProjectId'],
          linkedClientId: state.uri.queryParameters['linkedClientId'],
          initialType: state.uri.queryParameters['type'],
          initialAmount: double.tryParse(
            state.uri.queryParameters['amount'] ?? '',
          ),
          initialTitle: state.uri.queryParameters['title'],
          initialNote: state.uri.queryParameters['note'],
          initialPersonName: state.uri.queryParameters['personName'],
          initialDueDate: state.uri.queryParameters['dueDate'] != null
              ? DateTime.tryParse(state.uri.queryParameters['dueDate']!)
              : null,
        );
      },
    ),
    GoRoute(
      path: '/pending-payments/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddPendingPaymentScreen(paymentId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/pending-payments/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          PendingPaymentDetailsScreen(paymentId: state.pathParameters['id']!),
    ),

    // ── Add Pending (alias for travel-linked) ──
    GoRoute(
      path: '/add_pending',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        return AddPendingPaymentScreen(
          linkedTravelId: state.uri.queryParameters['linkedTravelId'],
          linkedProjectId: state.uri.queryParameters['linkedProjectId'],
          linkedClientId: state.uri.queryParameters['linkedClientId'],
          initialType: state.uri.queryParameters['type'],
          initialAmount: double.tryParse(
            state.uri.queryParameters['amount'] ?? '',
          ),
          initialTitle: state.uri.queryParameters['title'],
          initialNote: state.uri.queryParameters['note'],
          initialPersonName: state.uri.queryParameters['personName'],
          initialDueDate: state.uri.queryParameters['dueDate'] != null
              ? DateTime.tryParse(state.uri.queryParameters['dueDate']!)
              : null,
        );
      },
    ),

    // ── Purchase Log ──
    GoRoute(
      path: '/purchase-log',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const PurchaseLogScreen(),
    ),

    // ── Trading ──
    GoRoute(
      path: '/trading',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const TradingScreen(),
    ),

    // ── Settings ──
    GoRoute(
      path: '/settings',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/settings/currency',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const CurrencySettingsScreen(),
    ),
    GoRoute(
      path: '/currency-converter',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const CurrencyConverterScreen(),
    ),
    GoRoute(
      path: '/settings/app-lock',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AppLockSettingsScreen(),
    ),
    GoRoute(
      path: '/settings/backup',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const BackupRestoreScreen(),
    ),
    GoRoute(
      path: '/settings/clear-data',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ClearDataScreen(),
    ),
    GoRoute(
      path: '/settings/data-health',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const DataHealthScreen(),
    ),
    GoRoute(
      path: '/settings/money-rules',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const MoneyRulesScreen(),
    ),
    GoRoute(
      path: '/settings/ai',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AiSettingsScreen(),
    ),
    GoRoute(
      path: '/settings/developer-tools',
      parentNavigatorKey: _rootNavigatorKey,
      redirect: (context, state) {
        if (!kDebugMode) {
          return '/settings';
        }
        return null;
      },
      builder: (context, state) => const DeveloperToolsScreen(),
    ),
    GoRoute(
      path: '/ask-moneypilot',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AskMoneyPilotScreen(),
    ),

    // ── To-do ──
    GoRoute(
      path: '/todo',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const TodoListScreen(),
    ),
    GoRoute(
      path: '/todo/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => TodoDetailsScreen(taskId: state.pathParameters['id']!),
    ),
    // ── Notes ──
    GoRoute(
      path: '/notes',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          NotesScreen(queryParams: state.uri.queryParameters),
    ),
    GoRoute(
      path: '/notes/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => AddNoteScreen(
        prefilledType: state.uri.queryParameters['type'],
        linkedClientId: state.uri.queryParameters['linkedClientId'],
        linkedProjectId: state.uri.queryParameters['linkedProjectId'],
        linkedTransactionId: state.uri.queryParameters['linkedTransactionId'],
        linkedPendingPaymentId: state.uri.queryParameters['linkedPendingPaymentId'],
        linkedSubscriptionId: state.uri.queryParameters['linkedSubscriptionId'],
        linkedWishlistId: state.uri.queryParameters['linkedWishlistId'],
        linkedTravelId: state.uri.queryParameters['linkedTravelId'],
        linkedAccountId: state.uri.queryParameters['linkedAccountId'],
        linkedPersonName: state.uri.queryParameters['linkedPersonName'],
      ),
    ),
    GoRoute(
      path: '/notes/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddNoteScreen(noteId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/notes/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          NoteDetailsScreen(noteId: state.pathParameters['id']!),
    ),

    // ── Secure Vault ──
    GoRoute(
      path: '/secure-vault',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SecureVaultScreen(),
    ),
    GoRoute(
      path: '/secure-vault/setup',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const VaultSetupScreen(),
    ),
    GoRoute(
      path: '/secure-vault/unlock',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const VaultUnlockScreen(),
    ),
    GoRoute(
      path: '/secure-vault/add',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddVaultItemScreen(),
    ),
    GoRoute(
      path: '/secure-vault/edit/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          AddVaultItemScreen(existingId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/secure-vault/settings',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const VaultSettingsScreen(),
    ),
    GoRoute(
      path: '/secure-vault/change-password',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const VaultChangePasswordScreen(),
    ),
    GoRoute(
      path: '/secure-vault/export',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const VaultExportScreen(),
    ),
    GoRoute(
      path: '/secure-vault/import',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const VaultImportScreen(),
    ),
    GoRoute(
      path: '/secure-vault/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) =>
          VaultItemDetailsScreen(itemId: state.pathParameters['id']!),
    ),

    // ── Dashboard alias ──
    GoRoute(
      path: '/dashboard',
      parentNavigatorKey: _rootNavigatorKey,
      redirect: (context, state) => '/',
    ),
  ],
);
