package ma.gofaty.store

import android.os.Bundle
import android.content.Context
import android.content.Intent
import android.net.Uri
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Bolt
import androidx.compose.material.icons.filled.LocalShipping
import androidx.compose.material.icons.filled.VerifiedUser
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material.icons.filled.LocationOn
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.ShoppingBasket
import androidx.compose.material.icons.filled.Storefront
import androidx.compose.material.icons.filled.Remove
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil.compose.AsyncImage
import kotlinx.coroutines.launch

private val GofatyGreen = Color(0xFF167A52)
private val GofatyDark = Color(0xFF18352A)
private val GofatyCream = Color(0xFFF7F5EF)
private val GofatyMuted = Color(0xFF777D78)
private val GofatyLine = Color(0xFFE8E8E1)
private val GofatyOrange = Color(0xFFE59B42)

class StoreMainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { GofatyStoreApp() }
    }
}

private enum class StoreTab { MARKET, CART, ACCOUNT }

@Composable
fun GofatyStoreApp() {
    val context = LocalContext.current
    val promoPrefs = remember { context.getSharedPreferences("gofaty_ui", Context.MODE_PRIVATE) }
    var showAppPromo by remember { mutableStateOf(!promoPrefs.getBoolean("hide_app_promo", false)) }
    val scope = rememberCoroutineScope()
    var products by remember { mutableStateOf<List<Product>>(emptyList()) }
    var categories by remember { mutableStateOf<List<Category>>(emptyList()) }
    var zones by remember { mutableStateOf<List<Zone>>(emptyList()) }
    val cart = remember { mutableStateMapOf<Int, Int>() }
    var selectedTab by remember { mutableStateOf(StoreTab.MARKET) }
    var search by remember { mutableStateOf("") }
    var selectedCategory by remember { mutableStateOf<String?>(null) }
    var connectionMessage by remember { mutableStateOf("") }
    var isLoading by remember { mutableStateOf(false) }
    var customerName by remember { mutableStateOf("") }
    var phone by remember { mutableStateOf("") }
    var address by remember { mutableStateOf("") }
    var zoneId by remember { mutableIntStateOf(0) }
    var showZonePicker by remember { mutableStateOf(false) }
    var orderMessage by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var accountMessage by remember { mutableStateOf("") }
    var whatsappUpdatesOptIn by remember { mutableStateOf(false) }
    var customerLanguage by remember { mutableStateOf("fr") }
    var newsletterEmail by remember { mutableStateOf("") }
    var newsletterMessage by remember { mutableStateOf("") }
    var newsletterConsent by remember { mutableStateOf(false) }

    suspend fun refreshMarket() {
        isLoading = true
        try {
            products = ApiClient.api.products()
            categories = ApiClient.api.categories()
            zones = ApiClient.api.zones()
            connectionMessage = ""
        } catch (_: Exception) {
            connectionMessage = "Le marché est momentanément indisponible. Réessayez lorsque la connexion sera rétablie."
        } finally {
            isLoading = false
        }
    }

    LaunchedEffect(Unit) { refreshMarket() }

    val filteredProducts = products.filter { product ->
        val matchesSearch = search.isBlank() || product.name.contains(search, ignoreCase = true) ||
            (product.category ?: "").contains(search, ignoreCase = true)
        val matchesCategory = selectedCategory == null || product.category.equals(selectedCategory, ignoreCase = true)
        matchesSearch && matchesCategory
    }
    val cartProducts = products.filter { (cart[it.id] ?: 0) > 0 }
    val subtotal = cartProducts.sumOf { it.price * (cart[it.id] ?: 0) }
    val cartCount = cart.values.sum()

    MaterialTheme(
        colorScheme = lightColorScheme(
            primary = GofatyGreen,
            onPrimary = Color.White,
            secondary = GofatyOrange,
            background = GofatyCream,
            surface = Color.White,
            onSurface = GofatyDark
        )
    ) {
        Scaffold(
            containerColor = GofatyCream,
            topBar = {
                StoreHeader(
                    onLocationClick = { showZonePicker = true },
                    deliveryLabel = zones.firstOrNull { it.id == zoneId }?.name ?: "Casablanca · Choisir une zone"
                )
            },
            bottomBar = {
                Column {
                    if (showAppPromo) AppDownloadAnnouncement(
                        onAndroid = { openGofatyLink(context, "https://gofaty.ma/app") },
                        onDismiss = {
                            showAppPromo = false
                            promoPrefs.edit().putBoolean("hide_app_promo", true).apply()
                        }
                    )
                    NavigationBar(containerColor = Color.White, tonalElevation = 8.dp) {
                    NavigationBarItem(
                        selected = selectedTab == StoreTab.MARKET,
                        onClick = { selectedTab = StoreTab.MARKET },
                        icon = { Icon(Icons.Default.Storefront, contentDescription = "Marché") },
                        label = { Text("Marché") }
                    )
                    NavigationBarItem(
                        selected = selectedTab == StoreTab.CART,
                        onClick = { selectedTab = StoreTab.CART },
                        icon = {
                            BadgedBox(badge = { if (cartCount > 0) Badge { Text(cartCount.toString()) } }) {
                                Icon(Icons.Default.ShoppingBasket, contentDescription = "Panier")
                            }
                        },
                        label = { Text("Panier") }
                    )
                    NavigationBarItem(
                        selected = selectedTab == StoreTab.ACCOUNT,
                        onClick = { selectedTab = StoreTab.ACCOUNT },
                        icon = { Icon(Icons.Default.Person, contentDescription = "Compte") },
                        label = { Text("Compte") }
                    )
                    }
                }
            }
        ) { innerPadding ->
            when (selectedTab) {
                StoreTab.MARKET -> MarketScreen(
                    modifier = Modifier.padding(innerPadding),
                    products = filteredProducts,
                    categories = categories,
                    search = search,
                    onSearchChange = { search = it },
                    selectedCategory = selectedCategory,
                    onCategorySelected = { selectedCategory = if (selectedCategory == it) null else it },
                    cart = cart,
                    connectionMessage = connectionMessage,
                    isLoading = isLoading,
                    onRefresh = { scope.launch { refreshMarket() } },
                    onAdd = { id -> cart[id] = (cart[id] ?: 0) + 1 },
                    onRemove = { id ->
                        val next = (cart[id] ?: 0) - 1
                        if (next <= 0) cart.remove(id) else cart[id] = next
                    }
                )
                StoreTab.CART -> CartScreen(
                    modifier = Modifier.padding(innerPadding),
                    products = cartProducts,
                    cart = cart,
                    subtotal = subtotal,
                    customerName = customerName,
                    onNameChange = { customerName = it },
                    phone = phone,
                    onPhoneChange = { phone = it },
                    address = address,
                    onAddressChange = { address = it },
                    selectedZone = zones.firstOrNull { it.id == zoneId }?.name,
                    onChooseZone = { showZonePicker = true },
                    orderMessage = orderMessage,
                    whatsappUpdatesOptIn = whatsappUpdatesOptIn,
                    onWhatsappOptInChange = { whatsappUpdatesOptIn = it },
                    customerLanguage = customerLanguage,
                    onLanguageChange = { customerLanguage = it },
                    isLoading = isLoading,
                    onAdd = { id -> cart[id] = (cart[id] ?: 0) + 1 },
                    onRemove = { id ->
                        val next = (cart[id] ?: 0) - 1
                        if (next <= 0) cart.remove(id) else cart[id] = next
                    },
                    onCheckout = {
                        scope.launch {
                            isLoading = true
                            orderMessage = ""
                            try {
                                val result = ApiClient.api.createOrder(
                                    CheckoutBody(
                                        customer_name = customerName.trim(),
                                        phone = phone.trim(),
                                        zone_id = zoneId,
                                        address = address.trim(),
                                        items = cart.map { BasketLine(it.key, it.value) },
                                        whatsapp_updates_opt_in = whatsappUpdatesOptIn,
                                        customer_language = customerLanguage
                                    )
                                )
                                orderMessage = "Commande ${result.order_ref ?: "créée"} · Total ${result.total ?: subtotal} DH"
                                cart.clear()
                            } catch (e: Exception) {
                                orderMessage = e.message ?: "Commande impossible. Vérifiez votre connexion."
                            } finally {
                                isLoading = false
                            }
                        }
                    },
                    canCheckout = cartProducts.isNotEmpty() && customerName.isNotBlank() && phone.isNotBlank() &&
                        address.trim().length >= 5 && zoneId > 0 && !isLoading
                )
                StoreTab.ACCOUNT -> AccountScreen(
                    modifier = Modifier.padding(innerPadding),
                    phone = phone,
                    onPhoneChange = { phone = it },
                    password = password,
                    onPasswordChange = { password = it },
                    message = accountMessage,
                    newsletterEmail = newsletterEmail,
                    onNewsletterEmailChange = { newsletterEmail = it },
                    newsletterMessage = newsletterMessage,
                    newsletterConsent = newsletterConsent,
                    onNewsletterConsentChange = { newsletterConsent = it },
                    onSubscribeNewsletter = {
                        scope.launch {
                            try { ApiClient.api.subscribeNewsletter(LeadBody(newsletterEmail.trim(), newsletterConsent)); newsletterMessage = "Merci ! Votre inscription est enregistrée."; newsletterEmail = "" }
                            catch (e: Exception) { newsletterMessage = e.message ?: "Inscription impossible. Réessayez." }
                        }
                    },
                    onLogin = {
                        scope.launch {
                            try {
                                ApiClient.api.customerLogin(LoginBody(phone.trim(), password))
                                accountMessage = "Connexion réussie. Bienvenue chez Gofaty !"
                            } catch (_: Exception) {
                                accountMessage = "Connexion indisponible. Vérifiez vos identifiants et votre connexion."
                            }
                        }
                    }
                )
            }
        }

        if (showZonePicker) {
            AlertDialog(
                onDismissRequest = { showZonePicker = false },
                title = { Text("Votre zone de livraison") },
                text = {
                    if (zones.isEmpty()) Text("Les zones seront disponibles lorsque le serveur sera connecté.")
                    else Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        zones.forEach { zone ->
                            TextButton(
                                onClick = { zoneId = zone.id; showZonePicker = false },
                                modifier = Modifier.fillMaxWidth()
                            ) {
                                Text("${zone.name}  ·  ${zone.delivery_fee} DH", modifier = Modifier.fillMaxWidth())
                            }
                        }
                    }
                },
                confirmButton = { TextButton(onClick = { showZonePicker = false }) { Text("Fermer") } }
            )
        }
    }
}

