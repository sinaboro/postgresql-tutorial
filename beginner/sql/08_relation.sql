-- =====================================================================
-- 08장. 테이블 관계 - 외래 키(FK)와 JOIN
--   시작 전에 00_reset.sql 을 실행하세요 (도서 12권 상태에서 시작).
--   출판사 테이블 publishers 를 만들고 books 와 연결합니다.
--   출판사 1곳 : 도서 여러 권 → "1 : N 관계"
-- =====================================================================

-- @ex 08-01 출판사 테이블 만들고 4곳 넣기
CREATE TABLE publishers (
    publisher_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name          VARCHAR(50) NOT NULL UNIQUE,
    city          VARCHAR(20)
);
INSERT INTO publishers (name, city) VALUES
    ('나래출판', '서울'),
    ('푸른책방', '부산'),
    ('생각정원', '서울'),
    ('새벽출판', '대전');                -- 아직 책이 없는 출판사
SELECT * FROM publishers;

-- @ex 08-02 books 에 외래 키 컬럼 추가 - "이 값은 publishers 의 publisher_id 중 하나여야 한다"
ALTER TABLE books
    ADD COLUMN publisher_id INTEGER REFERENCES publishers (publisher_id);

SELECT book_id, title, publisher_id FROM books ORDER BY book_id LIMIT 3;   -- 새 컬럼은 처음엔 NULL

-- @ex 08-03 책마다 출판사 번호 채우기 (UPDATE 복습)
UPDATE books SET publisher_id = 1 WHERE category = 'IT';
UPDATE books SET publisher_id = 2 WHERE category = '소설';
UPDATE books SET publisher_id = 3 WHERE category IN ('에세이', '경제');
UPDATE books SET publisher_id = NULL WHERE book_id = 11;      -- 이 책은 출판사 미정

SELECT book_id, title, category, publisher_id FROM books ORDER BY book_id;

-- @ex 08-04 없는 출판사 번호는 넣을 수 없다 - 외래 키가 막아 준다 [error]
UPDATE books SET publisher_id = 99 WHERE book_id = 1;

-- @ex 08-05 INNER JOIN - 두 테이블을 이어 붙여 "책 제목 + 출판사 이름" 보기
SELECT b.title AS 제목, p.name AS 출판사, p.city AS 지역
FROM books b                                    -- b, p 는 테이블 별칭 (짧게 부르기)
JOIN publishers p ON b.publisher_id = p.publisher_id
ORDER BY b.book_id;                             -- 출판사 미정(11번) 책은 빠진다

-- @ex 08-06 LEFT JOIN - 왼쪽(books)은 짝이 없어도 모두 보여 준다
SELECT b.title AS 제목, p.name AS 출판사
FROM books b
LEFT JOIN publishers p ON b.publisher_id = p.publisher_id
WHERE b.category = 'IT'
ORDER BY b.book_id;

-- @ex 08-07 JOIN + GROUP BY - 출판사별 책 권수 (책이 없는 출판사도 0 으로)
SELECT p.name AS 출판사, count(b.book_id) AS 권수
FROM publishers p
LEFT JOIN books b ON b.publisher_id = p.publisher_id
GROUP BY p.name
ORDER BY 권수 DESC, p.name;

-- @ex 08-08 책이 연결된 출판사는 지울 수 없다 - 데이터가 고아가 되지 않게 보호 [error]
DELETE FROM publishers WHERE publisher_id = 1;

-- @ex 08-09 책이 없는 출판사는 지울 수 있다
DELETE FROM publishers WHERE publisher_id = 4 RETURNING name;
