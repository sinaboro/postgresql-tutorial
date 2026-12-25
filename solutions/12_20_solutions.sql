-- =====================================================================
-- 실습 문제 정답 : 12장(뷰) ~ 20장(종합)   (19장 Python 문제는 python/ex_answers.py)
--   힌트 = 막혔을 때 볼 실마리, 확인 = 맞게 풀었는지 보는 기준, 풀이 = 왜 이렇게 쓰는지
--   답은 하나가 아닙니다. 쓴 방법이 달라도 '확인' 과 결과가 같으면 맞은 것입니다.
--   결과가 다르면 앞 실습에서 데이터가 바뀐 것일 수 있습니다 → 실습 DB 초기화(교재 1장) 후 다시 실행
-- =====================================================================

-- @ex 12-Q1 상품명, 분류명, 판매수량, 평균평점을 보여 주는 뷰 v_product_summary 를 만들고 판매수량 상위 3개를 조회하세요
-- 힌트: 판매수량과 평균평점은 SELECT 절의 스칼라 서브쿼리로 각각 구하면 안전합니다
-- 확인: 1위 콜드브루 원액 54개, 평점 4.14
-- 풀이: order_items 와 reviews 를 한꺼번에 조인하면 (판매 행 × 리뷰 행)으로 불어나 수량이 부풀려진다.
-- 풀이: 팔린 적 없는 상품은 sum 이 NULL 이므로 COALESCE 로 0 을 넣었다.
DROP VIEW IF EXISTS v_product_summary;
CREATE VIEW v_product_summary AS
SELECT p.product_id, p.name, c.name AS category,
       COALESCE((SELECT sum(quantity) FROM order_items oi WHERE oi.product_id = p.product_id), 0) AS sold_qty,
       (SELECT round(avg(rating), 2) FROM reviews r WHERE r.product_id = p.product_id) AS avg_rating
FROM products p JOIN categories c ON c.category_id = p.category_id;
SELECT name, category, sold_qty, avg_rating FROM v_product_summary ORDER BY sold_qty DESC LIMIT 3;

-- @ex 12-Q2 등급별 고객 수와 총구매액을 담은 머티리얼라이즈드 뷰를 만들고 조회하세요
-- 힌트: `CREATE MATERIALIZED VIEW 이름 AS SELECT …`. 고객 수는 `count(DISTINCT …)`
-- 확인: 4행. GOLD 38588200, BRONZE 7명 (주문 없는 고객은 빠짐, 취소 주문 포함)
-- 풀이: 조인하면 고객 한 명이 여러 행이 되므로 DISTINCT 로 센다.
-- 풀이: 결과를 저장해 두는 뷰라서 주문이 추가되어도 REFRESH MATERIALIZED VIEW 를 해야 바뀐다.
-- 풀이: BRONZE 고객은 9명이지만 주문이 없는 2명이 JOIN 에서 빠져 7 이다.
DROP MATERIALIZED VIEW IF EXISTS mv_grade_sales;
CREATE MATERIALIZED VIEW mv_grade_sales AS
SELECT c.grade, count(DISTINCT c.customer_id) AS customers, sum(oi.quantity * oi.unit_price) AS sales
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.grade;
SELECT * FROM mv_grade_sales ORDER BY sales DESC;

-- @ex 13-Q1 orders 에서 (customer_id, order_date) 복합 인덱스를 만들고, 고객 8번의 최근 주문 3건 조회 계획을 확인하세요
-- 힌트: `(customer_id, order_date DESC)`. 표가 작아 인덱스를 안 쓰면 `SET enable_seqscan = off` 로 확인
-- 확인: 계획에 Index Scan using idx_orders_cust_date 가 있고 Sort 가 없음
-- 풀이: 인덱스 안에 이미 고객별·최근순으로 정렬되어 있어 앞의 3건만 읽고 끝난다. 그래서 Sort 단계가 사라진다.
-- 풀이: enable_seqscan 은 확인용이므로 RESET 으로 꼭 되돌린다.
DROP INDEX IF EXISTS idx_orders_cust_date;
CREATE INDEX idx_orders_cust_date ON orders (customer_id, order_date DESC);
SET enable_seqscan = off;
EXPLAIN (COSTS OFF)
SELECT order_id, order_date FROM orders WHERE customer_id = 8 ORDER BY order_date DESC LIMIT 3;
RESET enable_seqscan;

