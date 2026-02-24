-- define funnel_sales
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




-- coversion rate through the funnel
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




-- funnel by source
SELECT
	traffic_source AS source,
	COUNT(DISTINCT CASE WHEN event_type = 'page_view' THEN user_id END) AS views,
	COUNT(DISTINCT CASE WHEN event_type = 'add_to_cart' THEN user_id END) AS add_to_cart,
	COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) AS purchase

FROM user_events
WHERE MONTH(event_date) = 1
GROUP BY traffic_source
ORDER BY COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) DESC




-- time analyst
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



-- revenue funnel analyst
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



SELECT *
FROM user_events
