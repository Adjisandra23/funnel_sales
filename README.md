# Sales Funnel Analysis - January Perfomance
Pada analisis kali ini, dilakukan evaluasi performa funnel oenjualan selama bulan Januari berdasarkan data `user_events` yang dapat anda download di repositori giithub saya. Analisis ini mencakup:

1. Funnel Conversion dari tahap **View → Add to Cart → Checkout → Payment → Purchase**

2. Performa funnel berdasarkan **traffic source**

3. Analisis durasi waktu dari **View hingga Purchase**

4. Analisis distribusi revenue dan metrii monetisasi utama

<br><br>

## Overview Dataset
|event_id|	user_id|	event_type|	event_date|	product_id|	amount|	traffic_source|
|--------|---------|--------------|-----------|-----------|-------|---------------|
|8490	 |5024     |	page_view |	58:24.5	  |205        |[null] |	  	social    |
|2296	 |1713     |	page_view |	10:26.3   |201	      |[null] |	    organic   |
|3896	 |2558	   |page_view	  |11:09.0	  |404		  |[null] |     organic   |
|2297    |	1713   |add_to_cart   |	13:26.3	  |201		  |[null] |     organic   |
|2298	 |1713	   |checkout_start|	16:26.3   |201		  |[null] |     organic   |



<br>

## 1️⃣ Overall Funnel Conversion

```sql
WITH funnel_sales AS (
	SELECT
	COUNT(DISTINCT CASE WHEN event_type = 'page_view' THEN user_id END) AS stage_1_view,
	COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart' THEN user_id END) AS stage_2_add_cart,
	COUNT(DISTINCT CASE WHEN event_type = 'checkout_start' THEN user_id END) AS stage_3_checkout,
	COUNT(DISTINCT CASE WHEN event_type = 'payment_info' THEN user_id END) AS stage_4_payment,
	COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) AS stage_5_purchase

	FROM user_events
	WHERE MONTH(event_date) = 1
)
SELECT *
FROM funnel_sales

```
`Total User di Setiap Tahap Funnel`
|stage_1_view|	stage_2_add_cart|	stage_3_checkout|	stage_4_payment|	stage_5_purchase|
|------------|------------------|-------------------|------------------|--------------------|
|4435        |	1363            |	972             |	789            |	728             |

<br>

## Conversion Rate Antar Tahap

```sql
WITH funnel_sales AS (
	SELECT
	COUNT(DISTINCT CASE WHEN event_type = 'page_view' THEN user_id END) AS stage_1_view,
	COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart' THEN user_id END) AS stage_2_add_cart,
	COUNT(DISTINCT CASE WHEN event_type = 'checkout_start' THEN user_id END) AS stage_3_checkout,
	COUNT(DISTINCT CASE WHEN event_type = 'payment_info' THEN user_id END) AS stage_4_payment,
	COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) AS stage_5_purchase

	FROM user_events
	WHERE MONTH(event_date) = 1
)
SELECT
	stage_1_view,
	CONCAT(CAST(stage_2_add_cart * 100 / stage_1_view AS INT),'%') AS view_to_cart,
	CONCAT(CAST(stage_3_checkout * 100 / stage_2_add_cart AS INT),'%') AS cart_to_checkout,
	CONCAT(CAST(stage_4_payment * 100 / stage_3_checkout AS INT),'%') AS checkout_to_payment,
	CONCAT(CAST(stage_5_purchase * 100 / stage_4_payment AS INT),'%') AS payment_to_purchase,
	CONCAT(CAST(stage_5_purchase * 100 / stage_1_view AS INT),'%') AS view_to_purchase
FROM funnel_sales
```
`Result: `
|stage_1_view|	view_to_cart|	cart_to_checkout|	checkout_to_payment|	payment_to_purchase	|view_to_purchase|
|------------|--------------|-------------------|----------------------|------------------------|----------------|
|4435        |	30%         |	71%             |	81%                |	92%                 |	16%             |

<br>

|Coversion Stage | Conversion Rate |
|----------------|-----------------|
|View → Add to Cart | 30%          |
|Add to Cart → Checkout | 71%      |
|Checkout → Payment | 81%          |
|Payement → Purchase | 92%         |
|View → Purchase (Overall CVR) | 16% |

<br>

`Insight:`
* Dari **3.335 visitors**, hanya **728 user (16%)** yang berhasil melakukan pembelian.
* Drop terbesar terjadi pada tahan **View → Add to Cart(30%)** yang menunjukan bahwa sebagian besar pengunjung belum tertarik untuk menambahkan produk ke keranjang.
* Setelah masuk ke tahap checkout, conversion rate relatif tinggi (81% - 92%), yang mengindikasikan bahwa proses checkout dan pembayaran sudah cukup optimal.

<BR>

`Opportunity Improvement:`

Fokus optimasi sebaiknya dilakukan pada:
* Kualitas traffic
* Product page optimization
* CTA placement
* Promo atau insentif add-to-cart

<br>

## 2️⃣ Funnel Performance by Traffic Source
```sql
SELECT
	traffic_source AS source,
	COUNT(DISTINCT CASE WHEN event_type = 'page_view' THEN user_id END) AS views,
	COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart' THEN user_id END) AS add_to_cart,
	COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) AS purchase

FROM user_events
WHERE MONTH(event_date) = 1
GROUP BY traffic_source
ORDER BY COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) DESC
```
`Result:`
|source | views | add_to_cart |	purchase|
|-------|-------|-------------|---------|
|organic	|1821	|592	|304|
|paid_ads|	858|	312|	180|
|email	|453	|286	|153|
|social|	1303|	173|	91|