private fun openGofatyLink(context: Context, url: String) {
    runCatching { context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url))) }
}

@Composable
private fun AppDownloadAnnouncement(onAndroid: () -> Unit, onDismiss: () -> Unit) {
    Row(
        Modifier.fillMaxWidth().background(GofatyDark).padding(horizontal = 14.dp, vertical = 9.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(9.dp)
    ) {
        Text("📲", fontSize = 20.sp)
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(1.dp)) {
            Text("Gofaty sur Android", color = Color.White, fontWeight = FontWeight.Bold, fontSize = 12.sp)
            Text("Téléchargement bientôt disponible · iOS Coming Soon", color = Color(0xFFE2EEE7), fontSize = 10.sp)
        }
        TextButton(onClick = onAndroid, contentPadding = PaddingValues(horizontal = 8.dp, vertical = 2.dp)) {
            Text("Découvrir", color = Color(0xFFC5F36A), fontSize = 11.sp, fontWeight = FontWeight.Bold)
        }
        TextButton(onClick = onDismiss, contentPadding = PaddingValues(0.dp), modifier = Modifier.width(24.dp)) {
            Text("×", color = Color.White, fontSize = 18.sp)
        }
    }
}

@Composable
private fun StoreHeader(onLocationClick: () -> Unit, deliveryLabel: String) {
    Column(Modifier.fillMaxWidth().background(Color.White).padding(horizontal = 18.dp, vertical = 12.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.SpaceBetween, modifier = Modifier.fillMaxWidth()) {
            Column {
                Image(
                    painter = painterResource(id = R.drawable.gofaty_logo),
                    contentDescription = "Logo Gofaty",
                    modifier = Modifier.width(142.dp).height(42.dp),
                    contentScale = ContentScale.Fit
                )
                Text("Le marché, simplement.", color = GofatyDark, fontSize = 12.sp)
            }
            Surface(shape = CircleShape, color = GofatyCream) {
                Icon(Icons.Default.ShoppingBasket, contentDescription = "Gofaty", tint = GofatyGreen, modifier = Modifier.padding(10.dp).size(23.dp))
            }
        }
        Spacer(Modifier.height(10.dp))
        Row(
            modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(12.dp)).background(GofatyCream)
                .clickable(onClick = onLocationClick).padding(horizontal = 11.dp, vertical = 9.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Icon(Icons.Default.LocationOn, contentDescription = "Adresse de livraison", tint = GofatyGreen, modifier = Modifier.size(18.dp))
            Spacer(Modifier.width(7.dp))
            Column(Modifier.weight(1f)) {
                Text("LIVRER À", color = GofatyMuted, fontSize = 9.sp, fontWeight = FontWeight.Bold, letterSpacing = 1.sp)
                Text(deliveryLabel, color = GofatyDark, fontSize = 12.sp, fontWeight = FontWeight.SemiBold, maxLines = 1)
            }
            Text("Modifier", color = GofatyGreen, fontSize = 11.sp, fontWeight = FontWeight.Bold)
        }
    }
}

