-- =====================================================================
-- 15장. 함수, 프로시저, 트리거 - PL/pgSQL
-- =====================================================================

-- @ex 15-00 다시 실습할 때만 - 전에 만든 이력 표 지우기
SET client_min_messages = warning;
DROP TABLE IF EXISTS product_price_log;
RESET client_min_messages;

-- @ex 15-01 SQL 함수 - 가장 간단한 사용자 정의 함수
-- CREATE OR REPLACE : 없으면 만들고, 있으면 새 내용으로 바꾼다
CREATE OR REPLACE FUNCTION vat(price NUMERIC)
RETURNS NUMERIC
-- IMMUTABLE : 입력이 같으면 결과도 항상 같다는 약속
LANGUAGE sql IMMUTABLE
AS $$
    -- 본문은 SELECT 한 줄. 이 값이 함수의 반환값이 된다
    SELECT round(price * 1.1);
$$;
-- 만든 함수는 round() 같은 내장 함수처럼 쓴다. 행마다 한 번씩 실행된다
SELECT name, price, vat(price) AS 부가세포함 FROM products WHERE product_id <= 3;

-- @ex 15-02 PL/pgSQL 함수 - 변수, IF, RETURN
-- 매개변수 이름 앞의 p_, 변수 앞의 v_ 는 컬럼 이름과 헷갈리지 않으려는 관례
CREATE OR REPLACE FUNCTION customer_level(p_customer_id INTEGER)
RETURNS TEXT
LANGUAGE plpgsql
AS $$
-- DECLARE 에 변수를 적고, BEGIN ~ END 사이에 할 일을 적는다
DECLARE
    v_total NUMERIC;
BEGIN
    -- 조회한 값을 INTO 로 변수에 담는다. 주문이 없으면 sum 이 NULL → COALESCE 로 0
    SELECT COALESCE(sum(oi.quantity * oi.unit_price), 0)
      INTO v_total
    FROM orders o JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.customer_id = p_customer_id AND o.status <> 'CANCELLED';
    -- 위에서부터 차례로 검사해 처음 맞는 등급을 돌려준다 → 큰 금액부터 적는다
    IF v_total >= 10000000 THEN
        RETURN 'VIP';
    ELSIF v_total >= 5000000 THEN
        RETURN 'GOLD';
    ELSIF v_total > 0 THEN
        RETURN 'SILVER';
    ELSE
        RETURN 'NEW';
    END IF;
END;
$$;
-- 저장된 등급(grade)과 계산한 등급이 다른 고객이 보인다 (20장 도전 과제 1번의 소재)
SELECT customer_id, name, grade AS 현재등급, customer_level(customer_id) AS 계산등급
FROM customers WHERE customer_id IN (1, 4, 10, 19);

-- @ex 15-03 테이블을 반환하는 함수 (RETURNS TABLE)
-- DEFAULT 3 : 값을 안 주면 3 을 쓴다
CREATE OR REPLACE FUNCTION top_products(p_limit INTEGER DEFAULT 3)
-- 값 하나가 아니라 표를 돌려준다. 돌려줄 컬럼 이름과 타입을 적는다
RETURNS TABLE (product_name VARCHAR, total_qty BIGINT)
-- STABLE : 데이터를 읽기만 하고 바꾸지 않는다는 약속
LANGUAGE sql STABLE
AS $$
    SELECT p.name, sum(oi.quantity)
    FROM order_items oi JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.name
    ORDER BY 2 DESC, 1
    LIMIT p_limit;
$$;
-- 표를 돌려주는 함수는 FROM 뒤에 쓴다
SELECT * FROM top_products();
-- 이름 => 값 : 어떤 매개변수에 넣는지 이름으로 지정
SELECT * FROM top_products(p_limit => 5);

-- @ex 15-04 반복문(FOR … LOOP)과 RAISE NOTICE
-- DO : 함수를 만들지 않고 PL/pgSQL 을 한 번만 실행한다
DO $$
DECLARE
    -- RECORD : 어떤 모양의 행이든 담을 수 있는 변수
    r RECORD;
