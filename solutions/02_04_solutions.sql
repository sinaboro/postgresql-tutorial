-- =====================================================================
-- 실습 문제 정답 : 02장(DDL) ~ 04장(SELECT 기초)
--   힌트 = 막혔을 때 볼 실마리, 확인 = 맞게 풀었는지 보는 기준, 풀이 = 왜 이렇게 쓰는지
--   답은 하나가 아닙니다. 쓴 방법이 달라도 '확인' 과 결과가 같으면 맞은 것입니다.
--   결과가 다르면 앞 실습에서 데이터가 바뀐 것일 수 있습니다 → 실습 DB 초기화(교재 1장) 후 다시 실행
-- =====================================================================

-- @ex 02-Q1 도서(books) 테이블 만들기: book_id(자동증가 PK), title(필수, 200자), author(100자), price(0 이상 정수), published(날짜), in_stock(기본 true)
-- 힌트: 예제 02-05 처럼 컬럼마다 `이름 자료형 제약조건` 순서로 적습니다. 0 이상은 `CHECK (price >= 0)`
-- 확인: 컬럼 6개. title 과 in_stock 의 is_nullable 이 NO, in_stock 의 기본값이 true
-- 풀이: 자동 증가 번호는 IDENTITY, 필수는 NOT NULL, 기본값은 DEFAULT 로 표현한다.
-- 풀이: price 와 author 는 '필수' 라는 말이 없으므로 NULL 을 허용한다. CHECK 는 NULL 을 막지 않는다.
-- 풀이: 흔한 실수: 마지막 컬럼 뒤에 쉼표를 남기면 syntax error 가 난다.
DROP TABLE IF EXISTS loans, book_members, books;      -- 다시 풀 때를 위해 먼저 지운다
CREATE TABLE books (
    book_id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title     VARCHAR(200) NOT NULL,
    author    VARCHAR(100),
    price     INTEGER CHECK (price >= 0),
    published DATE,
    in_stock  BOOLEAN NOT NULL DEFAULT true
);
SELECT column_name, data_type, character_maximum_length AS max_len,
       is_nullable, column_default
FROM information_schema.columns
WHERE table_name = 'books'
ORDER BY ordinal_position;

-- @ex 02-Q2 회원(book_members)과 대출(loans) 테이블을 만들고 loans 가 books, book_members 를 참조하도록 외래 키를 거세요 (대출일 기본값 오늘)
-- 힌트: 부모(books, book_members)가 먼저 있어야 자식(loans)이 참조할 수 있습니다. 오늘 날짜는 `current_date`
-- 확인: loans 의 제약 조건이 3개: 기본 키(p) 1개, 외래 키(f) 2개
-- 풀이: 회원 한 명이 여러 책을, 책 한 권이 여러 번 대출되는 N:M 관계를 loans 가 가운데에서 이어 준다.
-- 풀이: returned_on 은 아직 반납하지 않았으면 비어 있어야 하므로 NOT NULL 을 붙이지 않는다.
CREATE TABLE book_members (
    member_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name      VARCHAR(50) NOT NULL
);
CREATE TABLE loans (
    loan_id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    book_id   INTEGER NOT NULL REFERENCES books (book_id),
    member_id INTEGER NOT NULL REFERENCES book_members (member_id),
    loaned_on DATE    NOT NULL DEFAULT current_date,
    returned_on DATE
);
SELECT conname, contype FROM pg_constraint
WHERE conrelid = 'loans'::regclass AND contype IN ('p', 'f') ORDER BY conname;

-- @ex 02-Q3 books 에 isbn 컬럼(13자, 중복 불가)을 추가하고, price 컬럼 이름을 list_price 로 바꾸세요
-- 힌트: `ALTER TABLE … ADD COLUMN …`, `ALTER TABLE … RENAME COLUMN a TO b`
-- 확인: 컬럼이 7개로 늘고, price 자리에 list_price 가 보임
-- 풀이: ISBN 은 항상 13자이므로 길이가 고정된 CHAR(13) 을 썼다. VARCHAR(13) 도 맞는 답이다.
-- 풀이: UNIQUE 는 NULL 끼리의 중복은 허용하므로 이미 있던 행에도 문제없이 추가된다.
ALTER TABLE books ADD COLUMN isbn CHAR(13) UNIQUE;
ALTER TABLE books RENAME COLUMN price TO list_price;
SELECT column_name, data_type FROM information_schema.columns
WHERE table_name = 'books' ORDER BY ordinal_position;