@Composable
private fun MarketScreen(
    modifier: Modifier,
    products: List<Product>,
    categories: List<Category>,
    search: String,
    onSearchChange: (String) -> Unit,
    selectedCategory: String?,
    onCategorySelected: (String) -> Unit,
    cart: Map<Int, Int>,
    connectionMessage: String,
    isLoading: Boolean,
    onRefresh: () -> Unit,
    onAdd: (Int) -> Unit,
    onRemove: (Int) -> Unit
) {
    LazyColumn(
        modifier = modifier.fillMaxSize(),
        contentPadding = PaddingValues(bottom = 20.dp),
        verticalArrangement = Arrangement.spacedBy(15.dp)
    ) {
        item {
            Box(Modifier.padding(horizontal = 16.dp).padding(top = 12.dp).fillMaxWidth().height(168.dp).clip(RoundedCornerShape(22.dp))) {
                Image(
                    painter = painterResource(id = R.drawable.gofaty_banner),
                    contentDescription = "Le marché marocain Gofaty",
                    modifier = Modifier.fillMaxSize(),
                    contentScale = ContentScale.Crop
                )
                Column(Modifier.align(Alignment.CenterStart).padding(start = 18.dp).widthIn(max = 180.dp)) {
                    Surface(color = GofatyGreen, shape = RoundedCornerShape(8.dp)) {
                        Text("LE BON MARCHÉ,\nPRÈS DE CHEZ VOUS", color = Color.White, fontSize = 13.sp, lineHeight = 17.sp,
                            fontWeight = FontWeight.ExtraBold, modifier = Modifier.padding(horizontal = 10.dp, vertical = 8.dp))
                    }
                    Spacer(Modifier.height(7.dp))
                    Text("Frais, simple et marocain.", color = GofatyDark, fontSize = 11.sp, fontWeight = FontWeight.SemiBold)
                }
            }
        }
        item {
            Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                listOf("Frais du jour", "Prix malins", "Livraison locale").forEach { label ->
                    Surface(color = Color.White, shape = RoundedCornerShape(50), border = androidx.compose.foundation.BorderStroke(1.dp, GofatyLine)) {
                        Text(label, modifier = Modifier.padding(horizontal = 11.dp, vertical = 8.dp), color = GofatyDark, fontSize = 10.sp, fontWeight = FontWeight.SemiBold)
                    }
                }
            }
        }
        item { TrustHighlights() }
        item {
            OutlinedTextField(
                value = search,
                onValueChange = onSearchChange,
                modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp),
                placeholder = { Text("Rechercher un produit…", color = GofatyMuted) },
                leadingIcon = { Icon(Icons.Default.Search, contentDescription = "Rechercher", tint = GofatyGreen) },
                singleLine = true,
                shape = RoundedCornerShape(15.dp),
                colors = OutlinedTextFieldDefaults.colors(
                    focusedBorderColor = GofatyGreen,
                    unfocusedBorderColor = GofatyLine,
                    focusedContainerColor = Color.White,
                    unfocusedContainerColor = Color.White
                )
            )
        }
        if (categories.isNotEmpty()) {
            item {
                Column(verticalArrangement = Arrangement.spacedBy(9.dp)) {
                    SectionHeading("Explorer les catégories", "Tout le marché")
                    LazyRow(contentPadding = PaddingValues(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(9.dp)) {
                        items(categories) { category ->
                            CategoryPill(category, selectedCategory == category.name) { onCategorySelected(category.name) }
                        }
                    }
                }
            }
        }
        item {
            Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp), verticalAlignment = Alignment.CenterVertically) {
                Column(Modifier.weight(1f)) {
                    Text(if (selectedCategory == null) "À découvrir" else selectedCategory, color = GofatyDark, fontSize = 19.sp, fontWeight = FontWeight.Bold)
                    Text("Les essentiels du quotidien", color = GofatyMuted, fontSize = 11.sp)
                }
                TextButton(onClick = onRefresh, enabled = !isLoading) {
                    Icon(Icons.Default.Refresh, contentDescription = "Actualiser", modifier = Modifier.size(16.dp))
                    Spacer(Modifier.width(4.dp))
                    Text("Actualiser")
                }
            }
        }
        if (connectionMessage.isNotBlank()) {
            item {
                Card(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp),
                    colors = CardDefaults.cardColors(containerColor = Color(0xFFFFF4E5)),
                    shape = RoundedCornerShape(16.dp)
                ) {
                    Row(Modifier.padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
                        Column(Modifier.weight(1f)) {
                            Text("Connexion au marché", color = GofatyDark, fontWeight = FontWeight.Bold, fontSize = 13.sp)
                            Spacer(Modifier.height(3.dp))
                            Text(connectionMessage, color = GofatyMuted, fontSize = 11.sp, lineHeight = 16.sp)
                        }
                        IconButton(onClick = onRefresh) { Icon(Icons.Default.Refresh, contentDescription = "Réessayer", tint = GofatyGreen) }
                    }
                }
            }
        }
        if (isLoading && products.isEmpty()) {
            item { Box(Modifier.fillMaxWidth().padding(28.dp), contentAlignment = Alignment.Center) { CircularProgressIndicator(color = GofatyGreen) } }
        } else if (products.isEmpty() && search.isNotBlank()) {
            item { EmptyMarketState("Aucun résultat", "Essayez un autre mot-clé ou choisissez une autre catégorie.") }
        } else if (products.isEmpty()) {
            item {
                EmptyMarketState(
                    title = "Votre marché se prépare",
                    body = "Les produits et les prix apparaîtront ici dès que le serveur Gofaty sera connecté."
                )
            }
        } else {
            items(products, key = { it.id }) { product ->
                ProductCard(
                    product = product,
                    quantity = cart[product.id] ?: 0,
                    onAdd = { onAdd(product.id) },
                    onRemove = { onRemove(product.id) }
                )
            }
        }
    }
}

