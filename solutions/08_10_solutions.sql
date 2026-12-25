-- =====================================================================
-- 실습 문제 정답 : 08장(서브쿼리) ~ 10장(윈도우 함수)
--   힌트 = 막혔을 때 볼 실마리, 확인 = 맞게 풀었는지 보는 기준, 풀이 = 왜 이렇게 쓰는지
--   답은 하나가 아닙니다. 쓴 방법이 달라도 '확인' 과 결과가 같으면 맞은 것입니다.
--   결과가 다르면 앞 실습에서 데이터가 바뀐 것일 수 있습니다 → 실습 DB 초기화(교재 1장) 후 다시 실행
-- =====================================================================

-- @ex 08-Q1 가장 비싼 상품과 같은 분류에 속한 상품을 모두 조회하세요
-- 힌트: 먼저 가장 비싼 상품의 category_id 를 구하는 쿼리를 만들고, 괄호로 감싸 WHERE 에 넣으세요
-- 확인: 1행: 게이밍 노트북 X17 (이 분류에는 상품이 하나뿐)
-- 풀이: 괄호 안은 ORDER BY price DESC LIMIT 1 덕분에 값 하나만 돌려주므로 = 로 비교할 수 있다.
SELECT name, price FROM products
WHERE category_id = (SELECT category_id FROM products ORDER BY price DESC LIMIT 1);

-- @ex 08-Q2 평균 연봉보다 많이 받는 직원의 이름, 연봉, 평균과의 차이를 구하세요
-- 힌트: `(SELECT avg(salary) FROM employees)` 를 SELECT 절과 WHERE 절 두 곳에
-- 확인: 6행. 첫 행 김대표 15000, 차이 8240
-- 풀이: 평균은 6760. WHERE salary > avg(salary) 는 오류가 난다. 집계 함수는 서브쿼리로 감싸야 비교할 수 있다.
SELECT name, salary, salary - (SELECT round(avg(salary)) FROM employees) AS 평균대비
FROM employees
WHERE salary > (SELECT avg(salary) FROM employees)
ORDER BY salary DESC;

-- @ex 08-Q3 리뷰를 한 번도 남기지 않은 '구매 고객'을 NOT EXISTS 로 찾으세요
-- 힌트: 조건이 두 개입니다. 주문이 있다(`EXISTS`) 그리고 리뷰가 없다(`NOT EXISTS`)
-- 확인: 2행: 이서연, 한소율
-- 풀이: EXISTS 조건을 빼면 주문한 적도 없는 고객까지 나온다. 문제의 '구매 고객' 을 놓치지 않는 것이 핵심.
-- 풀이: NOT IN 으로 풀 때는 서브쿼리 결과에 NULL 이 섞이면 0행이 되므로 NOT EXISTS 가 안전하다.
SELECT c.customer_id, c.name FROM customers c
WHERE EXISTS     (SELECT 1 FROM orders o  WHERE o.customer_id = c.customer_id)
  AND NOT EXISTS (SELECT 1 FROM reviews r WHERE r.customer_id = c.customer_id)
ORDER BY c.customer_id;

-- @ex 08-Q4 각 고객의 마지막 주문일을 상관 서브쿼리로 구하세요 (고객 1~5)
-- 힌트: SELECT 절 서브쿼리에서 `o.customer_id = c.customer_id` 로 바깥 고객을 가리킵니다
-- 확인: 5행. 김민준 2026-06-25, 최지우 2025-10-20
-- 풀이: 바깥 고객 한 명마다 안쪽 쿼리가 한 번씩 실행된다(상관 서브쿼리).
-- 풀이: 주문이 없는 고객은 max 가 NULL 이 되어 빈칸으로 나온다. 19번 고객으로 바꿔 확인해 보자.
SELECT c.name,
       (SELECT max(o.order_date)::date FROM orders o WHERE o.customer_id = c.customer_id) AS 마지막주문
FROM customers c WHERE c.customer_id <= 5 ORDER BY c.customer_id;