-- @ex 13-Q2 다음 조건 중 일반 B-tree 인덱스(email)를 쓸 수 없는 것은? 표현식 인덱스로 해결하세요: WHERE upper(email) = 'JIHO@EXAMPLE.COM'
-- 힌트: WHERE 에 쓴 식과 똑같은 식으로 인덱스를 만듭니다: `ON customers (upper(email))`
-- 확인: 계획에 Index Scan using idx_customers_upper_email 이 보임
-- 풀이: email 인덱스에는 원래 값이 정렬되어 있을 뿐 대문자로 바꾼 값은 없다. 그래서 upper(email) 조건에는 쓸 수 없다.
-- 풀이: lower(email) 로 만든 인덱스도 upper(email) 조건에는 쓰이지 않는다. 식이 정확히 같아야 한다.
DROP INDEX IF EXISTS idx_customers_upper_email;
CREATE INDEX idx_customers_upper_email ON customers (upper(email));
SET enable_seqscan = off;
EXPLAIN (COSTS OFF) SELECT name FROM customers WHERE upper(email) = 'JIHO@EXAMPLE.COM';
RESET enable_seqscan;

-- @ex 14-Q1 wallet(id, balance≥0) 에서 1번→2번으로 7,000원 이체를 트랜잭션으로 처리하되 잔액이 부족하면 전체 취소되는 것을 확인하세요 [error]
-- 힌트: 1번에 5,000원만 넣고 시작합니다. 잔액 부족은 `CHECK (balance >= 0)` 가 막아 줍니다
-- 확인: 오류가 난 뒤 잔액이 1번 5000, 2번 0 그대로
-- 풀이: 2번 입금은 성공했지만 1번 출금이 CHECK 에 걸려 실패했다 → 트랜잭션 전체가 취소되어 입금도 없던 일이 된다.
-- 풀이: 오류 뒤에는 COMMIT 을 써도 ROLLBACK 된다. DBeaver 에서 실행이 멈췄다면 ROLLBACK; 을 직접 실행한다.
DROP TABLE IF EXISTS wallet;
CREATE TABLE wallet (id INT PRIMARY KEY, balance INT NOT NULL CHECK (balance >= 0));
INSERT INTO wallet VALUES (1, 5000), (2, 0);
BEGIN;
UPDATE wallet SET balance = balance + 7000 WHERE id = 2;
UPDATE wallet SET balance = balance - 7000 WHERE id = 1;    -- 실패
COMMIT;                                                       -- → ROLLBACK
SELECT * FROM wallet ORDER BY id;

-- @ex 14-Q2 wallet 에서 1번의 1,000원을 2번에게 보내는 중에 실수로 2번에 99,999원을 넣었습니다. SAVEPOINT 로 그 입금만 취소하고 올바르게 끝내세요
-- 힌트: 출금 직후 `SAVEPOINT sp;` → 잘못된 입금 → `ROLLBACK TO SAVEPOINT sp;` → 올바른 입금 → `COMMIT;`
-- 확인: 14-Q1 바로 뒤에 풀면 1번 4000, 2번 1000
-- 풀이: SAVEPOINT 는 게임의 중간 저장과 같다. 저장한 뒤의 일만 되돌아가고, 그 앞의 출금은 그대로 남는다.
-- 풀이: 그냥 ROLLBACK 을 쓰면 출금까지 모두 취소되어 처음부터 다시 해야 한다.
BEGIN;
UPDATE wallet SET balance = balance - 1000 WHERE id = 1;     -- 출금
SAVEPOINT sp;                                                -- 여기까지 저장
UPDATE wallet SET balance = balance + 99999 WHERE id = 2;    -- 실수!
ROLLBACK TO SAVEPOINT sp;                                    -- 실수한 입금만 취소
UPDATE wallet SET balance = balance + 1000 WHERE id = 2;     -- 올바른 입금
COMMIT;
SELECT * FROM wallet ORDER BY id;

