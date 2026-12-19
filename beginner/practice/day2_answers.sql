-- =====================================================================
-- 2일차 오후 실습 정답 : 03장(첫 SQL) ~ 05장(INSERT)        문제지: practice/day2_problems.sql
--   빈 study 데이터베이스에서 P2-01 부터 순서대로 풉니다.
--   영화 테이블 movies 를 직접 만들고 14편을 넣습니다. (3일차·4일차도 이 테이블을 씁니다)
--   중간에 꼬였다면 DROP TABLE IF EXISTS movies CASCADE; 를 실행하고 P2-09 부터 다시 하세요.
--   2일차를 건너뛰었다면 practice/movies_reset.sql 을 실행하면 2일차를 마친 상태가 됩니다.
-- =====================================================================
--
-- 각 문제의 '-- 힌트:' 는 막혔을 때 볼 실마리, '-- 확인:' 은 맞게 풀었는지 스스로 확인하는 기준입니다.

-- ---------------------------------------------------------------- 03장. 첫 SQL
-- @ex P2-01 하루는 몇 분인지, 1년(365일)은 몇 시간인지 SELECT 로 계산하세요 (열 이름: 하루_분, 일년_시간)
-- 힌트: SELECT 계산식 AS 열이름, 계산식 AS 열이름;  곱하기는 *
-- 확인: 하루_분 1440, 일년_시간 8760
SELECT 24 * 60 AS 하루_분, 365 * 24 AS 일년_시간;

-- @ex P2-02 13000원짜리 영화표 3장과 7500원짜리 팝콘 1개의 합계, 그리고 7 나누기 2 를 정수 나눗셈과 실수 나눗셈으로 각각 구하세요
-- 힌트: 정수끼리 나누면 소수점 아래를 버립니다. 실수로 나누려면 한쪽을 2.0 처럼 씁니다 (예제 03-01)
-- 확인: 합계 46500, 정수 나눗셈 3, 실수 나눗셈 3.5000000000000000
SELECT 13000 * 3 + 7500 AS 합계,
       7 / 2   AS 정수나눗셈,       -- 정수 ÷ 정수 → 소수점 아래 버림
       7 / 2.0 AS 실수나눗셈;       -- 한쪽이 실수면 결과도 실수

-- @ex P2-03 '반가워요, ' 와 이름과 '님!' 을 이어 붙여 인사말을 만들고, 그 인사말의 글자 수도 함께 구하세요 (이름은 '김학생')
-- 힌트: 문자열 이어 붙이기는 || , 글자 수는 length(문자열)
-- 확인: 반가워요, 김학생님! / 글자수 11 (띄어쓰기와 쉼표·느낌표도 한 글자)
SELECT '반가워요, ' || '김학생' || '님!'          AS 인사말,
       length('반가워요, ' || '김학생' || '님!')  AS 글자수;

-- @ex P2-04 2026년 12월 25일에서 2026년 1월 1일을 빼서 며칠 차이인지 구하세요
-- 힌트: 날짜는 DATE '2026-12-25' 처럼 씁니다. 날짜 - 날짜 = 일수(정수)
-- 확인: 358
SELECT DATE '2026-12-25' - DATE '2026-01-01' AS 일수;

-- @ex P2-05 오늘 날짜, 오늘부터 30일 뒤, 오늘부터 1000일 뒤를 한 줄로 조회하세요
-- 힌트: 오늘은 current_date, 날짜 + 정수 = 며칠 뒤 (예제 03-04)
-- 확인: 열 3개, 1행. 값은 실행하는 날마다 다릅니다
SELECT current_date        AS 오늘,
       current_date + 30   AS 삼십일후,
       current_date + 1000 AS 천일후;

-- @ex P2-06 10 을 0 으로 나누면 어떤 오류가 나는지 실행해 보고 메시지를 읽어 보세요 [error]
-- 힌트: SELECT 10 / 0;
-- 확인: ERROR: division by zero (0 으로 나눌 수 없음)
SELECT 10 / 0;