-- @ex 09-Q1 고객 도시와 직원 근무지(부서 location)를 합쳐 중복 없는 도시 목록을 만드세요
-- 힌트: 중복을 없애며 합치는 것은 `UNION` (UNION ALL 은 중복 유지)
-- 확인: 8행: 광주, 대구, 대전, 부산, 서울, 수원, 인천, 판교
-- 풀이: 합치는 두 SELECT 는 컬럼 수와 자료형이 맞아야 한다. 컬럼 이름은 첫 번째 SELECT 를 따른다.
-- 풀이: ORDER BY 는 맨 끝에 한 번만 쓰고, 합친 결과 전체에 적용된다.
SELECT city FROM customers
UNION
SELECT location FROM departments
ORDER BY 1;

-- @ex 09-Q2 CTE 로 상품별 매출을 구한 뒤, 전체 매출의 10% 이상을 차지하는 상품만 출력하세요
-- 힌트: `WITH s AS (상품별 매출)` 을 만들고, 전체 매출은 `(SELECT sum(sales) FROM s)`
-- 확인: 4행. 울트라북 14 가 23.7% 로 1위 (취소 주문도 포함한 계산)
-- 풀이: CTE s 를 한 번 만들어 세 곳에서 다시 쓴다. 서브쿼리로 풀면 같은 집계를 세 번 적어야 한다.
-- 풀이: 문제에 취소 제외 조건이 없어 모두 더했다. orders 를 조인해 취소를 빼면 비중이 조금 달라진다.
WITH s AS (
    SELECT product_id, sum(quantity * unit_price) AS sales FROM order_items GROUP BY product_id
)
SELECT p.name, s.sales, round(100.0 * s.sales / (SELECT sum(sales) FROM s), 1) AS 비중
FROM s JOIN products p USING (product_id)
WHERE s.sales >= 0.1 * (SELECT sum(sales) FROM s)
ORDER BY s.sales DESC;

-- @ex 09-Q3 재귀 CTE 로 '오세훈' 사원부터 대표까지의 결재 라인을 출력하세요
-- 힌트: 시작은 오세훈 한 행. 다음 단계는 `e.emp_id = c.manager_id` 인 상사
-- 확인: 4행: 오세훈 → 임도윤 → 최개발 → 김대표
-- 풀이: UNION ALL 위쪽이 시작 행, 아래쪽이 '한 단계 위 상사' 를 찾는 반복이다. 더 찾을 상사가 없으면 멈춘다.
-- 풀이: 조인 방향을 거꾸로(e.manager_id = c.emp_id) 쓰면 상사가 아니라 부하 직원을 따라 내려간다.
WITH RECURSIVE chain AS (
    SELECT emp_id, name, job_title, manager_id, 1 AS lvl FROM employees WHERE name = '오세훈'
    UNION ALL
    SELECT e.emp_id, e.name, e.job_title, e.manager_id, c.lvl + 1
    FROM employees e JOIN chain c ON e.emp_id = c.manager_id
)
SELECT lvl, name, job_title FROM chain ORDER BY lvl;

-- @ex 09-Q4 '전자제품'(1) 아래의 모든 하위 분류에 속한 상품 수를 재귀 CTE 로 구하세요
-- 힌트: 1번에서 시작해 `c.parent_id = s.category_id` 로 내려가며 분류 번호를 모읍니다
-- 확인: 10
-- 풀이: 분류가 몇 단계든 끝까지 따라 내려가는 것이 재귀의 장점이다.
-- 풀이: WHERE parent_id = 1 만 쓰면 바로 아래 단계만 찾아 손자 분류(게이밍 노트북)의 상품이 빠진다.
WITH RECURSIVE sub AS (
    SELECT category_id FROM categories WHERE category_id = 1
    UNION ALL
    SELECT c.category_id FROM categories c JOIN sub s ON c.parent_id = s.category_id
)
SELECT count(*) AS 전자제품_상품수 FROM products WHERE category_id IN (SELECT category_id FROM sub);

-- @ex 10-Q1 고객별 주문에 순번을 매기고 각 고객의 첫 주문만 출력하세요 (고객 1~5)
-- 힌트: `ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date)` 를 서브쿼리로 감싸고 `rn = 1`
-- 확인: 5행. 고객 1번의 첫 주문은 4번, 고객 4번은 39번
-- 풀이: 윈도우 함수는 WHERE 에 쓸 수 없으므로 안쪽에서 번호를 매기고 바깥에서 거른다.
-- 풀이: 최근 주문을 원하면 ORDER BY order_date DESC 로 바꾸면 된다.
SELECT customer_id, order_id, order_date
FROM (SELECT o.*, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS rn
      FROM orders o) t