@Composable
private fun TrustHighlights() {
    Row(
        modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        TrustItem(Icons.Default.LocalShipping, "Livraison", "rapide")
        TrustItem(Icons.Default.VerifiedUser, "Qualité", "soignée")
        TrustItem(Icons.Default.Bolt, "Prix", "malins")
    }
}

@Composable
private fun TrustItem(icon: androidx.compose.ui.graphics.vector.ImageVector, title: String, subtitle: String) {
    Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.padding(vertical = 3.dp)) {
        Icon(icon, contentDescription = null, tint = GofatyGreen, modifier = Modifier.size(22.dp))
        Spacer(Modifier.width(5.dp))
        Column {
            Text(title, color = GofatyDark, fontSize = 10.sp, fontWeight = FontWeight.Bold)
            Text(subtitle, color = GofatyMuted, fontSize = 9.sp)
        }
    }
}

@Composable
private fun SectionHeading(title: String, action: String) {
    Row(Modifier.fillMaxWidth().padding(horizontal = 16.dp), verticalAlignment = Alignment.CenterVertically) {
        Text(title, modifier = Modifier.weight(1f), color = GofatyDark, fontWeight = FontWeight.Bold, fontSize = 17.sp)
        Text(action, color = GofatyGreen, fontSize = 11.sp, fontWeight = FontWeight.SemiBold)
    }
}