-- @ex 03-Q1 books 에 책 3권을 한 번에 넣고 생성된 book_id 와 title 을 RETURNING 으로 확인하세요
-- 힌트: 02-Q3 까지 푼 books 를 그대로 씁니다. 가격 컬럼 이름은 list_price 로 바뀌었습니다
-- 확인: 3행이 나오고 book_id 는 1, 2, 3 (전에 넣은 적이 있으면 더 큰 번호)
-- 풀이: VALUES 뒤에 괄호를 쉼표로 이어 적으면 한 문장으로 여러 행을 넣는다.
-- 풀이: book_id 는 자동으로 생기므로 컬럼 목록에 적지 않는다.
-- 풀이: 오류로 실패한 INSERT 도 번호를 하나 쓰므로 번호가 건너뛰어도 정상이다.
INSERT INTO books (title, author, list_price, published) VALUES
    ('혼자 공부하는 SQL', '우재남', 22000, '2021-06-01'),
    ('PostgreSQL 실전', '김디비', 35000, '2025-03-15'),
    ('데이터 모델링 입문', '이설계', 28000, '2023-09-20')
RETURNING book_id, title;

-- @ex 03-Q2 2023년 이전에 출간된 책의 가격을 10% 인하하고 바뀐 행을 확인하세요
-- 힌트: 10% 인하는 `list_price * 0.9`, 2023년 이전은 `published < '2023-01-01'`
-- 확인: 1행: 혼자 공부하는 SQL, 22000 → 19800
-- 풀이: UPDATE 는 WHERE 를 빼면 모든 행이 바뀐다. 먼저 같은 WHERE 로 SELECT 해 대상을 확인하는 습관을 들인다.
-- 풀이: 두 번 실행하면 10% 가 또 내려가 17820 이 된다. 결과가 다르면 여러 번 실행한 것이다.
UPDATE books SET list_price = list_price * 0.9
WHERE published < '2023-01-01'
RETURNING title, list_price;

-- @ex 03-Q3 shop: 재고가 0 인 상품의 is_active 를 false 로 바꾸고, 바뀐 상품명을 출력하세요
-- 힌트: `UPDATE … SET … WHERE …` 뒤에 `RETURNING name`
-- 확인: 2행: USB-C 허브, 탄산수 24입
-- 풀이: RETURNING 은 바뀐 행을 바로 보여 주므로 UPDATE 뒤에 SELECT 를 따로 하지 않아도 된다.
-- 풀이: shop 데이터가 바뀌었으니 4장 문제로 가기 전에 실습 DB 를 초기화한다(1장).
UPDATE products SET is_active = false
WHERE stock = 0
RETURNING name;

-- @ex 03-Q4 shop: inventory_log(sku PK, qty) 에 ('P-1', 5) 를 UPSERT 로 두 번 실행해 qty 가 10 이 되게 하세요
-- 힌트: `INSERT … ON CONFLICT (sku) DO UPDATE SET qty = …`. 새로 넣으려던 값은 `EXCLUDED.qty`
-- 확인: 같은 INSERT 를 두 번 실행한 뒤 P-1 의 qty 가 10
-- 풀이: 첫 실행은 새 행을 넣고, 두 번째는 sku 가 겹쳐(CONFLICT) UPDATE 로 바뀐다: 5 + 5 = 10.
-- 풀이: SET 오른쪽의 inventory_log.qty 는 이미 있던 값, EXCLUDED.qty 는 이번에 넣으려던 값이다.
-- 풀이: 흔한 실수: qty = EXCLUDED.qty 라고 쓰면 더하지 않고 덮어써서 5 가 된다.
DROP TABLE IF EXISTS inventory_log;
CREATE TABLE inventory_log (sku TEXT PRIMARY KEY, qty INT NOT NULL);
INSERT INTO inventory_log VALUES ('P-1', 5)
ON CONFLICT (sku) DO UPDATE SET qty = inventory_log.qty + EXCLUDED.qty;
INSERT INTO inventory_log VALUES ('P-1', 5)
ON CONFLICT (sku) DO UPDATE SET qty = inventory_log.qty + EXCLUDED.qty;
SELECT * FROM inventory_log;

