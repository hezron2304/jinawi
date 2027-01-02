import 'package:flutter/material.dart' hide Text;
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'data/jinawi_storage.dart';
import 'data/local_notification_service.dart';
import 'data/local_secrets.dart';
import 'data/mock_store_simulator.dart';
import 'domain/models.dart';
import 'ui/components/jinawi_bottom_nav.dart';
import 'ui/jinawi_controller.dart';
import 'ui/screens/agent_workflow_screen.dart';
import 'ui/screens/analytics_screen.dart';
import 'ui/screens/auth_screen.dart';
import 'ui/screens/history_detail_screen.dart';
import 'ui/screens/history_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/ingredient_category_screen.dart';
import 'ui/screens/ingredient_stores_screen.dart';
import 'ui/screens/menu_recipes_screen.dart';
import 'ui/screens/notification_detail_screen.dart';
import 'ui/screens/notifications_screen.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/screens/procurement_screen.dart';
import 'ui/screens/quote_compare_screen.dart';
import 'ui/screens/recipe_detail_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/stock_screen.dart';
import 'ui/screens/store_chat_screen.dart';
import 'ui/theme/jinawi_theme.dart';
import 'ui/components/localized_text.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalSecrets.load();
  await LocalNotificationService.initialize();
  final auth = await JinawiStorage().loadAuthState();
  final initialRoute = !auth.onboardingDone
      ? '/onboarding'
      : (!auth.isLoggedIn ? '/login' : '/home');
  runApp(
    ChangeNotifierProvider(
      create: (_) => JinawiController(),
      child: JinawiApp(initialRoute: initialRoute),
    ),
  );
}

class JinawiApp extends StatefulWidget {
  final String initialRoute;

  const JinawiApp({super.key, this.initialRoute = '/home'});

  @override
  State<JinawiApp> createState() => _JinawiAppState();
}