-- @ex 14-Q3 1번 지갑에서 3,000원을 출금하되 잔액이 충분할 때만 빠지는 UPDATE 한 문장을 쓰고, 두 번 실행해 결과를 비교하세요
-- 힌트: WHERE 에 `balance >= 3000` 도 함께 적고 `RETURNING` 으로 결과를 봅니다
-- 확인: 14-Q2 바로 뒤에 풀면 첫 번째는 1행(잔액 1000), 두 번째는 0행
-- 풀이: 잔액 확인과 출금이 한 문장이라 두 사람이 동시에 실행해도 잔액이 음수가 되거나 갱신 손실이 생기지 않는다.
-- 풀이: 바뀐 행이 0 이면 '잔액 부족' 이라는 뜻이다. 프로그램은 바뀐 행 수를 보고 성공·실패를 판단한다.
UPDATE wallet SET balance = balance - 3000 WHERE id = 1 AND balance >= 3000 RETURNING id, balance;
UPDATE wallet SET balance = balance - 3000 WHERE id = 1 AND balance >= 3000 RETURNING id, balance;

-- @ex 15-Q1 상품 id 를 받아 '상품명 (분류명)' 문자열을 돌려주는 함수 product_label 을 만드세요
-- 힌트: `LANGUAGE sql` 함수로 충분합니다. 문자열 잇기는 `||`
-- 확인: product_label(3) → 게이밍 노트북 X17 (게이밍 노트북)
-- 풀이: 조회 한 줄이면 되는 함수는 PL/pgSQL 보다 SQL 함수가 간단하다.
-- 풀이: 없는 상품 번호를 넣으면 오류가 아니라 NULL 이 나온다. SELECT product_label(999); 로 확인해 보자.
CREATE OR REPLACE FUNCTION product_label(p_id INT) RETURNS TEXT
LANGUAGE sql STABLE AS $$
    SELECT p.name || ' (' || c.name || ')'
    FROM products p JOIN categories c USING (category_id)
    WHERE p.product_id = p_id;
$$;
SELECT product_label(3), product_label(14);

-- @ex 15-Q2 wallet 잔액이 바뀔 때마다 wallet_log(id, before, after, at)에 기록하는 트리거를 만드세요
-- 힌트: 14-Q1 에서 만든 wallet 을 씁니다(없으면 14-Q1 의 CREATE TABLE 과 INSERT 만 먼저 실행). 예제 15-09 와 구조가 같습니다
-- 확인: wallet_log 에 1행. after 가 before 보다 1000 큼
-- 풀이: 순서: 기록할 표 → 트리거 함수 → 트리거 연결 → UPDATE 로 시험.
-- 풀이: AFTER 트리거의 반환값은 쓰이지 않지만 RETURN 문은 꼭 있어야 한다.
DROP TABLE IF EXISTS wallet_log;
DROP TRIGGER IF EXISTS wallet_audit ON wallet;
CREATE TABLE wallet_log (wallet_id INT, before INT, after INT, at TIMESTAMP DEFAULT now());
CREATE OR REPLACE FUNCTION trg_wallet_log() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO wallet_log (wallet_id, before, after) VALUES (OLD.id, OLD.balance, NEW.balance);
    RETURN NEW;
END $$;
CREATE TRIGGER wallet_audit AFTER UPDATE OF balance ON wallet
FOR EACH ROW EXECUTE FUNCTION trg_wallet_log();
UPDATE wallet SET balance = balance + 1000 WHERE id = 1;
SELECT wallet_id, before, after FROM wallet_log;

