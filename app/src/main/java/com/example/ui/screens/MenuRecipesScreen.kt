package com.example.ui.screens

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.scaleOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.ArrowBack
import androidx.compose.material.icons.automirrored.rounded.ArrowForward
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material.icons.rounded.AutoAwesome
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.Close
import androidx.compose.material.icons.rounded.DeleteOutline
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.Save
import androidx.compose.material.icons.rounded.VerifiedUser
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ExtendedFloatingActionButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.FloatingActionButtonDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.domain.DeterministicEngine
import com.example.domain.IngredientCategory
import com.example.domain.Recipe
import com.example.ui.DraftIngredientRow
import com.example.ui.JinawiUiState
import com.example.ui.JinawiViewModel
import com.example.ui.components.SubScreenTopBar
import com.example.ui.components.formatRupiah
import com.example.ui.components.recipeImageRes
import com.example.ui.theme.EmeraldDark
import com.example.ui.theme.GoldTertiary

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MenuRecipesScreen(
    state: JinawiUiState,
    viewModel: JinawiViewModel,
    onBack: () -> Unit,
    onOpenRecipeDetail: (Recipe) -> Unit,
    contentPadding: PaddingValues = PaddingValues()
) {
    val draft = state.draftRecipeState
    var showAiSheet by rememberSaveable { mutableStateOf(false) }
    val isSheetOpen = showAiSheet || draft.isEditorVisible
    val recipeRows = remember(state.recipes) { state.recipes.chunked(2) }

    // Once the editor takes over, clear showAiSheet so saving or closing dismisses the sheet cleanly.
    LaunchedEffect(draft.isEditorVisible) {
        if (draft.isEditorVisible) {
            showAiSheet = false
        }
    }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
    ) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(top = contentPadding.calculateTopPadding())
        ) {
            SubScreenTopBar(
                title = "Menu & Resep",
                subtitle = "Setup sekali • agen otomatis hitung kebutuhan belanja",
                onBack = onBack
            )

            LazyColumn(
                modifier = Modifier.fillMaxSize(),
                contentPadding = PaddingValues(
                    start = 16.dp,
                    end = 16.dp,
                    top = 6.dp,
                    bottom = contentPadding.calculateBottomPadding() + 92.dp
                ),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                // Saved Recipes Header (always cleanly at the top)
                item {
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 4.dp, vertical = 2.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = "Menu Tersimpan (${state.recipes.size})",
                            style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.ExtraBold),
                            color = MaterialTheme.colorScheme.onBackground
                        )
                        Text(
                            text = "Ketuk kartu untuk resep",
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }

                // 2-Column Food Menu Grid
                items(
                    items = recipeRows,
                    key = { pair -> pair.joinToString("_") { it.id } }
                ) { rowRecipes ->
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        rowRecipes.forEach { recipe ->
                            FoodMenuGridCard(
                                recipe = recipe,
                                onClick = { onOpenRecipeDetail(recipe) },
                                modifier = Modifier.weight(1f)
                            )
                        }
                        if (rowRecipes.size == 1) {
                            Spacer(modifier = Modifier.weight(1f))
                        }
                    }
                }
            }
        }

        // Compact bottom-right FAB to open the AI / Manual Recipe sheet
        AnimatedVisibility(
            visible = !isSheetOpen,
            enter = fadeIn() + scaleIn(initialScale = 0.85f),
            exit = fadeOut() + scaleOut(targetScale = 0.85f),
            modifier = Modifier
                .align(Alignment.BottomEnd)
                .padding(
                    end = 20.dp,
                    bottom = contentPadding.calculateBottomPadding() + 20.dp
                )
        ) {
            ExtendedFloatingActionButton(
                onClick = { showAiSheet = true },
                shape = RoundedCornerShape(50),
                containerColor = MaterialTheme.colorScheme.primary,
                contentColor = MaterialTheme.colorScheme.onPrimary,
                elevation = FloatingActionButtonDefaults.elevation(
                    defaultElevation = 6.dp,
                    pressedElevation = 10.dp
                ),
                icon = {
                    Icon(
                        imageVector = Icons.Rounded.AutoAwesome,
                        contentDescription = null,
                        modifier = Modifier.size(19.dp)
                    )
                },
                text = {
                    Text(
                        text = "Draf AI",
                        style = MaterialTheme.typography.labelLarge.copy(fontWeight = FontWeight.Bold)
                    )
                },
                modifier = Modifier
                    .height(50.dp)
                    .testTag("open_ai_recipe_fab")
            )
        }

        // Unified Modal Bottom Sheet: switches smoothly between AI Prompt & Manual/Draft Editor
        if (isSheetOpen) {
            val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
            ModalBottomSheet(
                onDismissRequest = {
                    if (!draft.isDrafting) {
                        showAiSheet = false
                        if (draft.isEditorVisible) {
                            viewModel.closeDraftRecipeEditor()
                        }
                    }
                },
                sheetState = sheetState,
                shape = RoundedCornerShape(topStart = 28.dp, topEnd = 28.dp),
                containerColor = MaterialTheme.colorScheme.surface
            ) {
                AnimatedContent(
                    targetState = draft.isEditorVisible,
                    transitionSpec = { fadeIn() togetherWith fadeOut() },
                    label = "recipe_sheet_content"
                ) { showingEditor ->
                    if (!showingEditor) {
                        AiRecipePromptSheetContent(
                            promptInput = draft.promptInput,
                            isDrafting = draft.isDrafting,
                            errorMessage = draft.errorMessage,
                            bottomPadding = contentPadding.calculateBottomPadding() + 24.dp,
                            onPromptChange = viewModel::updateDraftMenuPrompt,
                            onSubmitAi = viewModel::requestAiRecipeDraft,
                            onStartManual = viewModel::startBlankRecipeEditor
                        )
                    } else {
                        RecipeEditorSheetContent(
                            state = state,
                            viewModel = viewModel,
                            bottomPadding = contentPadding.calculateBottomPadding() + 20.dp,
                            onBackToPrompt = if (draft.editingRecipeId == null) {
                                {
                                    viewModel.closeDraftRecipeEditor()
                                    showAiSheet = true
                                }
                            } else {
                                null
                            },
                            onClose = {
                                showAiSheet = false
                                viewModel.closeDraftRecipeEditor()
                            }
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun jinawiOutlinedFieldColors() = OutlinedTextFieldDefaults.colors(
    unfocusedBorderColor = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.28f),
    focusedBorderColor = MaterialTheme.colorScheme.primary,
    unfocusedContainerColor = MaterialTheme.colorScheme.surface,
    focusedContainerColor = MaterialTheme.colorScheme.surface
)

@Composable
private fun AiRecipePromptSheetContent(
    promptInput: String,
    isDrafting: Boolean,
    errorMessage: String?,
    bottomPadding: androidx.compose.ui.unit.Dp,
    onPromptChange: (String) -> Unit,
    onSubmitAi: () -> Unit,
    onStartManual: () -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .imePadding()
            .padding(horizontal = 20.dp)
            .padding(bottom = bottomPadding),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Box(
                modifier = Modifier
                    .size(42.dp)
                    .clip(CircleShape)
                    .background(MaterialTheme.colorScheme.primaryContainer),
                contentAlignment = Alignment.Center
            ) {
                Icon(
                    imageVector = Icons.Rounded.AutoAwesome,
                    contentDescription = null,
                    tint = MaterialTheme.colorScheme.primary,
                    modifier = Modifier.size(21.dp)
                )
            }
            Spacer(modifier = Modifier.width(12.dp))
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = "Tambah Menu dengan Draf AI",
                    style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.ExtraBold)
                )
                Text(
                    text = "Ketik nama makanan, lalu koreksi takarannya",
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        }

        OutlinedTextField(
            value = promptInput,
            onValueChange = onPromptChange,
            placeholder = { Text("Contoh: Nasi Goreng, Soto Ayam, Mie Goreng") },
            singleLine = true,
            shape = RoundedCornerShape(16.dp),
            colors = jinawiOutlinedFieldColors(),
            modifier = Modifier
                .fillMaxWidth()
                .testTag("draft_recipe_prompt_input")
        )

        errorMessage?.let { err ->
            Text(
                text = err,
                style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.SemiBold),
                color = MaterialTheme.colorScheme.error
            )
        }

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            Button(
                onClick = onSubmitAi,
                enabled = !isDrafting,
                shape = RoundedCornerShape(50),
                modifier = Modifier
                    .weight(1f)
                    .height(48.dp)
                    .testTag("draft_recipe_ai_button")
            ) {
                if (isDrafting) {
                    CircularProgressIndicator(
                        color = MaterialTheme.colorScheme.onPrimary,
                        strokeWidth = 2.dp,
                        modifier = Modifier.size(18.dp)
                    )
                } else {
                    Icon(
                        Icons.Rounded.AutoAwesome,
                        contentDescription = null,
                        modifier = Modifier.size(18.dp)
                    )
                }
                Spacer(modifier = Modifier.width(6.dp))
                Text(if (isDrafting) "Menyusun..." else "Susun Draf AI")
            }
            OutlinedButton(
                onClick = onStartManual,
                enabled = !isDrafting,
                shape = RoundedCornerShape(50),
                border = BorderStroke(1.dp, MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.3f)),
                modifier = Modifier
                    .height(48.dp)
                    .testTag("draft_recipe_manual_button")
            ) {
                Icon(Icons.Rounded.Add, contentDescription = null, modifier = Modifier.size(18.dp))
                Spacer(modifier = Modifier.width(4.dp))
                Text("Manual")
            }
        }
    }
}

