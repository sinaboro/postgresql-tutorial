-- =====================================================================
-- 06장. Read - 데이터 조회하기 (SELECT)
--   books 테이블(도서 12권)이 필요합니다. 없거나 꼬였다면 00_reset.sql 을 먼저 실행하세요.
--   SELECT 는 데이터를 바꾸지 않으므로 몇 번을 실행해도 안전합니다.
-- =====================================================================

-- @ex 06-01 전체 조회 - * 는 "모든 컬럼"
SELECT * FROM books;

-- @ex 06-02 필요한 컬럼만, 원하는 이름(별칭)으로
SELECT title AS 제목, author AS 저자, price AS 가격
FROM books;

-- @ex 06-03 계산한 값도 열로 만들 수 있다 - 재고 금액 = 가격 × 재고
SELECT title, price, stock, price * stock AS 재고금액
FROM books;

-- @ex 06-04 WHERE - 조건에 맞는 행만 (같다 =, 다르다 <>, 크다 >, 크거나 같다 >=)
SELECT title, category, price FROM books WHERE category = 'IT';
SELECT title, price FROM books WHERE price >= 20000;

-- @ex 06-05 AND / OR - 조건 여러 개 묶기
SELECT title, category, price FROM books
WHERE category = '소설' AND price < 16000;            -- 둘 다 만족

SELECT title, category FROM books
WHERE category = '경제' OR category = '에세이';        -- 하나라도 만족

-- @ex 06-06 IN, BETWEEN - 여러 값 중 하나 / 범위
SELECT title, category FROM books WHERE category IN ('경제', '에세이');   -- 06-05 의 OR 와 같은 뜻
SELECT title, price FROM books WHERE price BETWEEN 14000 AND 16000;      -- 14000 이상 16000 이하

-- @ex 06-07 LIKE - 글자 일부로 찾기 (% 는 "아무 글자나 몇 개든")
SELECT title FROM books WHERE title LIKE '처음%';      -- '처음' 으로 시작
SELECT title FROM books WHERE title LIKE '%입문%';     -- '입문' 이 들어 있음

-- @ex 06-08 NULL 찾기 - = NULL 이 아니라 IS NULL
SELECT title, published FROM books WHERE published = NULL;     -- 결과 0행! (NULL 은 = 로 비교 불가)
SELECT title, published FROM books WHERE published IS NULL;    -- 올바른 방법

-- @ex 06-09 ORDER BY - 정렬 (ASC 오름차순 기본, DESC 내림차순)
SELECT title, price FROM books ORDER BY price DESC;            -- 비싼 책부터
SELECT title, category, price FROM books ORDER BY category, price;   -- 분류별로, 그 안에서 가격순

-- @ex 06-10 LIMIT / OFFSET - 몇 개만 (게시판의 "페이지" 가 이 원리)
SELECT book_id, title FROM books ORDER BY book_id LIMIT 5;             -- 1페이지: 1~5번째
SELECT book_id, title FROM books ORDER BY book_id LIMIT 5 OFFSET 5;    -- 2페이지: 6~10번째

-- @ex 06-11 집계 함수 - 개수, 합계, 평균, 최대, 최소
SELECT count(*)            AS 도서수,
       sum(stock)          AS 총재고,
       round(avg(price))   AS 평균가격,        -- round: 반올림
       max(price)          AS 최고가,
       min(price)          AS 최저가
FROM books;

-- @ex 06-12 GROUP BY - 분류별로 묶어서 집계
SELECT category AS 분류, count(*) AS 권수, round(avg(price)) AS 평균가격
FROM books
GROUP BY category
ORDER BY 권수 DESC;

-- @ex 06-13 종합 - 재고가 있는 IT 책을 비싼 순서로 3권만
SELECT title, price, stock
FROM books
WHERE category = 'IT' AND stock > 0
ORDER BY price DESC
LIMIT 3;
