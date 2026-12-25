-- =====================================================================
-- 20장. 종합 프로젝트 - 쇼핑몰 매출 분석 리포트
--   지금까지 배운 JOIN, 집계, CTE, 윈도우 함수, 뷰를 모두 사용합니다.
-- =====================================================================

-- @ex 20-00 다시 실습할 때만 - 전에 만든 뷰 지우기
SET client_min_messages = warning;
DROP VIEW IF EXISTS v_sales CASCADE;
RESET client_min_messages;

-- @ex 20-01 분석용 기본 뷰 - 취소 제외 판매 라인
-- 취소를 뺀 '판매 한 줄' = 주문 1건 안의 상품 1종. 이후 모든 분석은 이 뷰에서 시작한다
CREATE VIEW v_sales AS
SELECT o.order_id, o.customer_id, o.emp_id, o.order_date,
       -- 월별 집계를 자주 하므로 '그 달 1일' 을 미리 만들어 둔다
       date_trunc('month', o.order_date)::date AS order_month,
       oi.product_id, p.category_id, oi.quantity,
       -- 현재 가격(products.price)이 아니라 주문 당시 가격(unit_price)으로 계산
       oi.quantity * oi.unit_price AS amount
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
WHERE o.status <> 'CANCELLED';
-- 확인: 행 수(판매라인)와 주문 수가 다른 이유는 한 주문에 상품이 여러 개일 수 있어서
SELECT count(*) AS 판매라인, count(DISTINCT order_id) AS 주문수 FROM v_sales;

-- @ex 20-02 핵심 KPI - 매출, 주문수, 구매고객수, 객단가(AOV)
SELECT sum(amount)                                AS 총매출,
       -- 한 주문이 여러 줄이므로 DISTINCT 를 빼면 주문 수가 부풀려진다
       count(DISTINCT order_id)                   AS 주문수,
       count(DISTINCT customer_id)                AS 구매고객수,
       -- 객단가 = 주문 한 건당 평균 금액
       round(sum(amount) / count(DISTINCT order_id)) AS 객단가
FROM v_sales;

-- @ex 20-03 전년 동월 대비(YoY) 매출 성장률 - 2026년 상반기
-- 1단계: 월별 매출 m
WITH m AS (
    SELECT order_month, sum(amount) AS sales FROM v_sales GROUP BY order_month
)
-- 2단계: 같은 m 을 두 번 쓴다. cur = 올해의 달, prev = 1년 전 같은 달
SELECT to_char(cur.order_month, 'YYYY-MM') AS 월,
       prev.sales AS 전년동월, cur.sales AS 당월,
       round(100.0 * (cur.sales - prev.sales) / prev.sales, 1) AS yoy
FROM m cur
-- LEFT JOIN : 작년 자료가 없는 달도 결과에 남긴다
LEFT JOIN m prev ON prev.order_month = cur.order_month - interval '1 year'
WHERE cur.order_month >= '2026-01-01'
ORDER BY cur.order_month;

-- @ex 20-04 RFM 분석 - 최근성(Recency), 빈도(Frequency), 금액(Monetary)
-- 1단계: 고객마다 마지막 구매 후 일수, 구매 횟수, 구매 금액을 구한다
WITH base AS (
    SELECT customer_id,
           -- 실습 데이터가 2026-06 에서 끝나므로 기준일을 2026-07-01 로 고정
           date '2026-07-01' - max(order_date)::date AS recency_days,
           count(DISTINCT order_id)                  AS frequency,
           sum(amount)                               AS monetary
    FROM v_sales GROUP BY customer_id
-- 2단계: NTILE(3) 으로 고객을 3등분해 1 ~ 3점을 준다
), scored AS (
    SELECT *,
           NTILE(3) OVER (ORDER BY recency_days DESC) AS r,   -- 최근일수록 3점
           NTILE(3) OVER (ORDER BY frequency)         AS f,
           NTILE(3) OVER (ORDER BY monetary)          AS m
    FROM base
)
-- 3단계: 점수를 이어 붙이고(예: 333) 합계로 고객 그룹을 나눈다
SELECT c.name, s.recency_days, s.frequency, s.monetary,
       concat(s.r, s.f, s.m) AS rfm,
       CASE WHEN s.r + s.f + s.m >= 8 THEN '최우수'
            WHEN s.r = 1               THEN '이탈위험'
            ELSE '일반' END AS 세그먼트
FROM scored s JOIN customers c USING (customer_id)
ORDER BY s.r + s.f + s.m DESC, s.monetary DESC
LIMIT 8;

-- @ex 20-05 재구매율 - 2회 이상 구매한 고객 비율
-- 1단계: 고객마다 주문한 횟수 n
WITH cnt AS (
    SELECT customer_id, count(DISTINCT order_id) AS n FROM v_sales GROUP BY customer_id
)
-- 2단계: 전체 고객 중 n 이 2 이상인 고객의 비율
SELECT count(*) AS 구매고객,
       count(*) FILTER (WHERE n >= 2) AS 재구매고객,
       round(100.0 * count(*) FILTER (WHERE n >= 2) / count(*), 1) AS 재구매율
FROM cnt;

