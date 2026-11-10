-- =====================================================================
-- 05장. Create - 데이터 넣기 (INSERT)
--   04장에서 만든 books 테이블(비어 있음)에 도서 12권을 넣습니다.
--   예제를 순서대로 한 번씩만 실행하세요. (두 번 실행하면 같은 책이 두 번 들어갑니다)
--   꼬였다면 00_reset.sql 을 실행하면 이 장을 마친 상태로 돌아갑니다.
-- =====================================================================

-- @ex 05-01 한 행 넣기 - INSERT INTO 테이블 (컬럼들) VALUES (값들)
INSERT INTO books (title, author, category, price, stock, isbn, published)
VALUES ('처음 만나는 데이터베이스', '김하늘', 'IT', 28000, 12, '979-11-901-0001', '2024-03-15');

SELECT * FROM books;                  -- book_id 는 넣지 않았는데 1 이 자동으로 들어갔다

-- @ex 05-02 여러 행을 한 번에 넣기 - VALUES 뒤에 괄호를 쉼표로 이어 쓴다
INSERT INTO books (title, author, category, price, stock, isbn, published) VALUES
    ('파이썬 첫걸음',       '이준호', 'IT',     25000,  8, '979-11-901-0002', '2023-09-01'),
    ('웹 개발 입문',        '박서연', 'IT',     32000,  0, '979-11-901-0003', '2025-01-20'),
    ('바람이 머무는 골목',  '최민지', '소설',   15000, 20, '979-11-901-0004', '2022-11-11'),
    ('별빛 편의점',         '정다온', '소설',   14000,  5, '979-11-901-0005', '2024-07-07'),
    ('마지막 기차',         '한지우', '소설',   16500,  3, '979-11-901-0006', '2021-05-30'),
    ('오늘도 산책',         '윤소희', '에세이', 13000, 15, '979-11-901-0007', '2023-04-02'),
    ('매일 10분 글쓰기',    '강도윤', '에세이', 12000,  0, '979-11-901-0008', NULL),  -- 출간일 모름
    ('처음 배우는 경제',    '서지훈', '경제',   18000,  7, '979-11-901-0009', '2024-01-10'),
    ('돈의 흐름 읽기',      '임수빈', '경제',   22000,  4, '979-11-901-0010', '2025-06-01');

SELECT book_id, title, author, price FROM books;

-- @ex 05-03 컬럼을 생략하면 DEFAULT 값(재고 0) 또는 NULL 이 들어간다
INSERT INTO books (title, author, category, price)       -- stock, isbn, published 생략
VALUES ('SQL 레시피 노트', '김하늘', 'IT', 27000);

SELECT book_id, title, stock, isbn, published FROM books WHERE book_id = 11;

-- @ex 05-04 RETURNING - 방금 넣은 행의 자동 번호를 바로 돌려받기
INSERT INTO books (title, author, category, price, stock, isbn, published)
VALUES ('마음을 다독이는 말', '윤소희', '에세이', 14500, 6, '979-11-901-0012', '2025-03-03')
RETURNING book_id, title;             -- 웹 프로그램은 이렇게 새 글 번호를 받아 온다 (9장)

-- @ex 05-05 지금까지 넣은 12권 확인
SELECT * FROM books ORDER BY book_id;

-- ---------------------------------------------------------------------
-- 아래는 일부러 오류를 내 보는 예제입니다. 제약 조건이 잘못된 데이터를 막아 줍니다.
-- ---------------------------------------------------------------------

-- @ex 05-06 NOT NULL 위반 - 제목 없이 넣기 [error]
INSERT INTO books (author, category, price) VALUES ('홍길동', 'IT', 10000);

-- @ex 05-07 CHECK 위반 - 가격이 음수 [error]
INSERT INTO books (title, author, category, price) VALUES ('이상한 책', '홍길동', 'IT', -500);

-- @ex 05-08 UNIQUE 위반 - 이미 있는 ISBN [error]
INSERT INTO books (title, author, category, price, isbn)
VALUES ('복사한 책', '홍길동', 'IT', 10000, '979-11-901-0001');

-- @ex 05-09 자동 번호(book_id)는 직접 넣을 수 없다 [error]
INSERT INTO books (book_id, title, author, category, price) VALUES (100, '번호 지정', '홍길동', 'IT', 10000);

-- @ex 05-10 자주 하는 실수 - 문자열을 큰따옴표로 쓰면 "컬럼 이름"으로 알아듣는다 [error]
INSERT INTO books (title, author, category, price) VALUES ("SQL 책", '홍길동', 'IT', 10000);

-- @ex 05-11 오류가 난 INSERT 는 하나도 들어가지 않았다 - 여전히 12권
SELECT count(*) AS 도서수 FROM books;