@Composable
private fun CategoryPill(category: Category, selected: Boolean, onClick: () -> Unit) {
    Surface(
        onClick = onClick,
        shape = RoundedCornerShape(14.dp),
        color = if (selected) GofatyGreen else Color.White,
        border = if (selected) null else androidx.compose.foundation.BorderStroke(1.dp, GofatyLine)
    ) {
        Row(Modifier.padding(horizontal = 12.dp, vertical = 10.dp), verticalAlignment = Alignment.CenterVertically) {
            if (!category.image_url.isNullOrBlank()) {
                AsyncImage(category.image_url, contentDescription = category.name, modifier = Modifier.size(25.dp).clip(CircleShape), contentScale = ContentScale.Crop)
                Spacer(Modifier.width(7.dp))
            }
            Text(category.name, color = if (selected) Color.White else GofatyDark, fontSize = 12.sp, fontWeight = FontWeight.SemiBold)
        }
    }
}

@Composable
private fun ProductCard(product: Product, quantity: Int, onAdd: () -> Unit, onRemove: () -> Unit) {
    Card(
        modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp),
        shape = RoundedCornerShape(18.dp),
        colors = CardDefaults.cardColors(containerColor = Color.White),
        elevation = CardDefaults.cardElevation(defaultElevation = 1.dp)
    ) {
        Row(Modifier.padding(12.dp), verticalAlignment = Alignment.CenterVertically) {
            if (!product.image_url.isNullOrBlank()) {
                AsyncImage(product.image_url, contentDescription = product.name, modifier = Modifier.size(88.dp).clip(RoundedCornerShape(13.dp)), contentScale = ContentScale.Crop)
            } else {
                Box(Modifier.size(88.dp).clip(RoundedCornerShape(13.dp)).background(GofatyCream), contentAlignment = Alignment.Center) {
                    Text(product.emoji ?: "🛒", fontSize = 31.sp)
                }
            }
            Column(Modifier.weight(1f).padding(start = 12.dp, end = 5.dp)) {
                Text(product.category ?: "Sélection Gofaty", color = GofatyGreen, fontSize = 10.sp, fontWeight = FontWeight.Bold)
                Spacer(Modifier.height(3.dp))
                Text(product.name, color = GofatyDark, fontWeight = FontWeight.Bold, fontSize = 14.sp, lineHeight = 18.sp)
                if (!product.sub.isNullOrBlank()) Text(product.sub, color = GofatyMuted, fontSize = 11.sp, maxLines = 2)
                Spacer(Modifier.height(5.dp))
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text("${product.price} DH", color = GofatyGreen, fontWeight = FontWeight.ExtraBold, fontSize = 14.sp)
                    if (product.promo_active && product.regular_price != null) {
                        Spacer(Modifier.width(6.dp))
                        Text("${product.regular_price} DH", color = GofatyMuted, fontSize = 10.sp)
                    }
                }
            }
            if (quantity == 0) {
                FilledIconButton(onClick = onAdd, colors = IconButtonDefaults.filledIconButtonColors(containerColor = GofatyGreen)) {
                    Icon(Icons.Default.Add, contentDescription = "Ajouter au panier", tint = Color.White)
                }
            } else {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    FilledIconButton(onClick = onAdd, modifier = Modifier.size(34.dp), colors = IconButtonDefaults.filledIconButtonColors(containerColor = GofatyGreen)) {
                        Icon(Icons.Default.Add, contentDescription = "Ajouter", tint = Color.White)
                    }
                    Text(quantity.toString(), color = GofatyDark, fontWeight = FontWeight.Bold, fontSize = 12.sp, modifier = Modifier.padding(vertical = 3.dp))
                    FilledIconButton(onClick = onRemove, modifier = Modifier.size(34.dp), colors = IconButtonDefaults.filledIconButtonColors(containerColor = GofatyCream, contentColor = GofatyGreen)) {
                        Icon(Icons.Default.Remove, contentDescription = "Retirer")
                    }
                }
            }
        }
    }
}