-- @ex 16-Q1 attrs 에 'wireless' 키가 true 인 상품과, 브랜드별 상품 수를 구하세요
-- 힌트: 포함 검사는 `attrs @> '{"wireless": true}'`, 키가 있는지는 `attrs ? 'brand'`, 글자로 꺼내기는 `->>`
-- 확인: 무선 마우스 1개. 브랜드는 6행이고 가온·누리·한빛이 3개씩
-- 풀이: JSON 의 true 는 따옴표 없이 쓴다. "true" 라고 쓰면 글자가 되어 찾지 못한다.
-- 풀이: -> 는 JSON 으로, ->> 는 글자(text)로 꺼낸다. 묶거나 비교할 때는 ->> 가 편하다.
SELECT name FROM products WHERE attrs @> '{"wireless": true}';
SELECT attrs ->> 'brand' AS brand, count(*) FROM products
WHERE attrs ? 'brand' GROUP BY 1 ORDER BY 2 DESC, 1;

-- @ex 16-Q2 각 상품의 사이즈 목록(attrs.sizes)을 행으로 펼쳐 사이즈별 상품 수를 구하세요
-- 힌트: `jsonb_array_elements_text(attrs -> 'sizes')` 를 FROM 절에 쓰면 배열이 행으로 펼쳐집니다
-- 확인: 7행. M 이 3개로 가장 많음
-- 풀이: 상품 한 행이 사이즈 개수만큼 여러 행으로 늘어난 뒤 GROUP BY 로 센다.
-- 풀이: sizes 가 없는 상품은 펼칠 것이 없어 저절로 빠진다.
SELECT size, count(*) AS 상품수
FROM products, jsonb_array_elements_text(attrs -> 'sizes') AS size
GROUP BY size ORDER BY 상품수 DESC, size;

-- @ex 17-Q1 읽기 전용 그룹 역할 report_reader 와 로그인 사용자 intern 을 만들고, intern 을 그룹에 넣으세요
-- 힌트: 그룹은 `NOLOGIN`, 사용자는 `LOGIN PASSWORD '…'`. 그룹에 넣기는 `GRANT 그룹 TO 사용자`
-- 확인: 소속여부가 true (psql 에서는 t)
-- 풀이: 권한은 그룹에만 주고 사람은 그룹에 넣고 뺀다. 사람이 바뀌어도 권한을 다시 줄 필요가 없다.
-- 풀이: 'role already exists' 오류가 나면 전에 만든 것이다. 17-Q4 를 먼저 실행해 지운다.
CREATE ROLE report_reader NOLOGIN;
CREATE ROLE intern LOGIN PASSWORD 'intern123';     -- 실습용 비밀번호
GRANT report_reader TO intern;
SELECT pg_has_role('intern', 'report_reader', 'MEMBER') AS 소속여부;

-- @ex 17-Q2 report_reader 가 products 와 categories 만 읽을 수 있게 하고, intern 이 되어 상품 수를 조회하세요
-- 힌트: 스키마의 `USAGE` 와 표의 `SELECT`, 두 가지를 줍니다. `SET ROLE intern` 으로 바꿔 보고 `RESET ROLE` 로 돌아옵니다
-- 확인: 상품수 20
-- 풀이: intern 에게 직접 준 권한은 없지만 report_reader 에 속해 있어서 읽을 수 있다.
GRANT USAGE ON SCHEMA public TO report_reader;
GRANT SELECT ON products, categories TO report_reader;
SET ROLE intern;
SELECT count(*) AS 상품수 FROM products;
RESET ROLE;

-- @ex 17-Q3 intern 이 customers 를 조회하면 막히는지 확인하세요 [error]
-- 힌트: 17-Q2 와 같은 방법으로 표 이름만 바꿉니다. 끝나면 꼭 `RESET ROLE;`
-- 확인: ERROR: permission denied for table customers 가 나오면 성공
-- 풀이: 주지 않은 권한은 없는 것이다(최소 권한 원칙). 고객 개인정보를 보호하는 기본 방법이다.
-- 풀이: 오류 때문에 실행이 멈추면 아직 intern 인 상태다. RESET ROLE; 을 따로 실행하고 SELECT current_user; 로 확인한다.
SET ROLE intern;
SELECT name, phone FROM customers;
RESET ROLE;