BEGIN
    -- SELECT 결과를 한 행씩 r 에 담아 반복한다
    FOR r IN SELECT name, stock FROM products WHERE stock < 10 ORDER BY stock LOOP
        -- % 자리에 뒤의 값이 차례로 들어간다. DBeaver 에서는 Output 창(Ctrl+Shift+O)에 보인다
        RAISE NOTICE '재고 부족: % (현재 %개)', r.name, r.stock;
    END LOOP;
END;
$$;

-- @ex 15-05 예외 처리 - EXCEPTION 블록
CREATE OR REPLACE FUNCTION safe_divide(a NUMERIC, b NUMERIC)
RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
BEGIN
    -- b 가 0 이면 여기서 오류가 나고 바로 EXCEPTION 으로 건너간다
    RETURN a / b;
EXCEPTION
    -- 이 오류만 잡는다. 다른 종류의 오류는 그대로 바깥으로 전달된다
    WHEN division_by_zero THEN
        RAISE NOTICE '0 으로 나눌 수 없어 NULL 을 반환합니다';
        RETURN NULL;
END;
$$;
SELECT safe_divide(10, 4) AS 정상, safe_divide(10, 0) AS 영나누기;

-- @ex 15-06 RAISE EXCEPTION - 업무 규칙 위반 시 오류 발생 [error]
CREATE OR REPLACE FUNCTION place_order(p_customer INTEGER, p_product INTEGER, p_qty INTEGER)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_stock INTEGER;
    v_price NUMERIC;
    v_order INTEGER;
BEGIN
    -- 1) 상품의 재고와 가격을 읽으면서 그 행을 잠근다
    SELECT stock, price INTO v_stock, v_price
    FROM products WHERE product_id = p_product
    FOR UPDATE;                                   -- 동시 주문 대비 잠금
    -- FOUND : 바로 앞 SELECT 가 행을 찾았는지 알려 주는 특별한 변수
    IF NOT FOUND THEN
        RAISE EXCEPTION '상품 %이(가) 없습니다', p_product;
    END IF;
    -- 2) 재고가 모자라면 오류를 일으킨다 → 함수가 한 일이 모두 취소된다
    IF v_stock < p_qty THEN
        RAISE EXCEPTION '재고 부족: 요청 %개, 재고 %개', p_qty, v_stock
              USING HINT = '수량을 줄여 다시 주문하세요';
    END IF;
    -- 3) 주문을 만들고 자동 생성된 주문 번호를 v_order 에 담는다
    INSERT INTO orders (customer_id, order_date, status, ship_city)
    SELECT p_customer, now(), 'PAID', city FROM customers WHERE customer_id = p_customer
    RETURNING order_id INTO v_order;
    -- 4) 주문 상세를 넣고 5) 판 만큼 재고를 줄인다
    INSERT INTO order_items VALUES (v_order, p_product, p_qty, v_price);
    UPDATE products SET stock = stock - p_qty WHERE product_id = p_product;
    RETURN v_order;
END;
$$;
SELECT place_order(1, 3, 100);       -- 재고 6개뿐

-- @ex 15-07 정상 주문 - 함수 하나가 하나의 트랜잭션으로 실행된다
-- 15-06 에서 만든 함수를 다시 쓴다. 15-06 을 먼저 실행해 두어야 한다
SELECT place_order(1, 3, 2) AS 새주문번호;
-- 재고 6 개에서 2 개가 팔려 4 개가 남는다
SELECT stock FROM products WHERE product_id = 3;