@Composable
private fun EmptyMarketState(title: String, body: String) {
    Column(Modifier.fillMaxWidth().padding(horizontal = 28.dp, vertical = 30.dp), horizontalAlignment = Alignment.CenterHorizontally) {
        Surface(shape = CircleShape, color = Color(0xFFE7F1E9)) {
            Icon(Icons.Default.Storefront, contentDescription = null, tint = GofatyGreen, modifier = Modifier.padding(18.dp).size(30.dp))
        }
        Spacer(Modifier.height(12.dp))
        Text(title, color = GofatyDark, fontWeight = FontWeight.Bold, fontSize = 16.sp)
        Spacer(Modifier.height(5.dp))
        Text(body, color = GofatyMuted, fontSize = 12.sp, lineHeight = 18.sp)
    }
}

@Composable
private fun CartScreen(
    modifier: Modifier,
    products: List<Product>,
    cart: Map<Int, Int>,
    subtotal: Double,
    customerName: String,
    onNameChange: (String) -> Unit,
    phone: String,
    onPhoneChange: (String) -> Unit,
    address: String,
    onAddressChange: (String) -> Unit,
    selectedZone: String?,
    onChooseZone: () -> Unit,
    orderMessage: String,
    whatsappUpdatesOptIn: Boolean,
    onWhatsappOptInChange: (Boolean) -> Unit,
    customerLanguage: String,
    onLanguageChange: (String) -> Unit,
    isLoading: Boolean,
    onAdd: (Int) -> Unit,
    onRemove: (Int) -> Unit,
    onCheckout: () -> Unit,
    canCheckout: Boolean
) {
    Column(modifier.fillMaxSize()) {
        Text("Votre panier", modifier = Modifier.padding(horizontal = 18.dp, vertical = 16.dp), color = GofatyDark, fontSize = 23.sp, fontWeight = FontWeight.Bold)
        if (products.isEmpty()) {
            EmptyMarketState("Votre panier est encore vide", "Ajoutez vos produits préférés depuis le Marché. Puis revenez ici pour commander.")
        } else {
            LazyColumn(Modifier.weight(1f), contentPadding = PaddingValues(bottom = 12.dp), verticalArrangement = Arrangement.spacedBy(9.dp)) {
                items(products, key = { it.id }) { product ->
                    Card(Modifier.fillMaxWidth().padding(horizontal = 16.dp), colors = CardDefaults.cardColors(containerColor = Color.White), shape = RoundedCornerShape(15.dp)) {
                        Row(Modifier.padding(12.dp), verticalAlignment = Alignment.CenterVertically) {
                            Column(Modifier.weight(1f)) {
                                Text(product.name, color = GofatyDark, fontWeight = FontWeight.SemiBold)
                                Text("${product.price} DH · Qté ${cart[product.id] ?: 0}", color = GofatyGreen, fontSize = 12.sp)
                            }
                            IconButton(onClick = { onRemove(product.id) }) { Icon(Icons.Default.Remove, contentDescription = "Diminuer") }
                            IconButton(onClick = { onAdd(product.id) }) { Icon(Icons.Default.Add, contentDescription = "Augmenter", tint = GofatyGreen) }
                        }
                    }
                }
                item {
                    Column(Modifier.padding(horizontal = 16.dp), verticalArrangement = Arrangement.spacedBy(9.dp)) {
                        Text("Livraison", color = GofatyDark, fontWeight = FontWeight.Bold, fontSize = 17.sp)
                        OutlinedTextField(customerName, onNameChange, Modifier.fillMaxWidth(), label = { Text("Nom complet") }, singleLine = true, shape = RoundedCornerShape(12.dp))
                        OutlinedTextField(phone, onPhoneChange, Modifier.fillMaxWidth(), label = { Text("Téléphone marocain") }, singleLine = true, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone), shape = RoundedCornerShape(12.dp))
                        OutlinedTextField(address, onAddressChange, Modifier.fillMaxWidth(), label = { Text("Adresse de livraison") }, minLines = 2, shape = RoundedCornerShape(12.dp))
                        OutlinedButton(onClick = onChooseZone, modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(12.dp)) {
                            Icon(Icons.Default.LocationOn, contentDescription = null)
                            Spacer(Modifier.width(7.dp))
                            Text(selectedZone ?: "Choisir votre zone de livraison")
                        }
                        Text("Paiement à la livraison · Espèces", color = GofatyMuted, fontSize = 12.sp)
                        Text("Langue des notifications", color = GofatyDark, fontWeight = FontWeight.SemiBold, fontSize = 12.sp)
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            listOf("fr" to "FR", "ar" to "AR", "en" to "EN").forEach { (code, label) ->
                                FilterChip(selected = customerLanguage == code, onClick = { onLanguageChange(code) }, label = { Text(label) })
                            }
                        }
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Checkbox(checked = whatsappUpdatesOptIn, onCheckedChange = onWhatsappOptInChange)
                            Text("J’accepte de recevoir les mises à jour de ma commande par WhatsApp.", color = GofatyMuted, fontSize = 11.sp, lineHeight = 15.sp)
                        }
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                            Text("Sous-total", color = GofatyDark, fontWeight = FontWeight.SemiBold)
                            Text("${"%.2f".format(subtotal)} DH", color = GofatyGreen, fontWeight = FontWeight.ExtraBold)
                        }
                        Button(onClick = onCheckout, enabled = canCheckout, modifier = Modifier.fillMaxWidth().height(50.dp), shape = RoundedCornerShape(14.dp)) {
                            Text(if (isLoading) "Envoi de la commande…" else "Confirmer ma commande")
                        }
                        if (orderMessage.isNotBlank()) Text(orderMessage, color = GofatyGreen, fontSize = 12.sp)
                    }
                }
            }
        }
    }
}