-- @ex 17-Q4 실습이 끝났으니 intern 과 report_reader 를 지우세요
-- 힌트: 받은 권한이 남아 있으면 지워지지 않습니다. 먼저 `DROP OWNED BY 역할;`
-- 확인: 남은역할 0
-- 풀이: DROP OWNED BY 는 그 역할이 받은 권한과 가진 객체를 이 데이터베이스에서 없앤다. 이 역할이 만든 표가 있으면 표도 지워지므로 실제 업무에서는 주의한다.
DROP OWNED BY intern, report_reader;
DROP ROLE intern, report_reader;
SELECT count(*) AS 남은역할 FROM pg_roles WHERE rolname IN ('intern', 'report_reader');

-- @ex 18-Q1 shop 의 8개 표를 전체 크기(인덱스 포함)가 큰 순서로 3개만, 읽기 쉬운 단위로 조회하세요
-- 힌트: `pg_total_relation_size('표이름')`, 단위는 `pg_size_pretty(…)`. 표 목록은 pg_statio_user_tables 의 relid
-- 확인: 3행. 크기는 PC 마다 조금 다르지만 모두 kB 단위로 작습니다
-- 풀이: 정렬은 숫자(pg_total_relation_size)로 하고, 보여 줄 때만 pg_size_pretty 를 쓴다.
-- 풀이: pg_size_pretty 결과로 정렬하면 글자순이 되어 '96 kB' 가 '104 kB' 보다 크게 나온다.
SELECT relname AS 표, pg_size_pretty(pg_total_relation_size(relid)) AS 전체크기
FROM pg_statio_user_tables
WHERE relname IN ('departments', 'employees', 'customers', 'categories',
                  'products', 'orders', 'order_items', 'reviews')
ORDER BY pg_total_relation_size(relid) DESC
LIMIT 3;

-- @ex 18-Q2 orders 를 복사한 orders_copy 에서 60건을 지운 뒤, 죽은 튜플 수가 VACUUM 전후로 어떻게 바뀌는지 확인하세요
-- 힌트: `CREATE TABLE … AS SELECT …`, 죽은 튜플은 pg_stat_user_tables 의 n_dead_tup. 예제 18-06 을 보세요
-- 확인: 살아있음 60 은 그대로, 죽은행은 60 → 0
-- 풀이: DELETE 는 행에 '지워짐' 표시만 하고 자리는 남긴다. VACUUM 이 그 자리를 다시 쓸 수 있게 정리한다.
-- 풀이: 통계는 잠시 뒤에 반영되므로 숫자가 그대로면 1초쯤 뒤에 SELECT 만 다시 실행한다. 자동 VACUUM 이 먼저 정리했다면 처음부터 0 일 수도 있다.
DROP TABLE IF EXISTS orders_copy;
CREATE TABLE orders_copy AS SELECT * FROM orders;
DELETE FROM orders_copy WHERE order_id <= 60;
SELECT pg_stat_force_next_flush();                 -- 통계를 바로 반영 (실습용)
SELECT n_live_tup AS 살아있음, n_dead_tup AS 죽은행 FROM pg_stat_user_tables WHERE relname = 'orders_copy';
VACUUM orders_copy;
SELECT pg_stat_force_next_flush();
SELECT n_live_tup AS 살아있음, n_dead_tup AS 죽은행 FROM pg_stat_user_tables WHERE relname = 'orders_copy';
DROP TABLE orders_copy;

-- @ex 18-Q3 1초가 넘는 쿼리는 자동으로 취소되도록 현재 세션에 설정하고, 3초 걸리는 쿼리로 시험하세요 [error]
-- 힌트: `SET statement_timeout = '1s'`, 3초 기다리는 함수는 `pg_sleep(3)`
-- 확인: ERROR: canceling statement due to statement timeout 이 나오면 성공
-- 풀이: 잘못 만든 쿼리 하나가 서버를 오래 붙잡지 못하게 하는 안전장치다. 꼭 RESET 으로 되돌린다.
SET statement_timeout = '1s';
SELECT pg_sleep(3);
RESET statement_timeout;

