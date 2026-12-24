package com.example.data

import android.content.Context
import androidx.room.Dao
import androidx.room.Database
import androidx.room.Entity
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.PrimaryKey
import androidx.room.Query
import androidx.room.Room
import androidx.room.RoomDatabase
import com.example.domain.ApprovalStatus
import com.example.domain.IngredientCategory
import com.example.domain.OrderRecord
import com.example.domain.PurchasedIngredient
import com.example.domain.Recipe
import com.example.domain.RecipeIngredient
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import org.json.JSONArray
import org.json.JSONObject

@Entity(tableName = "orders")
data class OrderEntity(
    @PrimaryKey val id: String,
    val idempotencyKey: String,
    val createdAtMillis: Long,
    val dateLabel: String,
    val menuName: String,
    val portions: Int,
    val storesSummary: String,
    val totalSpend: Long,
    val costPerPortion: Long,
    val costRatioPercent: Double,
    val statusName: String,
    val cartHashShort: String,
    val scenarioLabel: String,
    val purchasedItemsJson: String = "[]"
)

@Entity(tableName = "recipes")
data class RecipeEntity(
    @PrimaryKey val id: String,
    val menuName: String,
    val fixedCostPerPortion: Long,
    val ingredientsJson: String,
    val isAiCreated: Boolean = false,
    val updatedAtMillis: Long = System.currentTimeMillis()
)

@Dao
interface OrderDao {
    @Query("SELECT * FROM orders ORDER BY createdAtMillis DESC")
    fun observeAllOrders(): Flow<List<OrderEntity>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertOrder(entity: OrderEntity)

    @Query("SELECT COUNT(*) FROM orders")
    suspend fun countOrders(): Int
}

@Dao
interface RecipeDao {
    @Query("SELECT * FROM recipes ORDER BY updatedAtMillis DESC")
    fun observeAllRecipes(): Flow<List<RecipeEntity>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsertRecipe(entity: RecipeEntity)

    @Query("DELETE FROM recipes WHERE id = :id")
    suspend fun deleteRecipeById(id: String)

    @Query("SELECT COUNT(*) FROM recipes")
    suspend fun countRecipes(): Int
}

@Database(
    entities = [OrderEntity::class, RecipeEntity::class],
    version = 3,
    exportSchema = false
)
abstract class JinawiDatabase : RoomDatabase() {
    abstract fun orderDao(): OrderDao
    abstract fun recipeDao(): RecipeDao

    companion object {
        @Volatile
        private var INSTANCE: JinawiDatabase? = null

        fun getInstance(context: Context): JinawiDatabase {
            return INSTANCE ?: synchronized(this) {
                INSTANCE ?: Room.databaseBuilder(
                    context.applicationContext,
                    JinawiDatabase::class.java,
                    "jinawi_local.db"
                )
                    .fallbackToDestructiveMigration(dropAllTables = true)
                    .build()
                    .also { INSTANCE = it }
            }
        }
    }
}

class OrderRepository(private val orderDao: OrderDao) {
    val ordersFlow: Flow<List<OrderRecord>> = orderDao.observeAllOrders().map { entities ->
        entities.map { e ->
            OrderRecord(
                id = e.id,
                idempotencyKey = e.idempotencyKey,
                createdAtMillis = e.createdAtMillis,
                dateLabel = e.dateLabel,
                menuName = e.menuName,
                portions = e.portions,
                storesSummary = e.storesSummary,
                totalSpend = e.totalSpend,
                costPerPortion = e.costPerPortion,
                costRatioPercent = e.costRatioPercent,
                status = runCatching { ApprovalStatus.valueOf(e.statusName) }.getOrDefault(ApprovalStatus.CONFIRMED),
                cartHashShort = e.cartHashShort,
                scenarioLabel = e.scenarioLabel,
                purchasedItems = deserializePurchasedItems(e.purchasedItemsJson)
            )
        }
    }

    suspend fun ensureSeeded() {
        if (orderDao.countOrders() == 0) {
            MockStoreSimulator.seedOrders.forEach { save(it) }
        }
    }