-- ---------------------------------------------------------------- 04장. 테이블 만들기
-- @ex P2-07 할 일 테이블 todo(todo_id 정수, task 최대 50글자)를 제약 조건 없이 만들고, 행 2개를 넣은 뒤 전체를 조회하세요
-- 힌트: 예제 04-01 과 같은 모양. INSERT INTO todo (todo_id, task) VALUES (1, '...');
-- 확인: 2행이 보이면 성공
CREATE TABLE todo (
    todo_id  INTEGER,
    task     VARCHAR(50)
);
INSERT INTO todo (todo_id, task) VALUES (1, 'Docker 복습하기');
INSERT INTO todo (todo_id, task) VALUES (2, 'SQL 문제 풀기');
SELECT * FROM todo;

-- @ex P2-08 todo 테이블을 지우고, 지운 뒤에 SELECT * FROM todo; 를 실행하면 어떤 오류가 나는지 확인하세요 [error]
-- 힌트: DROP TABLE 테이블이름;
-- 확인: ERROR: relation "todo" does not exist (그런 테이블 없음)
DROP TABLE todo;
SELECT * FROM todo;

-- @ex P2-09 아래 설명대로 영화 테이블 movies 를 만드세요 (컬럼 9개)
-- 힌트: movie_id 자동 번호+기본 키 | title 필수 100자 | director 필수 30자 | genre 필수 10자
-- 힌트: running_time 필수 정수, 0보다 커야 함 | age_limit 필수 정수, 기본값 0 | ticket_price 필수 정수, 0 이상, 기본값 12000
-- 힌트: code 10자, 중복 불가 | release_date 날짜 (비워 둘 수 있음).   자동 번호는 INTEGER GENERATED ALWAYS AS IDENTITY
-- 확인: 오류 없이 CREATE TABLE 이 끝나면 성공. 다음 문제에서 구조를 확인합니다
CREATE TABLE movies (
    movie_id      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,  -- 자동 번호 + 기본 키
    title         VARCHAR(100) NOT NULL,                             -- 제목 (필수)
    director      VARCHAR(30)  NOT NULL,                             -- 감독 (필수)
    genre         VARCHAR(10)  NOT NULL,                             -- 장르 (필수)
    running_time  INTEGER      NOT NULL CHECK (running_time > 0),    -- 상영 시간(분): 0보다 커야
    age_limit     INTEGER      NOT NULL DEFAULT 0,                   -- 관람 나이: 0=전체, 12, 15, 19
    ticket_price  INTEGER      NOT NULL DEFAULT 12000 CHECK (ticket_price >= 0),  -- 관람료
    code          VARCHAR(10)  UNIQUE,                               -- 영화 코드: 중복 불가, 비워 둘 수 있음
    release_date  DATE                                               -- 개봉일: 개봉 예정이면 NULL
);

-- @ex P2-10 information_schema.columns 로 movies 의 컬럼 이름, 자료형, NULL 허용 여부, 기본값을 컬럼 순서대로 조회하세요
-- 힌트: 예제 04-05 의 WHERE table_name = 'books' 를 'movies' 로 바꿉니다
-- 확인: 9행. running_time 은 is_nullable 이 NO, release_date 는 YES, ticket_price 의 기본값은 12000
SELECT column_name AS 컬럼, data_type AS 자료형, is_nullable AS null허용, column_default AS 기본값
FROM information_schema.columns
WHERE table_name = 'movies'
ORDER BY ordinal_position;

-- @ex P2-11 movies 테이블을 한 번 더 만들어 보고 오류 메시지를 확인하세요 [error]
-- 힌트: CREATE TABLE movies (movie_id INTEGER);
-- 확인: ERROR: relation "movies" already exists
CREATE TABLE movies (movie_id INTEGER);

-- ---------------------------------------------------------------- 05장. INSERT
-- @ex P2-12 첫 영화 한 편을 넣고 전체를 조회하세요 - 우주 정거장의 하루 / 김도현 / SF / 128분 / 12세 / 14000원 / MV-001 / 2024-12-18
-- 힌트: movie_id 는 넣지 않습니다 (자동 번호). 문자열과 날짜는 작은따옴표
-- 확인: movie_id 가 1 인 행 1개
INSERT INTO movies (title, director, genre, running_time, age_limit, ticket_price, code, release_date)
VALUES ('우주 정거장의 하루', '김도현', 'SF', 128, 12, 14000, 'MV-001', '2024-12-18');
SELECT * FROM movies;

