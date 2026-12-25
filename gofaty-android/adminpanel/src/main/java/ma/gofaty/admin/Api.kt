package ma.gofaty.admin
import okhttp3.*
import retrofit2.Retrofit
import retrofit2.converter.gson.GsonConverterFactory
import retrofit2.http.*
import java.util.concurrent.TimeUnit
class AdminCookieJar:CookieJar{private val data=mutableListOf<Cookie>();override fun saveFromResponse(url:HttpUrl,cookies:List<Cookie>){synchronized(data){data.removeAll{o->cookies.any{it.name==o.name&&it.domain==o.domain}};data.addAll(cookies)}};override fun loadForRequest(url:HttpUrl)=synchronized(data){data.filter{it.matches(url)}}}
data class AdminLogin(val password:String)
data class AdminSummary(val orders:Int=0,val open_orders:Int=0,val products:Int=0,val shops:Int=0,val zones:Int=0,val leads:Int=0)
data class AdminOrder(val id:Int,val order_ref:String?=null,val customer_name:String?=null,val status:String?=null,val total:Double?=null,val items:String?=null,val phone:String?=null)
data class StatusUpdate(val status:String,val driver_name:String="",val cod_collected:Double?=null)
interface AdminApi{@POST("api/admin/login") suspend fun login(@Body body:AdminLogin):Map<String,Any>;@GET("api/admin/me") suspend fun me():Map<String,Boolean>;@GET("api/admin/summary") suspend fun summary():AdminSummary;@GET("api/admin/orders") suspend fun orders():List<AdminOrder>;@PATCH("api/admin/orders/{id}") suspend fun update(@Path("id")id:Int,@Body body:StatusUpdate):Map<String,Any>}
object AdminApiClient{val cookies=AdminCookieJar();val api:AdminApi by lazy{val c=OkHttpClient.Builder().cookieJar(cookies).connectTimeout(15,TimeUnit.SECONDS).readTimeout(25,TimeUnit.SECONDS).build();Retrofit.Builder().baseUrl(ma.gofaty.admin.BuildConfig.GOFATY_API_BASE_URL).client(c).addConverterFactory(GsonConverterFactory.create()).build().create(AdminApi::class.java)}}