@Composable
private fun RecipeEditorSheetContent(
    state: JinawiUiState,
    viewModel: JinawiViewModel,
    bottomPadding: androidx.compose.ui.unit.Dp,
    onBackToPrompt: (() -> Unit)?,
    onClose: () -> Unit
) {
    val draft = state.draftRecipeState

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .imePadding()
            .padding(horizontal = 20.dp)
            .padding(bottom = bottomPadding)
    ) {
        // Sheet Header
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                if (onBackToPrompt != null) {
                    IconButton(onClick = onBackToPrompt) {
                        Icon(
                            Icons.AutoMirrored.Rounded.ArrowBack,
                            contentDescription = "Kembali ke Draf AI"
                        )
                    }
                }
                Text(
                    text = if (draft.editingRecipeId != null) "Ubah Resep" else "Koreksi Draf Resep",
                    style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.ExtraBold),
                    color = MaterialTheme.colorScheme.primary
                )
                Spacer(modifier = Modifier.width(6.dp))
                Surface(
                    shape = RoundedCornerShape(6.dp),
                    color = GoldTertiary.copy(alpha = 0.28f)
                ) {
                    Text(
                        text = "L2",
                        style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                        modifier = Modifier.padding(horizontal = 6.dp, vertical = 2.dp)
                    )
                }
            }
            IconButton(onClick = onClose) {
                Icon(Icons.Rounded.Close, contentDescription = "Tutup editor")
            }
        }

        // Scrollable editor form
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .weight(1f, fill = false)
                .verticalScroll(rememberScrollState()),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            draft.aiNote?.let { note ->
                Surface(
                    shape = RoundedCornerShape(12.dp),
                    color = MaterialTheme.colorScheme.secondaryContainer.copy(alpha = 0.85f)
                ) {
                    Row(
                        modifier = Modifier.padding(horizontal = 10.dp, vertical = 8.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(
                            Icons.Rounded.Info,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.primary,
                            modifier = Modifier.size(16.dp)
                        )
                        Spacer(modifier = Modifier.width(8.dp))
                        Text(
                            text = note,
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSecondaryContainer
                        )
                    }
                }
            }

            OutlinedTextField(
                value = draft.menuName,
                onValueChange = viewModel::updateDraftMenuName,
                label = { Text("Nama Menu") },
                singleLine = true,
                colors = jinawiOutlinedFieldColors(),
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("editor_menu_name_input"),
                shape = RoundedCornerShape(14.dp)
            )

            OutlinedTextField(
                value = draft.fixedCostText,
                onValueChange = viewModel::updateDraftFixedCost,
                label = { Text("Biaya tetap bumbu/kemasan/porsi (Rp)") },
                singleLine = true,
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                colors = jinawiOutlinedFieldColors(),
                modifier = Modifier
                    .fillMaxWidth()
                    .testTag("editor_fixed_cost_input"),
                shape = RoundedCornerShape(14.dp)
            )

            HorizontalDivider(color = MaterialTheme.colorScheme.outline.copy(alpha = 0.6f))
            Row(
                modifier = Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Text(
                    text = "Daftar Bahan per 1 Porsi",
                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                )
                TextButton(
                    onClick = viewModel::addDraftIngredientRow,
                    modifier = Modifier.testTag("editor_add_ingredient_button")
                ) {
                    Icon(Icons.Rounded.Add, contentDescription = null, modifier = Modifier.size(16.dp))
                    Spacer(modifier = Modifier.width(4.dp))
                    Text("Tambah Bahan")
                }
            }

            draft.ingredients.forEach { row ->
                DraftIngredientEditorRow(
                    row = row,
                    onNameChange = { viewModel.updateDraftIngredientRow(row.id, name = it) },
                    onCategoryChange = { viewModel.updateDraftIngredientRow(row.id, category = it) },
                    onGramsChange = { viewModel.updateDraftIngredientRow(row.id, gramsText = it) },
                    onRemove = { viewModel.removeDraftIngredientRow(row.id) }
                )
            }

            draft.errorMessage?.let { err ->
                Text(
                    text = err,
                    style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.SemiBold),
                    color = MaterialTheme.colorScheme.error
                )
            }

            Spacer(modifier = Modifier.height(4.dp))
        }

        Spacer(modifier = Modifier.height(10.dp))

        // Sticky save CTA at the bottom of the sheet
        Button(
            onClick = viewModel::saveDraftRecipe,
            shape = RoundedCornerShape(50),
            modifier = Modifier
                .fillMaxWidth()
                .height(50.dp)
                .testTag("save_recipe_l2_button")
        ) {
            Icon(Icons.Rounded.Save, contentDescription = null, modifier = Modifier.size(18.dp))
            Spacer(modifier = Modifier.width(8.dp))
            Text(
                text = "Simpan ke Daftar Menu (L2)",
                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
            )
        }
    }
}