@Composable
private fun AccountScreen(
    modifier: Modifier,
    phone: String,
    onPhoneChange: (String) -> Unit,
    password: String,
    onPasswordChange: (String) -> Unit,
    message: String,
    newsletterEmail: String,
    onNewsletterEmailChange: (String) -> Unit,
    newsletterMessage: String,
    newsletterConsent: Boolean,
    onNewsletterConsentChange: (Boolean) -> Unit,
    onSubscribeNewsletter: () -> Unit,
    onLogin: () -> Unit
) {
    Column(modifier.fillMaxSize().padding(18.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Text("Bienvenue chez Gofaty", color = GofatyDark, fontSize = 23.sp, fontWeight = FontWeight.Bold)
        Text("Connectez-vous pour retrouver vos commandes et vos informations de livraison.", color = GofatyMuted, fontSize = 13.sp, lineHeight = 19.sp)
        Spacer(Modifier.height(5.dp))
        OutlinedTextField(phone, onPhoneChange, Modifier.fillMaxWidth(), label = { Text("Téléphone") }, singleLine = true, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone), shape = RoundedCornerShape(12.dp))
        OutlinedTextField(password, onPasswordChange, Modifier.fillMaxWidth(), label = { Text("Mot de passe") }, singleLine = true, visualTransformation = androidx.compose.ui.text.input.PasswordVisualTransformation(), shape = RoundedCornerShape(12.dp))
        Button(onClick = onLogin, enabled = phone.isNotBlank() && password.isNotBlank(), modifier = Modifier.fillMaxWidth().height(50.dp), shape = RoundedCornerShape(14.dp)) {
            Text("Se connecter")
        }
        if (message.isNotBlank()) Text(message, color = GofatyGreen, fontSize = 12.sp)
        Spacer(Modifier.height(8.dp))
        Text("Besoin d'aide ?", color = GofatyDark, fontWeight = FontWeight.Bold)
        Text("Hello@gofaty.ma  ·  +212 609 013 603", color = GofatyMuted, fontSize = 12.sp)
        Spacer(Modifier.height(10.dp))
        Text("La newsletter Gofaty", color = GofatyDark, fontWeight = FontWeight.Bold, fontSize = 17.sp)
        Text("Recevez les nouvelles du marché et nos actualités.", color = GofatyMuted, fontSize = 12.sp)
        OutlinedTextField(newsletterEmail, onNewsletterEmailChange, Modifier.fillMaxWidth(), label = { Text("Votre adresse e-mail") }, singleLine = true, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Email), shape = RoundedCornerShape(12.dp))
        Row(verticalAlignment = Alignment.CenterVertically) {
            Checkbox(checked = newsletterConsent, onCheckedChange = onNewsletterConsentChange)
            Text("J’accepte de recevoir les actualités de Gofaty par e-mail.", color = GofatyMuted, fontSize = 11.sp, lineHeight = 15.sp)
        }
        Button(onClick = onSubscribeNewsletter, enabled = newsletterEmail.contains("@") && newsletterConsent, modifier = Modifier.fillMaxWidth().height(48.dp), shape = RoundedCornerShape(14.dp)) { Text("M’inscrire à la newsletter") }
        if (newsletterMessage.isNotBlank()) Text(newsletterMessage, color = GofatyGreen, fontSize = 12.sp)
    }
}