-- @ex 04-Q1 가격이 50,000원 이상 300,000원 이하인 상품의 이름과 가격을 가격 내림차순으로 조회하세요
-- 힌트: 이상·이하를 한 번에: `BETWEEN 작은값 AND 큰값`
-- 확인: 4행. 첫 행은 남성 정장 세트 299000, 마지막은 남성 청바지 59000
-- 풀이: BETWEEN 은 양쪽 끝 값을 포함한다. price >= 50000 AND price <= 300000 과 같다.
-- 풀이: 흔한 실수: BETWEEN 300000 AND 50000 처럼 큰 값을 먼저 쓰면 0행이 나온다.
SELECT name, price FROM products
WHERE price BETWEEN 50000 AND 300000
ORDER BY price DESC;

-- @ex 04-Q2 이메일이 'j' 로 시작하는 고객의 이름, 이메일을 조회하세요
-- 힌트: `LIKE 'j%'` : j 로 시작하고 뒤는 아무 글자
-- 확인: 4행: 서지아, 윤지호, 임준서, 최지우
-- 풀이: % 는 0글자 이상 아무 글자. '%j%' 라고 쓰면 j 가 가운데 있는 이메일까지 나온다.
-- 풀이: LIKE 는 대소문자를 구분한다. 구분하지 않으려면 ILIKE 를 쓴다.
SELECT name, email FROM customers WHERE email LIKE 'j%' ORDER BY name;

-- @ex 04-Q3 서울·인천에 사는 1990년 이후 출생 고객을 생년월일 순으로 조회하세요
-- 힌트: 도시 두 개는 `IN ('서울', '인천')`, 날짜는 `'1990-01-01'` 처럼 작은따옴표로
-- 확인: 5행. 첫 행 임준서 1990-10-10, 마지막 서지아 2003-08-19
-- 풀이: 생일이 NULL 인 고객은 비교 결과가 참이 아니므로 저절로 빠진다.
-- 풀이: IN 대신 OR 을 쓰면 AND 가 먼저 계산되므로 (city = … OR city = …) 처럼 괄호가 꼭 필요하다.
SELECT name, city, birth_date FROM customers
WHERE city IN ('서울', '인천')
  AND birth_date >= '1990-01-01'
ORDER BY birth_date;

-- @ex 04-Q4 주문 상태(status)의 종류를 중복 없이 조회하세요
-- 힌트: 중복 제거는 `SELECT DISTINCT`
-- 확인: 4행: CANCELLED, DELIVERED, PAID, SHIPPED
-- 풀이: 표의 CHECK 에는 PENDING 도 있지만 실제 주문에는 없어 4가지만 나온다. 허용되는 값과 들어 있는 값은 다르다.
SELECT DISTINCT status FROM orders ORDER BY status;

-- @ex 04-Q5 가장 최근에 가입한 고객 3명의 이름과 가입일시를 조회하세요
-- 힌트: 최근순은 `ORDER BY joined_at DESC`, 3명만은 `LIMIT 3`
-- 확인: 홍길동, 류다은, 송현우 순서
-- 풀이: LIMIT 은 정렬이 끝난 뒤 적용된다. ORDER BY 없이 LIMIT 만 쓰면 어떤 3명이 나올지 보장되지 않는다.
SELECT name, joined_at FROM customers ORDER BY joined_at DESC LIMIT 3;

-- @ex 04-Q6 2025년 12월에 들어온 주문 중 담당 직원이 없는(온라인) 주문을 조회하세요
-- 힌트: 12월은 `>= '2025-12-01' AND < '2026-01-01'`. NULL 은 `IS NULL` 로 찾습니다
-- 확인: 3행: 주문 78, 80, 81
-- 풀이: order_date 는 시각까지 있으므로 BETWEEN … AND '2025-12-31' 이라고 쓰면 31일 0시 이후 주문 2건이 빠진다.
-- 풀이: 흔한 실수: emp_id = NULL 은 언제나 참이 아니어서 0행이 나온다.
SELECT order_id, customer_id, order_date FROM orders
WHERE order_date >= '2025-12-01' AND order_date < '2026-01-01'
  AND emp_id IS NULL
ORDER BY order_date;