-- @ex P2-13 아래 '자료' 의 11편을 INSERT 한 번으로 넣은 뒤, movie_id·제목·장르를 번호 순으로 조회하세요
-- 자료: -- (제목, 감독, 장르, 상영시간, 관람나이, 관람료, 코드, 개봉일)
-- 자료: ('한여름 밤의 추리',   '이서윤', '스릴러',     112, 15, 13000, 'MV-002', '2025-07-30'),
-- 자료: ('고양이 탐정 나비',   '박지호', '애니메이션',  95,  0, 11000, 'MV-003', '2025-01-22'),
-- 자료: ('마지막 수업',        '최유진', '드라마',     121, 12, 12000, 'MV-004', '2023-03-01'),
-- 자료: ('서울 좀비 대탈출',   '정민혁', '액션',       118, 19, 14000, 'MV-005', '2024-08-14'),
-- 자료: ('별을 세는 아이',     '한소율', '드라마',     104,  0, 12000, 'MV-006', '2022-05-05'),
-- 자료: ('시간을 달리는 택배', '김도현', 'SF',         109, 12, 13000, 'MV-007', '2025-10-01'),
-- 자료: ('깊은 바다의 비밀',   '오하린', '다큐멘터리',  88,  0,  9000, 'MV-008', '2024-06-06'),
-- 자료: ('그림자 추격자',      '이서윤', '스릴러',     125, 19, 14000, 'MV-009', '2023-11-08'),
-- 자료: ('용감한 꼬마 기사',   '박지호', '애니메이션',  90,  0, 11000, 'MV-010', '2023-12-20'),
-- 자료: ('로봇 요리사',        '정민혁', '액션',       101, 12, 13000, 'MV-011', NULL),
-- 자료: ('푸른 기차역',        '최유진', '드라마',     115, 15, 12000, 'MV-012', '2025-04-16')
-- 힌트: 문제지(.sql)에서는 자료 줄을 복사한 뒤 줄 앞의 '-- 자료: ' 만 지우면 됩니다. 실습지(PDF)의 자료 상자는 그대로 복사해 쓰세요
-- 힌트: VALUES (...), (...), ... 처럼 괄호를 쉼표로 잇고 마지막에만 세미콜론 (예제 05-02)
-- 힌트: 로봇 요리사는 개봉 예정이라 개봉일 자리에 NULL 을 씁니다
-- 확인: 12행, 마지막 행은 12 / 푸른 기차역 / 드라마
INSERT INTO movies (title, director, genre, running_time, age_limit, ticket_price, code, release_date) VALUES
    ('한여름 밤의 추리',   '이서윤', '스릴러',     112, 15, 13000, 'MV-002', '2025-07-30'),
    ('고양이 탐정 나비',   '박지호', '애니메이션',  95,  0, 11000, 'MV-003', '2025-01-22'),
    ('마지막 수업',        '최유진', '드라마',     121, 12, 12000, 'MV-004', '2023-03-01'),
    ('서울 좀비 대탈출',   '정민혁', '액션',       118, 19, 14000, 'MV-005', '2024-08-14'),
    ('별을 세는 아이',     '한소율', '드라마',     104,  0, 12000, 'MV-006', '2022-05-05'),
    ('시간을 달리는 택배', '김도현', 'SF',         109, 12, 13000, 'MV-007', '2025-10-01'),
    ('깊은 바다의 비밀',   '오하린', '다큐멘터리',  88,  0,  9000, 'MV-008', '2024-06-06'),
    ('그림자 추격자',      '이서윤', '스릴러',     125, 19, 14000, 'MV-009', '2023-11-08'),
    ('용감한 꼬마 기사',   '박지호', '애니메이션',  90,  0, 11000, 'MV-010', '2023-12-20'),
    ('로봇 요리사',        '정민혁', '액션',       101, 12, 13000, 'MV-011', NULL),   -- 개봉 예정
    ('푸른 기차역',        '최유진', '드라마',     115, 15, 12000, 'MV-012', '2025-04-16');
SELECT movie_id, title, genre FROM movies ORDER BY movie_id;