WHERE rn = 1 AND customer_id <= 5
ORDER BY customer_id;

-- @ex 10-Q2 분류별로 상품을 가격 순위로 매기고 분류 내 최고가와의 차이를 구하세요 (분류 4, 5, 6)
-- 힌트: 순위는 `DENSE_RANK()`, 분류의 최고가는 `max(price) OVER (PARTITION BY category_id)`
-- 확인: 9행. 분류 6 의 1위는 27인치 모니터, 무선 마우스는 5위이고 차이 300000
-- 풀이: 순위용 윈도우에는 ORDER BY 가 있어야 하지만 최고가용 윈도우에는 필요 없다. 그래서 정의가 두 개다.
SELECT category_id, name, price,
       DENSE_RANK() OVER w AS 순위,
       max(price) OVER (PARTITION BY category_id) - price AS 최고가와차이
FROM products
WHERE category_id IN (4, 5, 6)
WINDOW w AS (PARTITION BY category_id ORDER BY price DESC)
ORDER BY category_id, 순위;

-- @ex 10-Q3 2025년 월별 주문 수와 3개월 이동 합계를 구하세요
-- 힌트: 월별 주문 수를 CTE 로 만든 뒤 `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW`
-- 확인: 12행. 1월 6, 2월 13, 3월 22 … 12월 21
-- 풀이: 현재 행과 앞의 2행을 더한다. 첫 두 달은 앞 행이 모자라 있는 만큼만 더해진다.
-- 풀이: ROWS 부분을 빼면 1월부터의 누적 합계가 된다.
WITH m AS (
    SELECT date_trunc('month', order_date)::date AS 월, count(*) AS 주문수
    FROM orders WHERE order_date < '2026-01-01' GROUP BY 1
)
SELECT 월, 주문수,
       sum(주문수) OVER (ORDER BY 월 ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS 이동합계3
FROM m ORDER BY 월;

-- @ex 10-Q4 직원을 연봉 기준으로 상위/중위/하위 3그룹(NTILE)으로 나누고 그룹별 인원과 평균을 구하세요
-- 힌트: `NTILE(3) OVER (ORDER BY salary DESC)` 를 서브쿼리에서 만들고 바깥에서 GROUP BY
-- 확인: 3행. 그룹마다 5명, 평균 10520 / 5840 / 3920
-- 풀이: NTILE 은 금액 기준이 아니라 사람 수가 같아지도록 나눈다. 딱 나누어떨어지지 않으면 앞 그룹이 한 명 더 많다.
SELECT 그룹, count(*) AS 인원, round(avg(salary)) AS 평균연봉
FROM (SELECT salary, NTILE(3) OVER (ORDER BY salary DESC) AS 그룹 FROM employees) t
GROUP BY 그룹 ORDER BY 그룹;

-- @ex 10-Q5 고객 1번의 주문별 금액과 누적 구매액을 구하세요 (취소 제외)
-- 힌트: 주문별 합계를 먼저 GROUP BY 로 구하고, 그 합계를 다시 `sum(sum(…)) OVER (ORDER BY 주문일)`
-- 확인: 12행. 마지막 누적은 7692400
-- 풀이: 안쪽 sum 은 주문 한 건의 금액(GROUP BY), 바깥 sum … OVER 는 그 금액의 누적이다.
-- 풀이: 어렵게 느껴지면 주문별 금액을 CTE 로 먼저 만들고 바깥에서 누적해도 같은 결과가 나온다.
SELECT o.order_id, o.order_date::date,
       sum(oi.quantity * oi.unit_price) AS 금액,
       sum(sum(oi.quantity * oi.unit_price)) OVER (ORDER BY o.order_date) AS 누적
FROM orders o JOIN order_items oi USING (order_id)
WHERE o.customer_id = 1 AND o.status <> 'CANCELLED'
GROUP BY o.order_id, o.order_date
ORDER BY o.order_date;