-- @ex 20-06 분기 코호트 - 첫 구매 분기별로 이후 분기에 다시 산 고객 수
-- 1단계: 고객마다 첫 구매 분기(코호트)를 정한다
WITH first AS (
    SELECT customer_id, date_trunc('quarter', min(order_date))::date AS cohort
    FROM v_sales GROUP BY customer_id
-- 2단계: 구매할 때마다 첫 구매에서 몇 분기 지났는지(q)를 구한다
--         (연 차이 × 4) + (월 차이 ÷ 3) = 분기 차이. DISTINCT 로 같은 분기는 한 번만
), activity AS (
    SELECT DISTINCT v.customer_id, f.cohort,
           (EXTRACT(YEAR FROM age(date_trunc('quarter', v.order_date), f.cohort)) * 4
            + EXTRACT(MONTH FROM age(date_trunc('quarter', v.order_date), f.cohort)) / 3)::int AS q
    FROM v_sales v JOIN first f USING (customer_id)
)
-- 3단계: q 값마다 고객 수를 세어 옆으로 펼친다
SELECT to_char(cohort, 'YYYY-"Q"Q') AS 코호트,
       count(*) FILTER (WHERE q = 0) AS q0,
       count(*) FILTER (WHERE q = 1) AS q1,
       count(*) FILTER (WHERE q = 2) AS q2,
       count(*) FILTER (WHERE q = 3) AS q3,
       count(*) FILTER (WHERE q = 4) AS q4
FROM activity
GROUP BY cohort
ORDER BY cohort;

-- @ex 20-07 장바구니 분석 - 함께 많이 팔린 상품 쌍
-- 같은 표를 두 번 조인해 '한 주문 안의 상품 두 개' 짝을 만든다
SELECT pa.name AS 상품1, pb.name AS 상품2, count(*) AS 함께주문
FROM order_items a
-- a.product_id < b.product_id : (A,B)와 (B,A)를 한 번만 세고, 자기 자신과의 짝은 뺀다
JOIN order_items b ON a.order_id = b.order_id AND a.product_id < b.product_id
JOIN products pa ON pa.product_id = a.product_id
JOIN products pb ON pb.product_id = b.product_id
GROUP BY pa.name, pb.name
HAVING count(*) >= 3
ORDER BY 함께주문 DESC, 상품1
LIMIT 5;

-- @ex 20-08 상품 성과표 - 매출 순위 + 평균 평점 + 분류 내 비중
-- 1단계: 상품별 매출과 판매 수량
WITH sales AS (
    SELECT product_id, category_id, sum(amount) AS sales, sum(quantity) AS qty
    FROM v_sales GROUP BY product_id, category_id
-- 2단계: 상품별 평균 평점과 리뷰 수. 매출과 따로 집계해야 행이 불어나지 않는다
), rating AS (
    SELECT product_id, round(avg(rating), 2) AS avg_rating, count(*) AS reviews
    FROM reviews GROUP BY product_id
)
-- 3단계: 두 결과를 상품으로 합친다
SELECT RANK() OVER (ORDER BY s.sales DESC) AS 순위,
       p.name, s.sales AS 매출, s.qty AS 수량,
       COALESCE(r.avg_rating, 0) AS 평점, COALESCE(r.reviews, 0) AS 리뷰수,
       round(100.0 * s.sales / sum(s.sales) OVER (PARTITION BY s.category_id), 1) AS 분류내비중
FROM sales s
JOIN products p USING (product_id)
-- 리뷰가 없는 상품도 남기려고 LEFT JOIN, 없는 평점은 COALESCE 로 0
LEFT JOIN rating r USING (product_id)
ORDER BY 순위
LIMIT 8;

-- @ex 20-09 영업사원 실적 - 담당 매출과 팀 내 순위
SELECT e.name, e.job_title,
       count(DISTINCT v.order_id) AS 담당주문,
       sum(v.amount) AS 담당매출,
       -- GROUP BY 로 직원별 합계를 낸 뒤 그 합계에 순위를 매긴다
       RANK() OVER (ORDER BY sum(v.amount) DESC) AS 순위
-- JOIN 이므로 담당 직원이 없는(emp_id 가 NULL) 온라인 주문은 빠진다
FROM v_sales v JOIN employees e ON e.emp_id = v.emp_id
GROUP BY e.emp_id, e.name, e.job_title
ORDER BY 순위;

-- @ex 20-10 리포트를 함수로 - 기간을 넣으면 분류별 매출을 돌려준다
-- 시작일(p_from) 이상, 종료일(p_to) 미만의 매출을 분류별로 돌려준다
CREATE OR REPLACE FUNCTION sales_report(p_from DATE, p_to DATE)
RETURNS TABLE (category TEXT, orders BIGINT, sales NUMERIC, share NUMERIC)
LANGUAGE sql STABLE
AS $$
    SELECT c.name::text, count(DISTINCT v.order_id), sum(v.amount),
           -- 안쪽 sum = 분류별 매출, 바깥 sum(…) OVER () = 전체 매출 → 비중
           round(100.0 * sum(v.amount) / sum(sum(v.amount)) OVER (), 1)
    FROM v_sales v JOIN categories c USING (category_id)
    WHERE v.order_date >= p_from AND v.order_date < p_to
    GROUP BY c.name
    ORDER BY 3 DESC;
$$;
-- 종료일은 포함하지 않으므로 4 ~ 6월(2분기)이 된다
SELECT * FROM sales_report('2026-04-01', '2026-07-01');