    suspend fun save(record: OrderRecord) {
        orderDao.insertOrder(
            OrderEntity(
                id = record.id,
                idempotencyKey = record.idempotencyKey,
                createdAtMillis = record.createdAtMillis,
                dateLabel = record.dateLabel,
                menuName = record.menuName,
                portions = record.portions,
                storesSummary = record.storesSummary,
                totalSpend = record.totalSpend,
                costPerPortion = record.costPerPortion,
                costRatioPercent = record.costRatioPercent,
                statusName = record.status.name,
                cartHashShort = record.cartHashShort,
                scenarioLabel = record.scenarioLabel,
                purchasedItemsJson = serializePurchasedItems(record.purchasedItems)
            )
        )
    }

    private fun serializePurchasedItems(items: List<PurchasedIngredient>): String {
        val arr = JSONArray()
        items.forEach { item ->
            arr.put(
                JSONObject().apply {
                    put("name", item.name)
                    put("quantityText", item.quantityText)
                    put("storeName", item.storeName)
                    put("subtotal", item.subtotal)
                    put("formatNote", item.formatNote ?: "")
                }
            )
        }
        return arr.toString()
    }

    private fun deserializePurchasedItems(json: String): List<PurchasedIngredient> {
        return runCatching {
            val arr = JSONArray(json)
            (0 until arr.length()).mapNotNull { i ->
                val obj = arr.optJSONObject(i) ?: return@mapNotNull null
                val note = obj.optString("formatNote", "").takeIf { it.isNotBlank() }
                PurchasedIngredient(
                    name = obj.optString("name", "Bahan"),
                    quantityText = obj.optString("quantityText", "-"),
                    storeName = obj.optString("storeName", "-"),
                    subtotal = obj.optLong("subtotal", 0L),
                    formatNote = note
                )
            }
        }.getOrDefault(emptyList())
    }
}

class RecipeRepository(private val recipeDao: RecipeDao) {
    val recipesFlow: Flow<List<Recipe>> = recipeDao.observeAllRecipes().map { entities ->
        entities.map { e ->
            Recipe(
                id = e.id,
                menuName = e.menuName,
                fixedCostPerPortion = e.fixedCostPerPortion,
                ingredients = deserializeIngredients(e.ingredientsJson)
            )
        }
    }

    suspend fun ensureSeeded() {
        if (recipeDao.countRecipes() == 0) {
            MockStoreSimulator.defaultRecipes.forEachIndexed { idx, recipe ->
                save(recipe, isAiCreated = false, timestampOverride = System.currentTimeMillis() - idx * 1000L)
            }
        }
    }

    suspend fun save(recipe: Recipe, isAiCreated: Boolean = false, timestampOverride: Long? = null) {
        recipeDao.upsertRecipe(
            RecipeEntity(
                id = recipe.id,
                menuName = recipe.menuName,
                fixedCostPerPortion = recipe.fixedCostPerPortion,
                ingredientsJson = serializeIngredients(recipe.ingredients),
                isAiCreated = isAiCreated,
                updatedAtMillis = timestampOverride ?: System.currentTimeMillis()
            )
        )
    }

    suspend fun delete(recipeId: String) {
        recipeDao.deleteRecipeById(recipeId)
    }

    private fun serializeIngredients(items: List<RecipeIngredient>): String {
        val arr = JSONArray()
        items.forEach { ing ->
            arr.put(
                JSONObject().apply {
                    put("key", ing.key)
                    put("displayName", ing.displayName)
                    put("category", ing.category.name)
                    put("gramsPerPortion", ing.gramsPerPortion)
                }
            )
        }
        return arr.toString()
    }

    private fun deserializeIngredients(json: String): List<RecipeIngredient> {
        return runCatching {
            val arr = JSONArray(json)
            (0 until arr.length()).mapNotNull { i ->
                val obj = arr.optJSONObject(i) ?: return@mapNotNull null
                val catName = obj.optString("category", IngredientCategory.LAINNYA.name)
                val cat = runCatching { IngredientCategory.valueOf(catName) }
                    .getOrDefault(IngredientCategory.LAINNYA)
                RecipeIngredient(
                    key = obj.optString("key", "bahan_$i"),
                    displayName = obj.optString("displayName", "Bahan"),
                    category = cat,
                    gramsPerPortion = obj.optDouble("gramsPerPortion", 10.0)
                )
            }
        }.getOrDefault(emptyList())
    }
}
