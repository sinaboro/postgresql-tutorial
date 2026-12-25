-- =====================================================================
-- 13장. 인덱스와 실행 계획 - 빠른 쿼리 만들기
--   실행 계획의 cost/시간 숫자는 PC 마다 다릅니다. 교안은 COSTS OFF 로 구조만 보여 줍니다.
-- =====================================================================

-- @ex 13-00 다시 실습할 때만 - 전에 만든 표와 인덱스 지우기
-- big_orders 를 지우면 그 표의 인덱스도 함께 지워진다
SET client_min_messages = warning;
DROP TABLE IF EXISTS big_orders;
RESET client_min_messages;

-- @ex 13-01 실습용 대용량 테이블 만들기 (100만 건)
SELECT setseed(0.42);                                  -- 난수 고정
-- generate_series 가 만든 숫자 g 하나가 주문 한 건이 된다. random() 은 0 이상 1 미만의 난수
CREATE TABLE big_orders AS
SELECT g                                               AS id,
       -- 고객 번호 1 ~ 100000
       (random() * 99999)::int + 1                     AS customer_id,
       -- 2024-01-01 부터 900일 사이의 아무 때
       timestamp '2024-01-01' + random() * interval '900 days' AS order_date,
       -- 배열에서 1 ~ 4번째 값 하나를 고른다
       (ARRAY['PAID','SHIPPED','DELIVERED','CANCELLED'])[1 + (random() * 3)::int] AS status,
       round((random() * 500000)::numeric, -2)        AS amount
FROM generate_series(1, 1000000) AS g;
-- PRIMARY KEY 를 만들면 id 인덱스도 자동으로 생긴다
ALTER TABLE big_orders ADD PRIMARY KEY (id);
-- 통계를 새로 모은다. 통계가 있어야 옵티마이저가 알맞은 계획을 고른다
ANALYZE big_orders;
SELECT count(*), pg_size_pretty(pg_total_relation_size('big_orders')) AS 크기 FROM big_orders;

-- @ex 13-02 인덱스가 없을 때 - Seq Scan (전체 테이블 읽기)
-- EXPLAIN 만 쓰면 쿼리를 실행하지 않고 계획만 보여 준다
-- COSTS OFF : PC 마다 다른 예상 비용 숫자를 숨긴다
EXPLAIN (COSTS OFF)
SELECT * FROM big_orders WHERE customer_id = 12345;

-- @ex 13-03 EXPLAIN ANALYZE - 실제로 실행해서 읽은 행 수 확인
-- ANALYZE 를 붙이면 쿼리를 실제로 실행하고 진짜 행 수(rows)를 보여 준다
-- 주의: UPDATE / DELETE 에 쓰면 데이터가 정말 바뀐다 → BEGIN … ROLLBACK 안에서 실행
-- Rows Removed by Filter = 읽었지만 조건에 안 맞아 버린 행. 클수록 헛수고가 많다
EXPLAIN (ANALYZE, BUFFERS OFF, COSTS OFF, TIMING OFF, SUMMARY OFF)
SELECT * FROM big_orders WHERE customer_id = 12345;

-- @ex 13-04 B-tree 인덱스 생성 후 - Index/Bitmap Scan 으로 바뀐다
-- customer_id 를 정렬해 둔 '찾아보기' 를 만든다
CREATE INDEX idx_big_orders_customer ON big_orders (customer_id);
-- 13-03 과 똑같은 쿼리. 계획이 Seq Scan 에서 Bitmap(인덱스) 방식으로 바뀐 것을 비교한다
EXPLAIN (ANALYZE, BUFFERS OFF, COSTS OFF, TIMING OFF, SUMMARY OFF)
SELECT * FROM big_orders WHERE customer_id = 12345;

-- @ex 13-05 인덱스가 있을 때와 없을 때 속도 비교 (숫자는 환경마다 다름)
-- 아래 세 줄의 맨 앞 '-- ' 를 지우고 하나씩 실행하며 결과 아래에 나오는 실행 시간을 비교한다
-- 비교가 끝나면 13-04 의 CREATE INDEX 를 다시 실행해 인덱스를 되살린다
-- SELECT count(*) FROM big_orders WHERE customer_id = 12345;  -- 인덱스 O : 수 ms
-- DROP INDEX idx_big_orders_customer;
-- SELECT count(*) FROM big_orders WHERE customer_id = 12345;  -- 인덱스 X : 수십 ms
SELECT indexname, indexdef FROM pg_indexes WHERE tablename = 'big_orders';

