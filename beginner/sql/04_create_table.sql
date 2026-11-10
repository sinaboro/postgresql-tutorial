-- =====================================================================
-- 04장. 테이블 만들기 (CREATE TABLE)
--   도서 관리 테이블 books 를 만듭니다. 5~8장은 이 테이블로 CRUD 를 연습합니다.
--   04-01 → 04-02 → ... 순서대로 실행하세요.
-- =====================================================================

-- @ex 04-01 첫 테이블 - 이름과 자료형만 있는 가장 단순한 테이블
CREATE TABLE memo (
    memo_id  INTEGER,                 -- 정수
    content  VARCHAR(100)             -- 최대 100글자 문자열
);
INSERT INTO memo (memo_id, content) VALUES (1, '첫 메모');   -- 한 행 넣고 (5장에서 자세히)
SELECT * FROM memo;                                         -- 바로 확인

-- @ex 04-02 이 테이블의 문제점 - 번호가 겹쳐도, 내용이 비어도 들어간다
INSERT INTO memo (memo_id, content) VALUES (1, '번호가 겹치는 메모');
INSERT INTO memo (memo_id, content) VALUES (2, NULL);        -- NULL = 값이 없음
SELECT * FROM memo;

-- @ex 04-03 연습용 테이블 지우기 - DROP TABLE (데이터까지 통째로 사라진다)
DROP TABLE memo;

-- @ex 04-04 제약 조건을 넣은 도서 테이블 books 만들기
CREATE TABLE books (
    book_id    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,  -- 자동 번호 + 기본 키
    title      VARCHAR(100) NOT NULL,                  -- 제목: 반드시 있어야 함
    author     VARCHAR(50)  NOT NULL,                  -- 저자
    category   VARCHAR(20)  NOT NULL,                  -- 분류 (IT, 소설, 에세이, 경제)
    price      INTEGER      NOT NULL CHECK (price >= 0),   -- 가격: 0원 이상만
    stock      INTEGER      NOT NULL DEFAULT 0,        -- 재고: 안 넣으면 0
    isbn       VARCHAR(20)  UNIQUE,                    -- ISBN: 중복 불가 (비워 둘 수는 있음)
    published  DATE                                    -- 출간일: 비워 둘 수 있음
);

-- @ex 04-05 만든 테이블의 구조 확인하기 (DBeaver 왼쪽 트리에서도 볼 수 있다)
SELECT column_name AS 컬럼, data_type AS 자료형, is_nullable AS null허용, column_default AS 기본값
FROM information_schema.columns
WHERE table_name = 'books'
ORDER BY ordinal_position;

-- @ex 04-06 같은 이름의 테이블은 두 번 만들 수 없다 [error]
CREATE TABLE books (book_id INTEGER);

-- @ex 04-07 아직 비어 있는 테이블 조회
SELECT * FROM books;
