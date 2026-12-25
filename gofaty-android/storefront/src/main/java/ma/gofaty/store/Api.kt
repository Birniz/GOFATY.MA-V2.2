package ma.gofaty.store

import com.google.gson.annotations.SerializedName
import okhttp3.Cookie
import okhttp3.CookieJar
import okhttp3.HttpUrl
import okhttp3.OkHttpClient
import retrofit2.Retrofit
import retrofit2.converter.gson.GsonConverterFactory
import retrofit2.http.*
import java.util.concurrent.TimeUnit

// In-memory session cookie jar for the current integration stage. Production mobile auth
// should use short-lived access/refresh tokens with secure device storage.
class SessionCookieJar : CookieJar {
    private val cookies = mutableListOf<Cookie>()
    override fun saveFromResponse(url: HttpUrl, cookies: List<Cookie>) {
        synchronized(this.cookies) { this.cookies.removeAll { old -> cookies.any { it.name == old.name && it.domain == old.domain } }; this.cookies.addAll(cookies) }
    }
    override fun loadForRequest(url: HttpUrl): List<Cookie> = synchronized(cookies) { cookies.filter { it.matches(url) } }
    fun clear() = synchronized(cookies) { cookies.clear() }
}

data class Product(val id:Int, val name:String, val category:String?=null, val price:Double, val regular_price:Double?=null, val emoji:String?="🛒", val image_url:String?=null, val images:List<String>?=emptyList(), val sub:String?=null, val promo_active:Boolean=false)
data class Category(val name:String, val image_url:String?=null)
data class Zone(val id:Int, val name:String, val delivery_fee:Double=0.0, val min_order:Double=0.0)
data class BasketLine(val product_id:Int, val quantity:Int, val variant_id:Int?=null)
data class CheckoutBody(val customer_name:String,val phone:String,val zone_id:Int,val address:String,val note:String="",val whatsapp_updates_opt_in:Boolean=false,val customer_language:String="fr",val items:List<BasketLine>,val promo_code:String="")
data class CheckoutResult(val ok:Boolean,val order_ref:String?,val total:Double?,val customer_url:String?,val mode:String?)
data class LoginBody(val phone:String,val password:String)
data class LeadBody(val email:String,val consent:Boolean = true)
data class LeadResult(val ok:Boolean)
data class Customer(val id:Int?=null,val full_name:String?=null,val phone:String?=null)
data class OrderSummary(val id:Int,val order_ref:String?=null,val customer_name:String?=null,val status:String?=null,val total:Double?=null,val created_at:String?=null,val items:String?=null)
interface GofatyApi {
 @GET("api/health") suspend fun health(): Map<String,Any>
 @GET("api/products") suspend fun products(): List<Product>
 @GET("api/categories") suspend fun categories(): List<Category>
 @GET("api/zones") suspend fun zones(): List<Zone>
 @POST("api/orders") suspend fun createOrder(@Body body:CheckoutBody): CheckoutResult
 @POST("api/leads") suspend fun subscribeNewsletter(@Body body:LeadBody): LeadResult
 @POST("api/customer/login") suspend fun customerLogin(@Body body:LoginBody): Map<String,Any>
 @GET("api/customer/me") suspend fun customerMe(): Map<String,Any>
 @GET("api/customer/account/orders") suspend fun customerOrders(): List<OrderSummary>
}
object ApiClient {
 val cookies = SessionCookieJar()
 val api: GofatyApi by lazy {
   val client=OkHttpClient.Builder().cookieJar(cookies).connectTimeout(10,TimeUnit.SECONDS).readTimeout(25,TimeUnit.SECONDS).writeTimeout(25,TimeUnit.SECONDS).callTimeout(35,TimeUnit.SECONDS).build()
   Retrofit.Builder().baseUrl(ma.gofaty.store.BuildConfig.GOFATY_API_BASE_URL).client(client).addConverterFactory(GsonConverterFactory.create()).build().create(GofatyApi::class.java)
 }
}