-- @ex P2-14 제목·감독·장르·상영 시간만 넣어 '산골 마을 음악회 / 한소율 / 다큐멘터리 / 97분' 을 추가하고, 그 영화의 age_limit, ticket_price, code, release_date 를 조회하세요
-- 힌트: INSERT 의 컬럼 목록에서 나머지를 빼면 DEFAULT 값 또는 NULL 이 들어갑니다 (예제 05-03)
-- 확인: age_limit 0, ticket_price 12000 (기본값), code 와 release_date 는 비어 있음(NULL)
INSERT INTO movies (title, director, genre, running_time)
VALUES ('산골 마을 음악회', '한소율', '다큐멘터리', 97);
SELECT movie_id, title, age_limit, ticket_price, code, release_date
FROM movies
WHERE title = '산골 마을 음악회';

-- @ex P2-15 '달빛 레이서 / 김도현 / 액션 / 113분 / 15세 / 14000원 / MV-014 / 2025-12-24' 를 넣으면서 RETURNING 으로 만들어진 movie_id 와 제목을 돌려받으세요
-- 힌트: INSERT ... VALUES (...) RETURNING movie_id, title;  (예제 05-04)
-- 확인: movie_id 14
INSERT INTO movies (title, director, genre, running_time, age_limit, ticket_price, code, release_date)
VALUES ('달빛 레이서', '김도현', '액션', 113, 15, 14000, 'MV-014', '2025-12-24')
RETURNING movie_id, title;

-- ---------------------------------------------------------------- 05장. 일부러 오류 내 보기
-- @ex P2-16 감독(director) 없이 영화를 넣어 보세요. 어떤 제약 조건이 막아 주나요? [error]
-- 힌트: INSERT INTO movies (title, genre, running_time) VALUES (...);
-- 확인: ERROR: null value in column "director" ... violates not-null constraint
INSERT INTO movies (title, genre, running_time) VALUES ('감독 없는 영화', '드라마', 100);

-- @ex P2-17 상영 시간이 0분인 영화를 넣어 보세요 [error]
-- 힌트: running_time 에 0 을 넣습니다. CHECK (running_time > 0) 이 막습니다
-- 확인: ERROR: ... violates check constraint "movies_running_time_check"
INSERT INTO movies (title, director, genre, running_time) VALUES ('0분 영화', '홍길동', '드라마', 0);

-- @ex P2-18 이미 있는 영화 코드 'MV-001' 로 영화를 넣어 보세요 [error]
-- 힌트: code 컬럼은 UNIQUE 입니다
-- 확인: ERROR: duplicate key value violates unique constraint "movies_code_key"
INSERT INTO movies (title, director, genre, running_time, code)
VALUES ('복사한 영화', '홍길동', 'SF', 100, 'MV-001');

-- @ex P2-19 movie_id 를 100 으로 직접 지정해서 넣어 보세요 [error]
-- 힌트: GENERATED ALWAYS 자동 번호 컬럼에는 값을 넣을 수 없습니다
-- 확인: ERROR: cannot insert a non-DEFAULT value into column "movie_id"
INSERT INTO movies (movie_id, title, director, genre, running_time)
VALUES (100, '번호 지정 영화', '홍길동', 'SF', 100);

-- @ex P2-20 제목을 큰따옴표로 감싸서 넣어 보세요 - 자주 하는 실수입니다 [error]
-- 힌트: "제목" 처럼 큰따옴표로 쓰면 PostgreSQL 은 문자열이 아니라 '컬럼 이름' 으로 읽습니다
-- 확인: ERROR: column "큰따옴표 영화" does not exist
INSERT INTO movies (title, director, genre, running_time) VALUES ("큰따옴표 영화", '홍길동', 'SF', 100);

-- @ex P2-21 마지막 확인 - 영화 수를 세고, 전체 영화를 번호 순으로 조회하세요
-- 힌트: count(*) 로 개수, ORDER BY movie_id 로 번호 순
-- 확인: 14편. 오류가 난 INSERT 는 한 편도 들어가지 않았습니다
SELECT count(*) AS 영화수 FROM movies;
SELECT movie_id, title, director, genre, running_time, age_limit, ticket_price, code, release_date
FROM movies
ORDER BY movie_id;