@Composable
private fun DraftIngredientEditorRow(
    row: DraftIngredientRow,
    onNameChange: (String) -> Unit,
    onCategoryChange: (IngredientCategory) -> Unit,
    onGramsChange: (String) -> Unit,
    onRemove: () -> Unit
) {
    Surface(
        shape = RoundedCornerShape(16.dp),
        color = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.45f),
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.8f))
    ) {
        Column(modifier = Modifier.padding(10.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                OutlinedTextField(
                    value = row.name,
                    onValueChange = onNameChange,
                    placeholder = { Text("Nama bahan") },
                    singleLine = true,
                    shape = RoundedCornerShape(12.dp),
                    colors = jinawiOutlinedFieldColors(),
                    modifier = Modifier.weight(1.6f)
                )
                OutlinedTextField(
                    value = row.gramsText,
                    onValueChange = onGramsChange,
                    label = { Text("gram") },
                    singleLine = true,
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                    shape = RoundedCornerShape(12.dp),
                    colors = jinawiOutlinedFieldColors(),
                    modifier = Modifier.weight(0.8f)
                )
                IconButton(onClick = onRemove) {
                    Icon(
                        Icons.Rounded.DeleteOutline,
                        contentDescription = "Hapus bahan",
                        tint = MaterialTheme.colorScheme.error
                    )
                }
            }

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(
                    modifier = Modifier
                        .weight(1f)
                        .horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    IngredientCategory.entries.forEach { cat ->
                        FilterChip(
                            selected = row.category == cat,
                            onClick = { onCategoryChange(cat) },
                            label = { Text(cat.label, fontSize = 10.5.sp) },
                            border = FilterChipDefaults.filterChipBorder(
                                enabled = true,
                                selected = row.category == cat,
                                borderColor = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.28f)
                            )
                        )
                    }
                }
                Spacer(modifier = Modifier.width(6.dp))
                if (row.name.isNotBlank()) {
                    val hasRef = row.hasPriceBandRef
                    Surface(
                        shape = RoundedCornerShape(50),
                        color = if (hasRef) MaterialTheme.colorScheme.primaryContainer else GoldTertiary.copy(alpha = 0.25f)
                    ) {
                        Text(
                            text = if (hasRef) "Pita rujukan" else "Tanpa rujukan",
                            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.SemiBold),
                            color = if (hasRef) MaterialTheme.colorScheme.primary else Color(0xFF7A5600),
                            modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp)
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun FoodMenuGridCard(
    recipe: Recipe,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val refCount = recipe.ingredients.count { DeterministicEngine.hasReferencePriceBand(it.key) }
    val unrefCount = recipe.ingredients.size - refCount

    Card(
        modifier = modifier
            .fillMaxWidth()
            .clickable(onClick = onClick)
            .testTag("menu_photo_card_${recipe.id}"),
        shape = RoundedCornerShape(20.dp),
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline.copy(alpha = 0.65f)),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp)
    ) {
        Column {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(126.dp)
            ) {
                Image(
                    painter = painterResource(id = recipeImageRes(recipe)),
                    contentDescription = recipe.menuName,
                    modifier = Modifier.fillMaxSize(),
                    contentScale = ContentScale.Crop
                )
                Box(
                    modifier = Modifier
                        .fillMaxSize()
                        .background(
                            Brush.verticalGradient(
                                0.0f to Color.Transparent,
                                0.65f to Color.Transparent,
                                1.0f to Color.Black.copy(alpha = 0.36f)
                            )
                        )
                )
                Surface(
                    shape = RoundedCornerShape(50),
                    color = Color.White.copy(alpha = 0.92f),
                    modifier = Modifier
                        .align(Alignment.TopStart)
                        .padding(8.dp)
                ) {
                    Text(
                        text = "${recipe.ingredients.size} bahan",
                        style = MaterialTheme.typography.labelSmall.copy(
                            fontWeight = FontWeight.Bold,
                            fontSize = 10.sp
                        ),
                        color = EmeraldDark,
                        modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp)
                    )
                }
            }

            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 11.dp, vertical = 10.dp),
                verticalArrangement = Arrangement.spacedBy(4.dp)
            ) {
                Text(
                    text = recipe.menuName,
                    style = MaterialTheme.typography.titleSmall.copy(
                        fontWeight = FontWeight.ExtraBold,
                        lineHeight = 18.sp
                    ),
                    color = MaterialTheme.colorScheme.onSurface,
                    maxLines = 2,
                    minLines = 2,
                    overflow = TextOverflow.Ellipsis
                )
                Text(
                    text = "Tetap ${formatRupiah(recipe.fixedCostPerPortion)}/porsi",
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
                Spacer(modifier = Modifier.height(2.dp))
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(
                            imageVector = if (unrefCount == 0) Icons.Rounded.VerifiedUser else Icons.Rounded.CheckCircle,
                            contentDescription = null,
                            tint = if (unrefCount == 0) MaterialTheme.colorScheme.primary else GoldTertiary,
                            modifier = Modifier.size(13.dp)
                        )
                        Spacer(modifier = Modifier.width(3.dp))
                        Text(
                            text = if (unrefCount == 0) "$refCount pita" else "$refCount/${recipe.ingredients.size} pita",
                            style = MaterialTheme.typography.labelSmall.copy(fontSize = 10.5.sp),
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            maxLines = 1
                        )
                    }
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Text(
                            text = "Lihat",
                            style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold),
                            color = MaterialTheme.colorScheme.primary
                        )
                        Spacer(modifier = Modifier.width(2.dp))
                        Icon(
                            Icons.AutoMirrored.Rounded.ArrowForward,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.primary,
                            modifier = Modifier.size(13.dp)
                        )
                    }
                }
            }
        }
    }
}
