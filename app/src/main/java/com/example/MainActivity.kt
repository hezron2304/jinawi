package com.example

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.animation.AnimatedContentTransitionScope
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import com.example.data.MockStoreSimulator
import com.example.domain.IngredientCategory
import com.example.firebase.configureAppCheck
import com.example.ui.JinawiViewModel
import com.example.ui.components.JinawiBottomNav
import com.example.ui.components.JinawiTab
import com.example.ui.screens.AgentWorkflowScreen
import com.example.ui.screens.AnalyticsScreen
import com.example.ui.screens.HistoryDetailScreen
import com.example.ui.screens.HistoryScreen
import com.example.ui.screens.HomeScreen
import com.example.ui.screens.IngredientCategoryScreen
import com.example.ui.screens.IngredientStoresScreen
import com.example.ui.screens.MenuRecipesScreen
import com.example.ui.screens.NotificationDetailScreen
import com.example.ui.screens.NotificationsScreen
import com.example.ui.screens.ProcurementScreen
import com.example.ui.screens.QuoteCompareScreen
import com.example.ui.screens.RecipeDetailScreen
import com.example.ui.screens.SettingsScreen
import com.example.ui.theme.JinawiTheme

object JinawiRoutes {
    const val HOME = "home"
    const val ANALYTICS = "analytics"
    const val PROCUREMENT = "procurement"
    const val HISTORY = "history"
    const val HISTORY_DETAIL = "history_detail/{orderId}"
    fun historyDetail(orderId: String) = "history_detail/$orderId"
    const val SETTINGS = "settings"
    const val MENU_RECIPES = "menu_recipes"
    const val RECIPE_DETAIL = "recipe_detail/{recipeId}"
    fun recipeDetail(recipeId: String) = "recipe_detail/$recipeId"
    const val INGREDIENT_CATEGORY = "ingredient_category/{categoryId}"
    fun ingredientCategory(categoryId: String) = "ingredient_category/$categoryId"
    const val INGREDIENT_STORES = "ingredient_stores/{ingredientKey}"
    fun ingredientStores(ingredientKey: String) = "ingredient_stores/$ingredientKey"
    const val AGENT_WORKFLOW = "agent_workflow"
    const val QUOTE_COMPARE = "quote_compare"
    const val NOTIFICATIONS = "notifications"
    const val NOTIFICATION_DETAIL = "notification_detail/{notifId}"
    fun notificationDetail(notifId: String) = "notification_detail/$notifId"
}

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Step 1: Configure Firebase App Check with launch intent BEFORE Compose UI or ViewModels.
        configureAppCheck(this, intent)

        enableEdgeToEdge()

        setContent {
            val viewModel: JinawiViewModel = viewModel()
            val state by viewModel.uiState.collectAsStateWithLifecycle()

            JinawiTheme(darkTheme = state.darkTheme) {
                JinawiAppScaffold(viewModel = viewModel)
            }
        }
    }
}

