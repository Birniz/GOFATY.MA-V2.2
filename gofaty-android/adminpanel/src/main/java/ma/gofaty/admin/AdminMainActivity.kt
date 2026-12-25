package ma.gofaty.admin
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.*
import kotlinx.coroutines.launch
private val Green=Color(0xFF167A52);private val Sand=Color(0xFFF6F5F0)
class AdminMainActivity:ComponentActivity(){override fun onCreate(savedInstanceState:Bundle?){super.onCreate(savedInstanceState);setContent{AdminApp()}}}
@Composable fun AdminApp(){val scope= rememberCoroutineScope();var password by remember{mutableStateOf("")};var logged by remember{mutableStateOf(false)};var error by remember{mutableStateOf("")};var summary by remember{mutableStateOf<AdminSummary?>(null)};var orders by remember{mutableStateOf<List<AdminOrder>>(emptyList())};var busy by remember{mutableStateOf(false)}
 suspend fun refresh(){try{summary=AdminApiClient.api.summary();orders=AdminApiClient.api.orders();error=""}catch(e:Exception){error="Impossible de charger les opérations. Vérifiez le serveur et vos droits."}}
 MaterialTheme(colorScheme=lightColorScheme(primary=Green,background=Sand)){Scaffold(containerColor=Sand,topBar={Column(Modifier.fillMaxWidth().background(Color.White).padding(18.dp)){Text("GOFATY",fontSize=24.sp,fontWeight=FontWeight.Black,color=Green);Text("Administration · Accès sécurisé",fontSize=12.sp,color=Color.Gray)}}){pad->Column(Modifier.padding(pad).fillMaxSize().padding(16.dp)){
 if(!logged){Text("Connexion Admin",fontSize=23.sp,fontWeight=FontWeight.Bold);Text("Utilisez le mot de passe administrateur de votre serveur.",color=Color.Gray);OutlinedTextField(password,{password=it},Modifier.fillMaxWidth().padding(vertical=14.dp),label={Text("Mot de passe")},singleLine=true);Button(onClick={scope.launch{busy=true;try{AdminApiClient.api.login(AdminLogin(password));logged=true;refresh()}catch(e:Exception){error="Identifiants incorrects ou serveur indisponible"}finally{busy=false}}},modifier=Modifier.fillMaxWidth(),enabled=password.isNotBlank()&&!busy){Text("Se connecter")};if(error.isNotBlank())Text(error,color=Color.Red)
 }else{Row(verticalAlignment=Alignment.CenterVertically){Text("Vue d'ensemble",Modifier.weight(1f),fontSize=22.sp,fontWeight=FontWeight.Bold);IconButton(onClick={scope.launch{refresh()}}){Icon(Icons.Default.Refresh,null)}};summary?.let{s->Row(horizontalArrangement=Arrangement.spacedBy(8.dp)){Metric("Commandes",s.orders);Metric("À traiter",s.open_orders)};Spacer(Modifier.height(8.dp));Row(horizontalArrangement=Arrangement.spacedBy(8.dp)){Metric("Produits",s.products);Metric("Boutiques",s.shops);Metric("Zones",s.zones)}};Spacer(Modifier.height(18.dp));Text("Commandes récentes",fontSize=18.sp,fontWeight=FontWeight.Bold);LazyColumn(Modifier.weight(1f),verticalArrangement=Arrangement.spacedBy(9.dp)){items(orders){o->OrderCard(o,onUpdate={status->scope.launch{try{AdminApiClient.api.update(o.id,StatusUpdate(status));refresh()}catch(e:Exception){error="Mise à jour refusée"}}})}};if(error.isNotBlank())Text(error,color=Color.Red);OutlinedButton(onClick={logged=false;password=""},modifier=Modifier.fillMaxWidth()){Text("Déconnexion")}}
 }} }}
@Composable private fun Metric(label:String,value:Int){Card(Modifier.widthIn(min=92.dp),shape=RoundedCornerShape(14.dp),colors=CardDefaults.cardColors(containerColor=Color.White)){Column(Modifier.padding(12.dp)){Text(value.toString(),fontSize=22.sp,fontWeight=FontWeight.Bold,color=Green);Text(label,fontSize=11.sp,color=Color.Gray)}}}
@OptIn(androidx.compose.foundation.layout.ExperimentalLayoutApi::class)
@Composable private fun OrderCard(o:AdminOrder,onUpdate:(String)->Unit){var expanded by remember{mutableStateOf(false)};Card(Modifier.fillMaxWidth(),colors=CardDefaults.cardColors(containerColor=Color.White),shape=RoundedCornerShape(14.dp)){Column(Modifier.clickable{expanded=!expanded}.padding(13.dp)){Row(verticalAlignment=Alignment.CenterVertically){Column(Modifier.weight(1f)){Text(o.order_ref?:"Commande #${o.id}",fontWeight=FontWeight.Bold);Text(o.customer_name?:"Client",fontSize=12.sp,color=Color.Gray)};Text("${o.total?:0.0} DH",fontWeight=FontWeight.Bold,color=Green)};Text("${o.status?:"new"} · ${o.items?:""}",fontSize=12.sp,color=Color.Gray);if(expanded){Spacer(Modifier.height(8.dp));Text("Mettre à jour le statut",fontWeight=FontWeight.SemiBold);val states=listOf("confirmed","picking","ready","out_for_delivery","delivered","cancelled");FlowRow(horizontalArrangement=Arrangement.spacedBy(5.dp)){states.forEach{s->AssistChip(onClick={onUpdate(s)},label={Text(s.replace('_',' '),fontSize=10.sp)})}}}}}}
