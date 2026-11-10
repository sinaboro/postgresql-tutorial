-- =====================================================================
-- 실습 문제 정답 : 06장(SELECT) ~ 07장(UPDATE / DELETE)
--   먼저 sql/00_reset.sql 을 실행해 books 를 도서 12권 상태로 만든 뒤 푸세요.
-- =====================================================================

-- @ex 06-Q1 가격이 15000원 이하인 책의 제목과 가격을 싼 순서로 조회하세요
SELECT title, price FROM books WHERE price <= 15000 ORDER BY price;

-- @ex 06-Q2 저자가 '김하늘' 인 책의 제목과 분류를 조회하세요
SELECT title, category FROM books WHERE author = '김하늘';

-- @ex 06-Q3 제목에 '기' 가 들어간 책의 제목을 조회하세요
SELECT title FROM books WHERE title LIKE '%기%';

-- @ex 06-Q4 2024년 1월 1일 이후에 나온 책의 제목과 출간일을 최신순으로 조회하세요
SELECT title, published FROM books WHERE published >= '2024-01-01' ORDER BY published DESC;

-- @ex 06-Q5 분류별 재고 합계를 구하고, 재고 합계가 많은 분류부터 보여 주세요
SELECT category AS 분류, sum(stock) AS 재고합계
FROM books
GROUP BY category
ORDER BY 재고합계 DESC;

-- @ex 07-Q1 '처음 만나는 데이터베이스' 의 재고를 5권 늘리고, 바뀐 제목과 재고를 RETURNING 으로 확인하세요
UPDATE books SET stock = stock + 5
WHERE title = '처음 만나는 데이터베이스'
RETURNING title, stock;

-- @ex 07-Q2 재고가 0 인 책을 모두 지우고, 지운 책의 번호와 제목을 RETURNING 으로 확인하세요
DELETE FROM books WHERE stock = 0 RETURNING book_id, title;

-- @ex 07-Q3 트랜잭션 안에서 books 의 모든 행을 지운 뒤 개수를 세고, ROLLBACK 한 다음 다시 개수를 세어 보세요
BEGIN;
DELETE FROM books;
SELECT count(*) AS 지운뒤 FROM books;
ROLLBACK;
SELECT count(*) AS 되돌린뒤 FROM books;
