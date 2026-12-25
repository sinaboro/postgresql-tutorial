-- =====================================================================
-- 10장. 윈도우 함수 - 행을 유지한 채 집계/순위/이전 행 비교
-- =====================================================================

-- @ex 10-01 GROUP BY vs 윈도우 함수 - 행이 줄어들지 않는다
-- OVER 가 붙으면 윈도우 함수. 행을 줄이지 않고 행마다 계산 결과를 옆에 붙인다
SELECT name, dept_id, salary,
       -- OVER () : 괄호가 비어 있으면 조회된 행 전체가 한 묶음
       round(avg(salary) OVER ())              AS 전체평균,
       -- PARTITION BY dept_id : 부서가 같은 행끼리 묶어서 평균
       round(avg(salary) OVER (PARTITION BY dept_id)) AS 부서평균
FROM employees
-- WHERE 가 먼저 실행되므로 '전체평균' 도 2번·4번 부서 직원만의 평균이다
WHERE dept_id IN (2, 4)
ORDER BY dept_id, salary DESC;

-- @ex 10-02 순위 함수 - ROW_NUMBER, RANK, DENSE_RANK 비교
SELECT name, stock,
       -- OVER (ORDER BY stock) : 재고가 적은 행부터 차례로 번호를 매긴다
       ROW_NUMBER() OVER (ORDER BY stock) AS row_number,
       -- RANK 는 동점 다음 순위를 건너뛰고(1,1,3), DENSE_RANK 는 건너뛰지 않는다(1,1,2)
       RANK()       OVER (ORDER BY stock) AS rank,
       DENSE_RANK() OVER (ORDER BY stock) AS dense_rank
FROM products
WHERE stock <= 15            -- 재고가 적은 순서로 순위
ORDER BY stock, name;

-- @ex 10-03 그룹별 순위 - 부서별 연봉 순위
SELECT d.name AS 부서, e.name, e.salary,
       -- PARTITION BY 로 부서를 나누고, 그 안에서 연봉이 높은 순(DESC)으로 순위.
       -- 부서가 바뀌면 순위는 다시 1부터 시작한다
       RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS 부서내순위
FROM employees e JOIN departments d ON e.dept_id = d.dept_id
WHERE e.dept_id IN (2, 4)
ORDER BY d.name, 부서내순위;

-- @ex 10-04 TOP-N per group - 분류별 가장 많이 팔린 상품 1개
-- 바깥 쿼리: 안쪽에서 매긴 번호(rn)가 1인 행, 즉 분류마다 1등만 남긴다
SELECT 분류, 상품, 판매수량
FROM (
    -- 안쪽 쿼리: 상품별 판매수량을 구한 뒤(GROUP BY) 분류 안에서 많이 팔린 순으로 번호를 매긴다
    SELECT c.name AS 분류, p.name AS 상품, sum(oi.quantity) AS 판매수량,
           ROW_NUMBER() OVER (PARTITION BY c.category_id
                              -- 수량이 같으면 product_id 가 작은 상품이 먼저 → 실행할 때마다 같은 결과
                              ORDER BY sum(oi.quantity) DESC, p.product_id) AS rn
    FROM order_items oi
    JOIN products p   ON oi.product_id = p.product_id
    JOIN categories c ON p.category_id = c.category_id
    GROUP BY c.category_id, c.name, p.product_id, p.name
) t
WHERE rn = 1
ORDER BY 판매수량 DESC;

-- @ex 10-05 누적 합계 - 2026년 월별 매출과 누적 매출
-- 1단계: 월별 매출을 먼저 구한다 (취소 주문은 매출이 아니므로 제외)
WITH monthly AS (
    -- date_trunc('month') : 날짜를 그 달 1일로 맞춰 같은 달끼리 묶는다
    SELECT date_trunc('month', o.order_date)::date AS 월,
           sum(oi.quantity * oi.unit_price) AS 매출
    FROM orders o JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status <> 'CANCELLED' AND o.order_date >= '2026-01-01'
    GROUP BY 1
)
-- 2단계: 구해 둔 월별 매출 옆에 누적과 비중을 붙인다
SELECT 월, 매출,
       -- ORDER BY 가 있으면 '첫 달부터 현재 행까지' 의 합 → 누적
       sum(매출) OVER (ORDER BY 월) AS 누적매출,
       -- ORDER BY 가 없으면 전체 합 → 비중의 분모. 100.0 으로 곱해 소수 계산을 한다
       round(100.0 * 매출 / sum(매출) OVER (), 1) AS 비중