class _JinawiAppState extends State<JinawiApp> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final List<String> _tabHistory = ['/home'];
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = _buildRouter();
  }

  void _navigateToTab(BuildContext context, String route) {
    if (_tabHistory.isEmpty || _tabHistory.last != route) {
      _tabHistory.add(route);
      if (_tabHistory.length > 25) {
        _tabHistory.removeAt(0);
      }
    }
    context.go(route);
  }

  GoRouter _buildRouter() {
    return GoRouter(
      initialLocation: widget.initialRoute,
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => OnboardingScreen(
            onFinished: () => context.go('/login'),
          ),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => LoginScreen(
            onLoginSuccess: () => context.go('/home'),
            onOpenRegister: () => context.push('/register'),
          ),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => RegisterScreen(
            onRegisterSuccess: () {
              context.read<JinawiController>().refreshProfileFromStorage();
              context.go('/home');
            },
            onBackToLogin: () => context.pop(),
          ),
        ),
        ShellRoute(
          builder: (context, state, child) {
            // Rebuild the shell (bottom navigation labels) when preferences
            // such as the active language change.
            context.watch<JinawiController>();
            final currentRoute = state.matchedLocation;
            if (_tabHistory.isEmpty) {
              _tabHistory.add(currentRoute);
            }
            return PopScope(
              canPop: _tabHistory.length <= 1,
              onPopInvokedWithResult: (didPop, _) {
                if (didPop) return;
                if (_tabHistory.length > 1) {
                  setState(() {
                    _tabHistory.removeLast();
                  });
                  context.go(_tabHistory.last);
                }
              },
              child: Scaffold(
                extendBody: true,
                body: child,
                bottomNavigationBar: JinawiBottomNav(
                  currentRoute: currentRoute,
                  onTabSelected: (tab) {
                    if (tab == JinawiTab.margin) {
                      context.push('/agent_workflow');
                    } else {
                      _navigateToTab(context, tab.route);
                    }
                  },
                ),
              ),
            );
          },
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) {
                final c = context.watch<JinawiController>();
                return HomeScreen(
                  controller: c,
                  onOpenAgentWorkflow: () => context.push('/agent_workflow'),
                  onOpenStoreChat: () => context.push('/store_chat'),
                  onOpenKitchenStock: () => context.push('/kitchen_stock'),
                  onOpenMenuRecipes: () => context.push('/menu_recipes'),
                  onOpenRecipeDetail: (r) =>
                      context.push('/recipe_detail/${r.id}'),
                  onOpenProcurement: () =>
                      _navigateToTab(context, '/procurement'),
                  onOpenNotifications: () => context.push('/notifications'),
                );
              },
            ),
            GoRoute(
              path: '/analytics',
              builder: (context, state) {
                final c = context.watch<JinawiController>();
                return AnalyticsScreen(
                  controller: c,
                  onOpenAgentWorkflow: () => context.push('/agent_workflow'),
                  onOpenNotifications: () => context.push('/notifications'),
                );
              },
            ),
            GoRoute(
              path: '/procurement',
              builder: (context, state) {
                final c = context.watch<JinawiController>();
                return ProcurementScreen(
                  controller: c,
                  onOpenCategory: (cat) => context.push(
                    '/ingredient_category/${cat?.id ?? 'all'}',
                  ),
                  onOpenIngredientStores: (item) =>
                      context.push('/ingredient_stores/${item.key}'),
                  onOpenCompare: () => context.push('/quote_compare'),
                  onOpenAgentWorkflow: () => context.push('/agent_workflow'),
                  onOpenNotifications: () => context.push('/notifications'),
                );
              },
            ),
            GoRoute(
              path: '/history',
              builder: (context, state) {
                final c = context.watch<JinawiController>();
                return HistoryScreen(
                  controller: c,
                  isTopLevelTab: true,
                  onBack: () => context.pop(),
                  onOpenNotifications: () => context.push('/notifications'),
                  onOpenOrderDetail: (order) =>
                      context.push('/history_detail/${order.id}'),
                );
              },
            ),
            GoRoute(
              path: '/settings',
              builder: (context, state) {
                final c = context.watch<JinawiController>();
                return SettingsScreen(
                  controller: c,
                  onOpenNotifications: () => context.push('/notifications'),
                  onOpenAgentWorkflow: () => context.push('/agent_workflow'),
                  onOpenHistory: () => _navigateToTab(context, '/history'),
                  onShowTutorial: () => context.push('/onboarding'),
                  onLogout: () async {
                    await JinawiStorage().setLoggedIn(loggedIn: false);
                    if (context.mounted) {
                      context.go('/login');
                    }
                  },
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: '/store_chat',
          builder: (context, state) => const StoreChatScreen(),
        ),
        GoRoute(
          path: '/kitchen_stock',
          builder: (context, state) {
            final c = context.watch<JinawiController>();
            return StockScreen(
              controller: c,
              onBack: () => context.pop(),
            );
          },
        ),
        GoRoute(
          path: '/history_detail/:orderId',
          builder: (context, state) {
            final c = context.watch<JinawiController>();
            final id = state.pathParameters['orderId'];
            final order = c.orderHistory.where((o) => o.id == id).firstOrNull ??
                c.orderHistory.first;
            return HistoryDetailScreen(
              order: order,
              onBack: () => context.pop(),
              onOpenAgentWorkflow: () => context.push('/agent_workflow'),
            );
          },
        ),
        GoRoute(
          path: '/menu_recipes',
          builder: (context, state) {
            final c = context.watch<JinawiController>();
            return MenuRecipesScreen(
              controller: c,
              onBack: () => context.pop(),
              onOpenRecipeDetail: (r) => context.push('/recipe_detail/${r.id}'),
            );
          },
        ),
        GoRoute(
          path: '/recipe_detail/:recipeId',
          builder: (context, state) {
            final c = context.watch<JinawiController>();
            final id = state.pathParameters['recipeId'];
            final recipe = c.recipes.where((r) => r.id == id).firstOrNull ??
                c.recipes.first;
            return RecipeDetailScreen(
              recipe: recipe,
              sellPricePerPortion:
                  recipe.sellPricePerPortion ?? c.profile.sellPricePerPortion,
              onBack: () => context.pop(),
              onSaveSellPrice: (price) =>
                  c.updateRecipeSellPrice(recipe.id, price),
              onEdit: () {
                c.startEditRecipe(recipe);
                context.push('/menu_recipes');
              },
              onDelete: () {
                c.deleteRecipe(recipe);
                context.pop();
              },
              onOrder: (portions) {
                c.orderRecipeQuickly(recipe, portions);
                context.push('/agent_workflow');
              },
            );
          },
        ),
        GoRoute(
          path: '/ingredient_category/:categoryId',
          builder: (context, state) {
            final catId = state.pathParameters['categoryId'];
            final initialCat = (catId == null || catId == 'all')
                ? null
                : IngredientCategory.fromName(catId);
            return IngredientCategoryScreen(
              initialCategory: initialCat,
              onBack: () => context.pop(),
              onOpenIngredientStores: (item) =>
                  context.push('/ingredient_stores/${item.key}'),
            );
          },
        ),
        GoRoute(
          path: '/ingredient_stores/:ingredientKey',
          builder: (context, state) {
            final c = context.watch<JinawiController>();
            final key = state.pathParameters['ingredientKey'];
            final item = MockStoreSimulator.catalogItems
                    .where((i) => i.key == key)
                    .firstOrNull ??
                MockStoreSimulator.catalogItems.first;
            return IngredientStoresScreen(
              item: item,
              deadlineHour: c.profile.deliveryDeadlineHour,
              onBack: () => context.pop(),
              onOpenAgentWorkflow: () => context.push('/agent_workflow'),
            );
          },
        ),
        GoRoute(
          path: '/agent_workflow',
          builder: (context, state) {
            final c = context.watch<JinawiController>();
            return AgentWorkflowScreen(
              controller: c,
              onBack: () => context.pop(),
              onOpenCompare: () => context.push('/quote_compare'),
            );
          },
        ),
        GoRoute(
          path: '/quote_compare',
          builder: (context, state) {
            final c = context.watch<JinawiController>();
            return QuoteCompareScreen(
              controller: c,
              onBack: () => context.pop(),
              onOpenAgentWorkflow: () => context.push('/agent_workflow'),
            );
          },
        ),
        GoRoute(
          path: '/notifications',
          builder: (context, state) {
            final c = context.watch<JinawiController>();
            return NotificationsScreen(
              controller: c,
              onBack: () => context.pop(),
              onOpenNotificationDetail: (n) =>
                  context.push('/notification_detail/${n.id}'),
            );
          },
        ),
        GoRoute(
          path: '/notification_detail/:notifId',
          builder: (context, state) {
            final c = context.watch<JinawiController>();
            final id = state.pathParameters['notifId'];
            final notif =
                c.notifications.where((n) => n.id == id).firstOrNull ??
                    c.notifications.first;
            return NotificationDetailScreen(
              notif: notif,
              onBack: () => context.pop(),
              onOpenIngredientStores: (key) =>
                  context.push('/ingredient_stores/$key'),
              onOpenAgentWorkflow: () => context.push('/agent_workflow'),
              onOpenHistory: () => _navigateToTab(context, '/history'),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<JinawiController>();
    final msg = controller.snackbarMessage;
    if (msg != null && msg.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _messengerKey.currentState
          ?..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(msg),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 76),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          );
        controller.clearSnackbar();
      });
    }

    return MaterialApp.router(
      title: 'Jinawi',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: JinawiTheme.light(),
      darkTheme: JinawiTheme.dark(),
      themeMode: controller.darkTheme ? ThemeMode.dark : ThemeMode.light,
      routerConfig: _router,
    );
  }
}