-- @ex 13-06 복합 인덱스 - 컬럼 순서가 중요하다 (왼쪽부터 사용)
-- (status, order_date) : status 로 먼저 정렬하고, 같은 status 안에서 날짜로 정렬
CREATE INDEX idx_big_status_date ON big_orders (status, order_date);
-- 두 조건이 모두 인덱스 컬럼 → Index Cond 에 둘 다 나온다
EXPLAIN (COSTS OFF)
SELECT count(*) FROM big_orders
WHERE status = 'CANCELLED' AND order_date >= '2026-01-01';
-- 두 번째 컬럼만 조건으로 쓰면: 17 이하 버전은 인덱스를 거의 못 쓰고,
-- 18 부터는 선두 컬럼 값의 종류가 적을 때 skip scan 으로 활용할 수 있다
EXPLAIN (COSTS OFF)
SELECT count(*) FROM big_orders WHERE order_date >= '2026-06-01';

-- @ex 13-07 인덱스를 못 쓰는 경우 1 - 컬럼에 함수/연산을 씌우면
-- customer_id + 0 은 customer_id 와 값이 같지만, 인덱스에는 '+ 0 한 값' 이 없다
-- → 100만 행을 모두 읽어 계산해 본다(Seq Scan). 컬럼은 가공하지 않고 써야 한다
EXPLAIN (COSTS OFF)
SELECT * FROM big_orders WHERE customer_id + 0 = 12345;

-- @ex 13-08 표현식 인덱스 - 대소문자 무시 검색
-- email 이 아니라 '소문자로 바꾼 email' 을 인덱스에 저장한다
CREATE INDEX idx_customers_lower_email ON customers (lower(email));
SET enable_seqscan = off;                 -- 작은 테이블이라 강제로 인덱스 사용을 확인
EXPLAIN (COSTS OFF)
-- WHERE 의 식이 인덱스를 만들 때의 식 lower(email) 과 똑같아야 인덱스를 쓴다
SELECT * FROM customers WHERE lower(email) = 'minjun@example.com';
RESET enable_seqscan;

-- @ex 13-09 부분 인덱스 - 자주 찾는 일부 행만 인덱싱
-- WHERE 를 붙이면 조건에 맞는 행(PAID)만 인덱스에 들어가 크기가 작아진다
CREATE INDEX idx_big_pending ON big_orders (order_date) WHERE status = 'PAID';
SELECT indexname, pg_size_pretty(pg_relation_size(indexname::regclass)) AS 크기
FROM pg_indexes WHERE tablename = 'big_orders' ORDER BY indexname;

-- @ex 13-10 LIKE 검색과 인덱스 - 앞부분 일치만 B-tree 가 도움
-- text_pattern_ops : LIKE '앞부분%' 검색에 쓸 수 있는 방식으로 인덱스를 만든다
CREATE INDEX idx_products_name ON products (name text_pattern_ops);
SET enable_seqscan = off;
-- 앞 글자를 알면 정렬된 인덱스에서 시작 위치를 찾을 수 있지만, 뒷글자만 알면 찾을 수 없다
EXPLAIN (COSTS OFF) SELECT * FROM products WHERE name LIKE '스마트%';   -- 인덱스 가능
EXPLAIN (COSTS OFF) SELECT * FROM products WHERE name LIKE '%노트북';   -- 불가
RESET enable_seqscan;

-- @ex 13-11 JOIN 실행 계획 읽기 - Hash Join / Nested Loop
-- 들여쓰기가 깊은 줄이 먼저 실행된다. 안쪽(아래)에서 바깥쪽(위)으로 읽는다
-- Hash Join : 작은 표(customers)로 해시 표를 만들어 두고, 큰 표의 행마다 짝을 찾는다
EXPLAIN (COSTS OFF)
SELECT c.name, count(*)
FROM customers c JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.name;

-- @ex 13-12 외래 키 컬럼에는 인덱스를 직접 만들어야 한다
-- orders 에 걸린 외래 키 목록. 외래 키를 만들어도 인덱스는 저절로 생기지 않는다
SELECT conrelid::regclass AS 테이블, conname AS 외래키
FROM pg_constraint WHERE contype = 'f' AND conrelid = 'orders'::regclass;
-- 그래서 조인과 부모 행 삭제 검사에 쓰이는 외래 키 컬럼에 직접 인덱스를 만든다
CREATE INDEX idx_orders_customer ON orders (customer_id);
CREATE INDEX idx_order_items_product ON order_items (product_id);

-- @ex 13-13 사용되지 않는 인덱스 찾기 (통계 뷰)
-- idx_scan 이 0 이면 만든 뒤 한 번도 쓰이지 않은 인덱스 → 삭제 후보
-- (PRIMARY KEY 인덱스는 중복을 막는 일을 하므로 0 이어도 지우지 않는다)
SELECT relname AS 테이블, indexrelname AS 인덱스, idx_scan AS 사용횟수
FROM pg_stat_user_indexes
WHERE relname = 'big_orders'
ORDER BY indexrelname;