FROM monthly
ORDER BY 월;

-- @ex 10-06 LAG / LEAD - 전월 대비 증감률
WITH monthly AS (
    SELECT date_trunc('month', o.order_date)::date AS 월,
           sum(oi.quantity * oi.unit_price) AS 매출
    FROM orders o JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status <> 'CANCELLED' AND o.order_date >= '2026-01-01'
    GROUP BY 1
)
-- LAG(매출) : 월 순서로 놓았을 때 바로 앞 행(전월)의 매출. 첫 달은 앞 행이 없어 NULL
SELECT 월, 매출,
       LAG(매출) OVER (ORDER BY 월) AS 전월매출,
       -- 증감률 = (이번 달 - 전월) / 전월 × 100. 첫 달은 NULL 이 섞여 결과도 NULL
       round(100.0 * (매출 - LAG(매출) OVER (ORDER BY 월))
             / LAG(매출) OVER (ORDER BY 월), 1) AS 증감률
FROM monthly
ORDER BY 월;

-- @ex 10-07 고객별 직전 주문과의 간격 (재구매 주기)
SELECT customer_id, order_id, order_date::date,
       -- 날짜끼리 빼면 며칠 차이인지 정수로 나온다. 첫 주문은 이전 주문이 없어 NULL
       order_date::date - LAG(order_date::date) OVER w AS 이전주문후_일수
FROM orders
WHERE customer_id = 1
-- 같은 OVER 정의에 w 라는 이름을 붙였다 → 위에서 OVER w 로 짧게 쓴다
WINDOW w AS (PARTITION BY customer_id ORDER BY order_date)
ORDER BY order_date
LIMIT 6;

-- @ex 10-08 이동 평균 - 윈도우 프레임 (ROWS BETWEEN)
-- 1단계: 날짜별 주문 수
WITH daily AS (
    SELECT order_date::date AS d, count(*) AS cnt
    FROM orders WHERE order_date >= '2026-05-01'
    GROUP BY 1
)
SELECT d, cnt,
       -- 2 PRECEDING ~ CURRENT ROW : 앞의 2행 + 현재 행, 모두 3행의 평균
       -- 주의: '3일' 이 아니라 '3행' 이다. 주문이 없는 날은 행이 없어 건너뛴다
       round(avg(cnt) OVER (ORDER BY d ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS 이동평균3
FROM daily
ORDER BY d
LIMIT 8;

-- @ex 10-09 FIRST_VALUE / LAST_VALUE - 프레임을 전체로 지정해야 하는 이유
SELECT name, category_id, price,
       -- 가격순으로 놓았을 때 첫 행 = 최저가, 마지막 행 = 최고가
       FIRST_VALUE(name) OVER w AS 최저가상품,
       LAST_VALUE(name)  OVER w AS 최고가상품
FROM products
WHERE category_id IN (4, 5)
-- UNBOUNDED PRECEDING = 묶음의 처음, UNBOUNDED FOLLOWING = 묶음의 끝
WINDOW w AS (PARTITION BY category_id ORDER BY price
             ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING);

-- @ex 10-10 NTILE / PERCENT_RANK - 고객을 구매액 기준 4개 그룹으로
-- 1단계: 고객별 총 구매액
WITH s AS (
    SELECT o.customer_id, sum(oi.quantity * oi.unit_price) AS total
    FROM orders o JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY o.customer_id
)
SELECT customer_id, total,
       -- NTILE(4) : 구매액이 큰 순으로 줄 세워 4등분. 1 이 가장 많이 산 그룹
       NTILE(4) OVER (ORDER BY total DESC) AS 분위,
       -- PERCENT_RANK : 0(가장 적음) ~ 1(가장 많음). round(…, 2) 는 numeric 만 받아서 형변환
       round(PERCENT_RANK() OVER (ORDER BY total)::numeric, 2) AS 백분위
FROM s
ORDER BY total DESC
LIMIT 8;

-- @ex 10-11 윈도우 함수는 WHERE 에서 쓸 수 없다 [error]
-- WHERE 는 윈도우 함수보다 먼저 실행된다. 아직 번호가 없으니 조건으로 쓸 수 없어 오류
-- 해결: 10-04 처럼 서브쿼리 안에서 번호를 매기고 바깥 WHERE 에서 거른다
SELECT name, price FROM products
WHERE ROW_NUMBER() OVER (ORDER BY price DESC) <= 3;