<br>

`Insight:`
#### Organic Traffic
* Memberikan jumlah visitor tertinggi
* Kontributor pembelian ter esar (304 purchases)

#### Paid Ads
* Conversion cukup baik dibandingkan jumlah traffic
* Perlu evaluasi ROI terhadap biaya iklan

#### Email Marketing
* Traffic paling kecil, namun conversion sangat tinggi
* Mengindikasikan audience email sudah warm & engaged

#### Social Media
* Traffic cukup besar (1.303) namun coversion rendah
*Kemungkinan audience masih dalam tahap awareness

#### Strategic Recommendation:
* Scale up Email Marketing
* Optimasi campaign Social Media agar lebih conversion-oriented.
* Evaluasi targeting Paid Ads untuk meningkatkan efisiensi

<br>

## 3️⃣ Time Funnel Analysis
```sql
WITH user_journey AS (
	SELECT
		user_id,
		MIN(CASE WHEN event_type = 'page_view' THEN event_date END) AS view_time,
		MIN(CASE WHEN event_type = 'add_to_cart' THEN event_date END) AS add_to_cart_time,
		MIN(CASE WHEN event_type = 'purchase' THEN event_date END) AS purchase_time
	FROM user_events
	WHERE MONTH(event_date) = 1
	GROUP BY user_id
	HAVING MIN(CASE WHEN event_type = 'purchase' THEN event_date END) IS NOT NULL
)
SELECT
	COUNT(user_id) AS total_cust,
	AVG(DATEDIFF(MINUTE, view_time, add_to_cart_time)) AS view_to_cart_minuutes,
	AVG(DATEDIFF(MINUTE, add_to_cart_time, purchase_time)) AS cart_to_purchase_minutes,
	AVG(DATEDIFF(MINUTE, view_time, purchase_time)) AS view_to_purchase_minutes
FROM user_journey
```
`Reslut`
|total_cust| view_to_cart_minuutes|	cart_to_purchase_minutes| view_to_purchase_minutes|
|----------|----------------------|-------------------------|-------------------------|
|728	   |11	                  |13	                    |24                       |


|Metric           |Average Time (Minutes) |
|-----------------|-----------------------|
|View → Add to Cart | 11 minutes          |
|Add to Cart → Purchase | 13 minutes      |
|View → Purchase | 24 minutes             |

<br>

`Insight:`
* Rata-rata customer menyelesaikan proses pembelian dalam 24 menit
* Waktu dari Add to Cart ke Purchase hanya 13 menit, menunjukan
    * Customer sudah memiliki intent tinggi
    * Proses checkout relatif cepat dan tidak kompleks

<br>

`Business Interpretation:`
Customer decision cycle tergolong cepat. Strategi seperti:
* Flash discount
* Countdown Timer
* Limited stock nontification
dapat semakin meningkatkan urgency dan cob=nversion

<br>

## 4️⃣ Revenue Funnel Analysis
```sql
WITH revenue_analyst AS (
	SELECT
		COUNT(DISTINCT CASE WHEN event_type = 'page_view' THEN user_id END) AS visitors,
		COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) AS buyers,
		COUNT(CASE WHEN event_type = 'purchase' THEN 1 END) AS total_orders,
		SUM(CASE WHEN event_type = 'purchase' THEN amount END) AS total_revenue

	FROM user_events
	WHERE MONTH(event_date) = 1
)
SELECT
	visitors,
	buyers,
	total_orders,
	ROUND(total_revenue,2) AS total_visitors,
	ROUND(total_revenue /total_orders, 2) AS avg_order_values,
	ROUND(total_revenue / buyers, 2) AS revenue_per_buyer,
	ROUND(total_revenue / visitors, 2) AS revenue_per_visitor

FROM revenue_analyst
```
`Result:`
|visitors| buyers| total_orders| total_visitors| avg_order_values| revenue_per_buyer|	revenue_per_visitor |
|--------|-------|-------------|---------------|-----------------|------------------|--------------------|
|4435    |	728  |  	728    |	78710.32   |	108.12       |	108.12          |	            17.75   |

<br>

`Insight`
* Total revenue bulan januari: 78,710.32
* AOV sebesar 108,12 menunjukan rata-rata pembelian per transaksi
* Revenue per visitor sebesar 17,75 menunjukan efektifitas monetisasi traffic secara keseluruhan
Karena total orders = total_buyers, dapat diasumsikan:
* Setiap buyer rata-ratamelakukan 1 transaksi dalam periode ini 

<br>

`Opportunity Impovment:`
* Upselling & bundling untuk meningkatkan AOV
* Retargeting campaign untuk meningkatkan repeat purchase
* Loyality progeam unutuk meningkatkan customer lifetime value (CLV)

<br><br>


# Executive Summary
* Coversion rate keseluruhan (View → Purchase) sebesar **16%**
* Bottleneck utama berada pada tahap **View → Add to Cart**
* Email marketing memiliki conversion tertinggi
* Customer journey relatif cepat (±24 menit)
* AOV sebesar 108,12 dengan total revenue 78k+

## Strategic Focus Area:
1. Optimasi product page untuk meningkatkan Add-to-Cart
2. Scale up email marketing
3. Optimasi traffic quality dari social media
4. Implement upselling strategy untuk meingkatkan AOV