-- @ex 15-08 프로시저(PROCEDURE) - CALL 로 실행, 내부에서 COMMIT 가능
CREATE OR REPLACE PROCEDURE cancel_old_pending(p_days INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_cnt INTEGER;
BEGIN
    -- make_interval(days => 7) : 숫자를 '7일' 이라는 기간으로 바꾼다
    UPDATE orders SET status = 'CANCELLED'
    WHERE status = 'PENDING' AND order_date < now() - make_interval(days => p_days);
    -- 바로 앞 UPDATE 가 바꾼 행 수를 v_cnt 에 담는다
    GET DIAGNOSTICS v_cnt = ROW_COUNT;
    RAISE NOTICE '% 건 자동 취소', v_cnt;
    -- 프로시저는 안에서 COMMIT 할 수 있다 (함수에서는 오류)
    COMMIT;
END;
$$;
-- 실험용으로 열흘 전 미결제 주문을 하나 만들고 프로시저를 부른다
INSERT INTO orders (customer_id, order_date, status, ship_city)
VALUES (2, now() - interval '10 days', 'PENDING', '부산');
CALL cancel_old_pending(7);

-- @ex 15-09 트리거 1 - 가격 변경 이력 자동 기록 (AFTER UPDATE)
-- 1) 이력을 쌓을 표
CREATE TABLE product_price_log (
    log_id     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id INTEGER,
    old_price  NUMERIC,
    new_price  NUMERIC,
    changed_by TEXT DEFAULT current_user,
    changed_at TIMESTAMP DEFAULT now()
);
-- 2) 트리거가 부를 함수. 매개변수가 없고 반환 타입은 TRIGGER 로 정해져 있다
CREATE OR REPLACE FUNCTION trg_log_price()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    -- OLD = 바뀌기 전 행, NEW = 바뀐 뒤 행
    INSERT INTO product_price_log (product_id, old_price, new_price)
    VALUES (OLD.product_id, OLD.price, NEW.price);
    RETURN NEW;
END;
$$;
-- 3) products 의 price 가 UPDATE 되면 위 함수를 자동으로 부르도록 연결
CREATE TRIGGER products_price_audit
AFTER UPDATE OF price ON products
FOR EACH ROW
-- IS DISTINCT FROM : NULL 도 비교할 수 있는 '다르다'. 값이 정말 바뀐 행만 기록한다
WHEN (OLD.price IS DISTINCT FROM NEW.price)
EXECUTE FUNCTION trg_log_price();

-- 4) 확인: 이력 표에는 INSERT 한 적이 없는데 2 행이 저절로 쌓인다
UPDATE products SET price = price - 10000 WHERE product_id IN (6, 7);
UPDATE products SET stock = stock + 1 WHERE product_id = 6;      -- 가격 변경 아님 → 기록 X
SELECT product_id, old_price, new_price, changed_by FROM product_price_log;

-- @ex 15-10 트리거 2 - 데이터 검증/보정 (BEFORE INSERT OR UPDATE)
-- BEFORE 트리거는 저장되기 직전의 NEW 를 고칠 수 있다
CREATE OR REPLACE FUNCTION trg_normalize_customer()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.email := lower(trim(NEW.email));                -- 이메일 정규화
    -- 숫자가 아닌 글자([^0-9])를 모두('g') 지운다
    NEW.phone := regexp_replace(NEW.phone, '[^0-9]', '', 'g');
    IF length(NEW.phone) = 11 THEN                       -- 01012345678 → 010-1234-5678
        NEW.phone := substr(NEW.phone, 1, 3) || '-' || substr(NEW.phone, 4, 4)
                     || '-' || substr(NEW.phone, 8);
    END IF;
    RETURN NEW;                                          -- 수정된 NEW 가 저장된다
END;
$$;
CREATE TRIGGER customers_normalize
BEFORE INSERT OR UPDATE ON customers
FOR EACH ROW EXECUTE FUNCTION trg_normalize_customer();

-- 일부러 공백·대문자가 섞인 값을 넣는다 → RETURNING 으로 고쳐진 값을 확인
INSERT INTO customers (name, email, phone, city)
VALUES ('트리거테스트', '  Test.User@Example.COM ', '010 5555 1234', '서울')
RETURNING customer_id, email, phone;

-- @ex 15-11 함수/트리거 목록 확인
-- information_schema : DB 안에 무엇이 있는지 알려 주는 목록(카탈로그)
SELECT routine_name, routine_type
FROM information_schema.routines
WHERE routine_schema = 'public'
ORDER BY routine_type, routine_name;
-- tgisinternal : 외래 키 때문에 PostgreSQL 이 만든 내부 트리거는 뺀다
SELECT tgname, tgrelid::regclass AS 테이블
FROM pg_trigger WHERE NOT tgisinternal ORDER BY tgname;
