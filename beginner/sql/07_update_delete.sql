-- =====================================================================
-- 07장. Update / Delete - 데이터 고치기와 지우기
--   시작 전에 00_reset.sql 을 실행해 도서 12권 상태로 맞추면 교재와 같은 결과가 나옵니다.
--   이 장은 데이터를 바꿉니다. 끝나면 00_reset.sql 로 되돌릴 수 있습니다.
-- =====================================================================

-- @ex 07-01 UPDATE - 한 권의 가격 바꾸기 (먼저 SELECT 로 대상 확인 → UPDATE → 다시 확인)
SELECT book_id, title, price FROM books WHERE book_id = 3;     -- ① 어떤 행이 바뀔지 확인
UPDATE books SET price = 30000 WHERE book_id = 3;              -- ② 수정
SELECT book_id, title, price FROM books WHERE book_id = 3;     -- ③ 결과 확인

-- @ex 07-02 여러 컬럼을 한 번에, 계산식으로 - 재고 0 인 책에 10권 입고
UPDATE books
SET stock = stock + 10                -- 현재 값에 10 을 더한다
WHERE stock = 0
RETURNING book_id, title, stock;      -- 바뀐 행을 바로 보여 준다

-- @ex 07-03 조건에 맞는 여러 행 수정 - 소설 10% 할인
UPDATE books
SET price = price * 0.9
WHERE category = '소설'
RETURNING title, price;

-- @ex 07-04 [위험] WHERE 를 빼먹으면 "모든 행" 이 바뀐다 - 트랜잭션으로 안전하게 실험
BEGIN;                                -- 지금부터 하는 일을 임시로 (아직 확정 아님)
UPDATE books SET price = 0;           -- WHERE 없음! 12권 전부 0원
SELECT title, price FROM books ORDER BY book_id LIMIT 3;
ROLLBACK;                             -- 없던 일로 되돌리기
SELECT title, price FROM books ORDER BY book_id LIMIT 3;   -- 원래 가격 그대로

-- @ex 07-05 DELETE - 한 권 지우기
SELECT book_id, title FROM books WHERE book_id = 8;        -- 먼저 확인
DELETE FROM books WHERE book_id = 8;
SELECT count(*) AS 남은도서 FROM books;

-- @ex 07-06 조건으로 여러 행 지우기 + RETURNING 으로 무엇이 지워졌는지 확인
DELETE FROM books
WHERE category = '경제'
RETURNING book_id, title;

-- @ex 07-07 지운 번호는 다시 쓰지 않는다 - 새 책은 13번
INSERT INTO books (title, author, category, price, stock)
VALUES ('도커로 시작하는 개발 환경', '박서연', 'IT', 29000, 5)
RETURNING book_id, title;

-- @ex 07-08 COMMIT - 여러 작업을 묶어서 한 번에 확정하기
BEGIN;
UPDATE books SET stock = stock - 1 WHERE book_id = 1;     -- 1권 판매
UPDATE books SET stock = stock - 2 WHERE book_id = 4;     -- 2권 판매
COMMIT;                                                   -- 두 UPDATE 를 함께 확정
SELECT book_id, title, stock FROM books WHERE book_id IN (1, 4);

-- @ex 07-09 7장을 마친 뒤의 books
SELECT book_id, title, category, price, stock FROM books ORDER BY book_id;