-- @ex 18-Q4 [터미널] reviews 표를 백업하고, 표를 지운 뒤, 백업에서 되살리세요
-- 힌트: `pg_dump` 에 `-t reviews -F c`, 되살리기는 `pg_restore`. 명령 앞에 `docker exec pg-shop` 을 붙입니다
-- 확인: 되살린 뒤 count(*) 가 62
-- 풀이: 아래 네 줄은 SQL 이 아니라 명령이다. 맨 앞의 '-- ' 를 빼고 명령 프롬프트나 PowerShell 에서 한 줄씩 실행한다.
-- 풀이: 표를 지우기 전에 work 폴더에 reviews.dump 파일이 생겼는지 먼저 확인한다.
-- docker exec pg-shop pg_dump -U postgres -d shop -t reviews -F c -f /work/reviews.dump
-- docker exec pg-shop psql -U postgres -d shop -c "DROP TABLE reviews"
-- docker exec pg-shop pg_restore -U postgres -d shop /work/reviews.dump
-- docker exec pg-shop psql -U postgres -d shop -c "SELECT count(*) FROM reviews"

-- @ex 20-Q1 2025년 하반기에 구매했지만 2026년 상반기에 구매하지 않은 '이탈 고객' 명단을 만드세요 (취소 제외)
-- 힌트: '하반기에 샀다' 는 EXISTS, '상반기에 안 샀다' 는 NOT EXISTS
-- 확인: 4명: 조수아, 한소율, 서지아, 권하린
-- 풀이: 두 서브쿼리 모두에 취소 제외 조건이 있어야 한다. 한쪽만 빼먹기 쉽다.
-- 풀이: 기간은 >= 시작, < 다음 기간 시작으로 쓰면 마지막 날의 시각 문제를 피할 수 있다.
SELECT c.customer_id, c.name FROM customers c
WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id AND o.status <> 'CANCELLED'
              AND o.order_date >= '2025-07-01' AND o.order_date < '2026-01-01')
  AND NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id AND o.status <> 'CANCELLED'
              AND o.order_date >= '2026-01-01' AND o.order_date < '2026-07-01')
ORDER BY c.customer_id;

-- @ex 20-Q2 분류별 매출 1위 고객(가장 많이 산 고객)을 구하세요 (최상위 분류 기준: 전자제품/의류/식품)
-- 힌트: ① 분류마다 최상위 분류를 찾고 ② 대분류·고객별 매출 ③ `RANK()` 로 1위만
-- 확인: 전자제품 임준서 20062000, 의류 윤지호 658000, 식품 김민준 270300
-- 풀이: 분류가 3단계이므로 부모(p1), 조부모(p2)를 LEFT JOIN 하고 COALESCE 로 가장 위의 것을 고른다.
-- 풀이: CTE 를 하나씩 따로 SELECT 해 보며 만들면 긴 쿼리도 어렵지 않다.
-- 풀이: ROW_NUMBER 대신 RANK 를 쓰면 1위가 동점일 때 모두 나온다.
WITH top_cat AS (
    SELECT c.category_id, COALESCE(p2.category_id, p1.category_id, c.category_id) AS root
    FROM categories c
    LEFT JOIN categories p1 ON p1.category_id = c.parent_id
    LEFT JOIN categories p2 ON p2.category_id = p1.parent_id
), s AS (
    SELECT t.root, o.customer_id, sum(oi.quantity * oi.unit_price) AS sales
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    JOIN top_cat t      ON t.category_id = p.category_id
    WHERE o.status <> 'CANCELLED'
    GROUP BY t.root, o.customer_id
)
SELECT rc.name AS 대분류, cu.name AS 고객, s.sales AS 구매액
FROM (SELECT *, RANK() OVER (PARTITION BY root ORDER BY sales DESC) AS rk FROM s) s
JOIN categories rc ON rc.category_id = s.root
JOIN customers cu  ON cu.customer_id = s.customer_id
WHERE rk = 1 ORDER BY s.root;