@Composable
private fun JinawiAppScaffold(viewModel: JinawiViewModel) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()
    val navController = rememberNavController()
    val backStackEntry by navController.currentBackStackEntryAsState()
    val currentRoute = backStackEntry?.destination?.route
    val snackbarHostState = remember { SnackbarHostState() }

    val mainRoutes = remember {
        setOf(
            JinawiRoutes.HOME,
            JinawiRoutes.ANALYTICS,
            JinawiRoutes.PROCUREMENT,
            JinawiRoutes.HISTORY,
            JinawiRoutes.SETTINGS
        )
    }

    LaunchedEffect(state.snackbarMessage) {
        val msg = state.snackbarMessage
        if (!msg.isNullOrBlank()) {
            snackbarHostState.showSnackbar(msg)
            viewModel.clearSnackbar()
        }
    }

    Scaffold(
        modifier = Modifier.fillMaxSize(),
        snackbarHost = { SnackbarHost(hostState = snackbarHostState) },
        bottomBar = {
            if (currentRoute in mainRoutes) {
                JinawiBottomNav(
                    currentRoute = currentRoute,
                    onTabSelected = { tab: JinawiTab ->
                        navController.navigate(tab.route) {
                            popUpTo(JinawiRoutes.HOME) { saveState = true }
                            launchSingleTop = true
                            restoreState = true
                        }
                    }
                )
            }
        }
    ) { innerPadding ->
        NavHost(
            navController = navController,
            startDestination = JinawiRoutes.HOME,
            enterTransition = { fadeIn(animationSpec = tween(220)) },
            exitTransition = { fadeOut(animationSpec = tween(180)) },
            popEnterTransition = { fadeIn(animationSpec = tween(220)) },
            popExitTransition = { fadeOut(animationSpec = tween(180)) }
        ) {
            composable(JinawiRoutes.HOME) {
                HomeScreen(
                    state = state,
                    onPromptChange = viewModel::updateOrderPrompt,
                    onSubmitPrompt = { viewModel.runProcurementFromPrompt() },
                    onOpenAgentWorkflow = { navController.navigate(JinawiRoutes.AGENT_WORKFLOW) },
                    onOpenCompare = { navController.navigate(JinawiRoutes.QUOTE_COMPARE) },
                    onOpenMenuRecipes = { navController.navigate(JinawiRoutes.MENU_RECIPES) },
                    onOpenRecipeDetail = { recipe ->
                        navController.navigate(JinawiRoutes.recipeDetail(recipe.id))
                    },
                    onOpenProcurement = {
                        navController.navigate(JinawiRoutes.PROCUREMENT) {
                            popUpTo(JinawiRoutes.HOME) { saveState = true }
                            launchSingleTop = true
                            restoreState = true
                        }
                    },
                    onOpenNotifications = { navController.navigate(JinawiRoutes.NOTIFICATIONS) },
                    contentPadding = innerPadding
                )
            }

            composable(JinawiRoutes.PROCUREMENT) {
                ProcurementScreen(
                    state = state,
                    onSearchChange = viewModel::updateSearchQuery,
                    onOpenCategory = { cat ->
                        navController.navigate(JinawiRoutes.ingredientCategory(cat?.id ?: "all"))
                    },
                    onOpenIngredientStores = { item ->
                        navController.navigate(JinawiRoutes.ingredientStores(item.key))
                    },
                    onOpenCompare = { navController.navigate(JinawiRoutes.QUOTE_COMPARE) },
                    onOpenAgentWorkflow = { navController.navigate(JinawiRoutes.AGENT_WORKFLOW) },
                    onOpenNotifications = { navController.navigate(JinawiRoutes.NOTIFICATIONS) },
                    contentPadding = innerPadding
                )
            }

            composable(
                route = JinawiRoutes.INGREDIENT_CATEGORY,
                enterTransition = {
                    slideIntoContainer(AnimatedContentTransitionScope.SlideDirection.Start, tween(260)) + fadeIn()
                },
                popExitTransition = {
                    slideOutOfContainer(AnimatedContentTransitionScope.SlideDirection.End, tween(240)) + fadeOut()
                }
            ) { entry ->
                val catId = entry.arguments?.getString("categoryId")
                val initialCategory = if (catId == null || catId == "all") null
                else IngredientCategory.entries.firstOrNull { it.id == catId }
                IngredientCategoryScreen(
                    initialCategory = initialCategory,
                    onBack = { navController.popBackStack() },
                    onOpenIngredientStores = { item ->
                        navController.navigate(JinawiRoutes.ingredientStores(item.key))
                    },
                    contentPadding = innerPadding
                )
            }

            composable(
                route = JinawiRoutes.INGREDIENT_STORES,
                enterTransition = {
                    slideIntoContainer(AnimatedContentTransitionScope.SlideDirection.Start, tween(260)) + fadeIn()
                },
                popExitTransition = {
                    slideOutOfContainer(AnimatedContentTransitionScope.SlideDirection.End, tween(240)) + fadeOut()
                }
            ) { entry ->
                val key = entry.arguments?.getString("ingredientKey")
                val item = MockStoreSimulator.catalogItems.firstOrNull { it.key == key }
                    ?: MockStoreSimulator.catalogItems.first()
                IngredientStoresScreen(
                    item = item,
                    deadlineHour = state.profile.deliveryDeadlineHour,
                    onBack = { navController.popBackStack() },
                    onOpenAgentWorkflow = { navController.navigate(JinawiRoutes.AGENT_WORKFLOW) },
                    contentPadding = innerPadding
                )
            }

            composable(JinawiRoutes.ANALYTICS) {
                AnalyticsScreen(
                    state = state,
                    onSelectRange = viewModel::selectAnalyticsRange,
                    onOpenAgentWorkflow = { navController.navigate(JinawiRoutes.AGENT_WORKFLOW) },
                    onRequestAiRecommendation = viewModel::requestAiRecommendation,
                    onOpenNotifications = { navController.navigate(JinawiRoutes.NOTIFICATIONS) },
                    contentPadding = innerPadding
                )
            }

            composable(JinawiRoutes.SETTINGS) {
                SettingsScreen(
                    state = state,
                    onToggleDarkTheme = viewModel::setDarkTheme,
                    onSelectLanguage = viewModel::setLanguage,
                    onToggleNotifications = viewModel::setNotificationsEnabled,
                    onSaveBusinessSettings = viewModel::updateBusinessSettings,
                    onOpenNotifications = { navController.navigate(JinawiRoutes.NOTIFICATIONS) },
                    onOpenAgentWorkflow = { navController.navigate(JinawiRoutes.AGENT_WORKFLOW) },
                    onOpenHistory = { navController.navigate(JinawiRoutes.HISTORY) },
                    contentPadding = innerPadding
                )
            }

            composable(
                route = JinawiRoutes.MENU_RECIPES,
                enterTransition = {
                    slideIntoContainer(AnimatedContentTransitionScope.SlideDirection.Start, tween(260)) + fadeIn()
                },
                popExitTransition = {
                    slideOutOfContainer(AnimatedContentTransitionScope.SlideDirection.End, tween(240)) + fadeOut()
                }
            ) {
                MenuRecipesScreen(
                    state = state,
                    viewModel = viewModel,
                    onBack = { navController.popBackStack() },
                    onOpenRecipeDetail = { recipe ->
                        navController.navigate(JinawiRoutes.recipeDetail(recipe.id))
                    },
                    contentPadding = innerPadding
                )
            }

            composable(
                route = JinawiRoutes.RECIPE_DETAIL,
                enterTransition = {
                    slideIntoContainer(AnimatedContentTransitionScope.SlideDirection.Start, tween(260)) + fadeIn()
                },
                popExitTransition = {
                    slideOutOfContainer(AnimatedContentTransitionScope.SlideDirection.End, tween(240)) + fadeOut()
                }
            ) { entry ->
                val recipeId = entry.arguments?.getString("recipeId")
                val recipe = state.recipes.firstOrNull { it.id == recipeId } ?: state.recipes.first()
                RecipeDetailScreen(
                    recipe = recipe,
                    sellPricePerPortion = state.profile.sellPricePerPortion,
                    onBack = { navController.popBackStack() },
                    onEdit = {
                        viewModel.startEditRecipe(recipe)
                        navController.navigate(JinawiRoutes.MENU_RECIPES) {
                            launchSingleTop = true
                        }
                    },
                    onDelete = {
                        viewModel.deleteRecipe(recipe)
                        navController.popBackStack()
                    },
                    onOrder = { portions ->
                        viewModel.orderRecipeQuickly(recipe, portions)
                        navController.navigate(JinawiRoutes.AGENT_WORKFLOW)
                    },
                    contentPadding = innerPadding
                )
            }

            composable(
                route = JinawiRoutes.AGENT_WORKFLOW,
                enterTransition = {
                    slideIntoContainer(AnimatedContentTransitionScope.SlideDirection.Start, tween(260)) + fadeIn()
                },
                popExitTransition = {
                    slideOutOfContainer(AnimatedContentTransitionScope.SlideDirection.End, tween(240)) + fadeOut()
                }
            ) {
                AgentWorkflowScreen(
                    state = state,
                    viewModel = viewModel,
                    onBack = { navController.popBackStack() },
                    onOpenCompare = { navController.navigate(JinawiRoutes.QUOTE_COMPARE) },
                    contentPadding = innerPadding
                )
            }

            composable(
                route = JinawiRoutes.QUOTE_COMPARE,
                enterTransition = {
                    slideIntoContainer(AnimatedContentTransitionScope.SlideDirection.Start, tween(260)) + fadeIn()
                },
                popExitTransition = {
                    slideOutOfContainer(AnimatedContentTransitionScope.SlideDirection.End, tween(240)) + fadeOut()
                }
            ) {
                QuoteCompareScreen(
                    state = state,
                    onUpdateWeights = viewModel::updatePriorityWeights,
                    onOpenAgentWorkflow = { navController.navigate(JinawiRoutes.AGENT_WORKFLOW) },
                    onBack = { navController.popBackStack() },
                    contentPadding = innerPadding
                )
            }

            composable(JinawiRoutes.HISTORY) {
                HistoryScreen(
                    state = state,
                    onBack = { navController.popBackStack() },
                    isTopLevelTab = true,
                    onOpenNotifications = { navController.navigate(JinawiRoutes.NOTIFICATIONS) },
                    onOpenOrderDetail = { order ->
                        navController.navigate(JinawiRoutes.historyDetail(order.id))
                    },
                    contentPadding = innerPadding
                )
            }

            composable(
                route = JinawiRoutes.HISTORY_DETAIL,
                enterTransition = {
                    slideIntoContainer(AnimatedContentTransitionScope.SlideDirection.Start, tween(260)) + fadeIn()
                },
                popExitTransition = {
                    slideOutOfContainer(AnimatedContentTransitionScope.SlideDirection.End, tween(240)) + fadeOut()
                }
            ) { entry ->
                val orderId = entry.arguments?.getString("orderId")
                val order = state.orderHistory.firstOrNull { it.id == orderId }
                    ?: state.orderHistory.firstOrNull()
                if (order != null) {
                    HistoryDetailScreen(
                        order = order,
                        onBack = { navController.popBackStack() },
                        onOpenAgentWorkflow = { navController.navigate(JinawiRoutes.AGENT_WORKFLOW) },
                        contentPadding = innerPadding
                    )
                }
            }

            composable(
                route = JinawiRoutes.NOTIFICATIONS,
                enterTransition = {
                    slideIntoContainer(AnimatedContentTransitionScope.SlideDirection.Start, tween(260)) + fadeIn()
                },
                popExitTransition = {
                    slideOutOfContainer(AnimatedContentTransitionScope.SlideDirection.End, tween(240)) + fadeOut()
                }
            ) {
                NotificationsScreen(
                    state = state,
                    onMarkAllRead = viewModel::markAllNotificationsRead,
                    onMarkRead = viewModel::markNotificationRead,
                    onOpenNotificationDetail = { notif ->
                        navController.navigate(JinawiRoutes.notificationDetail(notif.id))
                    },
                    onBack = { navController.popBackStack() },
                    contentPadding = innerPadding
                )
            }

            composable(
                route = JinawiRoutes.NOTIFICATION_DETAIL,
                enterTransition = {
                    slideIntoContainer(AnimatedContentTransitionScope.SlideDirection.Start, tween(260)) + fadeIn()
                },
                popExitTransition = {
                    slideOutOfContainer(AnimatedContentTransitionScope.SlideDirection.End, tween(240)) + fadeOut()
                }
            ) { entry ->
                val notifId = entry.arguments?.getString("notifId")
                val notif = state.notifications.firstOrNull { it.id == notifId }
                    ?: state.notifications.firstOrNull()
                if (notif != null) {
                    NotificationDetailScreen(
                        notif = notif,
                        onBack = { navController.popBackStack() },
                        onOpenIngredientStores = { key ->
                            navController.navigate(JinawiRoutes.ingredientStores(key))
                        },
                        onOpenAgentWorkflow = { navController.navigate(JinawiRoutes.AGENT_WORKFLOW) },
                        onOpenHistory = {
                            navController.navigate(JinawiRoutes.HISTORY) {
                                popUpTo(JinawiRoutes.HOME) { saveState = true }
                                launchSingleTop = true
                                restoreState = true
                            }
                        },
                        contentPadding = innerPadding
                    )
                }
            }
        }
    }
}
