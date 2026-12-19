-- =====================================================================
-- 3일차 오후 실습 정답 : 06장(SELECT) ~ 07장(UPDATE / DELETE)   문제지: practice/day3_problems.sql
--   먼저 practice/movies_reset.sql 을 실행해 movies 를 영화 14편 상태로 만든 뒤 푸세요.
--   P3-01 ~ P3-22 는 조회만 하므로 몇 번을 실행해도 안전합니다.
--   P3-23 부터는 데이터를 바꿉니다. 순서대로 한 번씩 실행하세요.
--   꼬였다면 movies_reset.sql 을 실행하고 P3-23 부터 다시 하면 됩니다.
-- =====================================================================
--
-- 각 문제의 '-- 힌트:' 는 막혔을 때 볼 실마리, '-- 확인:' 은 맞게 풀었는지 스스로 확인하는 기준입니다.

-- ---------------------------------------------------------------- 06장. 컬럼 고르기와 계산
-- @ex P3-01 movies 의 모든 컬럼, 모든 행을 조회하세요
-- 힌트: * 는 모든 컬럼
-- 확인: 14행, 컬럼 9개
SELECT * FROM movies;

-- @ex P3-02 제목, 감독, 상영 시간만 '제목', '감독', '상영시간' 이라는 이름으로 조회하세요
-- 힌트: 컬럼 AS 별칭
-- 확인: 14행, 열 이름이 한국어로 보이면 성공
SELECT title AS 제목, director AS 감독, running_time AS 상영시간
FROM movies;

-- @ex P3-03 영화마다 상영 시간을 '몇 시간 몇 분' 으로 나눠 보여 주세요 (열: 제목, 시간, 분)
-- 힌트: 정수 나눗셈 running_time / 60 은 '시간', 나머지 running_time % 60 은 '분' (% 는 나머지 연산자)
-- 확인: 우주 정거장의 하루 → 2시간 8분, 깊은 바다의 비밀 → 1시간 28분
SELECT title AS 제목,
       running_time / 60 AS 시간,       -- 128 / 60 = 2  (정수 나눗셈)
       running_time % 60 AS 분          -- 128 % 60 = 8  (나머지)
FROM movies;

-- @ex P3-04 4인 가족이 함께 볼 때의 관람료(관람료 × 4)를 제목과 함께 '가족관람료' 라는 이름으로 조회하세요
-- 힌트: 계산식도 열이 됩니다 (예제 06-03)
-- 확인: 우주 정거장의 하루 56000, 깊은 바다의 비밀 36000
SELECT title, ticket_price, ticket_price * 4 AS 가족관람료
FROM movies;

-- ---------------------------------------------------------------- 06장. WHERE
-- @ex P3-05 장르가 'SF' 인 영화의 제목과 감독을 조회하세요
-- 힌트: WHERE genre = 'SF'  (문자열은 작은따옴표)
-- 확인: 2편 - 우주 정거장의 하루, 시간을 달리는 택배
SELECT title, director FROM movies WHERE genre = 'SF';

-- @ex P3-06 상영 시간이 120분 이상인 영화의 제목과 상영 시간을 조회하세요
-- 힌트: 크거나 같다는 >=
-- 확인: 3편 (128, 121, 125분)
SELECT title, running_time FROM movies WHERE running_time >= 120;

-- @ex P3-07 전체 관람가(age_limit = 0)가 아닌 영화의 제목과 관람 나이를 조회하세요
-- 힌트: 같지 않다는 <>  (!= 도 됩니다)
-- 확인: 9편
SELECT title, age_limit FROM movies WHERE age_limit <> 0;

-- @ex P3-08 장르가 '드라마' 이면서 상영 시간이 110분 이상인 영화의 제목과 상영 시간을 조회하세요
-- 힌트: 두 조건을 모두 만족 → AND
-- 확인: 2편 - 마지막 수업(121), 푸른 기차역(115)
SELECT title, running_time
FROM movies
WHERE genre = '드라마' AND running_time >= 110;

-- @ex P3-09 장르가 '애니메이션' 이거나 '다큐멘터리' 인 영화의 제목과 장르를 OR 로 한 번, IN 으로 한 번 조회하세요
-- 힌트: genre = 'A' OR genre = 'B'  와  genre IN ('A', 'B')  는 같은 뜻입니다
-- 확인: 두 쿼리 모두 4편
SELECT title, genre FROM movies WHERE genre = '애니메이션' OR genre = '다큐멘터리';
SELECT title, genre FROM movies WHERE genre IN ('애니메이션', '다큐멘터리');

-- @ex P3-10 관람료가 11000원 이상 13000원 이하인 영화의 제목과 관람료를 조회하세요
-- 힌트: BETWEEN 작은값 AND 큰값  (양 끝 값도 포함)
-- 확인: 9편
SELECT title, ticket_price FROM movies WHERE ticket_price BETWEEN 11000 AND 13000;

-- @ex P3-11 제목에 '의' 가 들어간 영화의 제목을 조회하세요
-- 힌트: LIKE '%의%'  - % 는 '아무 글자나 몇 개든'
-- 확인: 3편 - 우주 정거장의 하루, 한여름 밤의 추리, 깊은 바다의 비밀
SELECT title FROM movies WHERE title LIKE '%의%';

-- @ex P3-12 제목이 '자' 로 끝나는 영화, 그리고 제목이 '서울' 로 시작하는 영화를 각각 조회하세요
-- 힌트: '…로 끝나는' 은 LIKE '%자', '…로 시작하는' 은 LIKE '서울%'
-- 확인: 그림자 추격자 / 서울 좀비 대탈출
SELECT title FROM movies WHERE title LIKE '%자';
SELECT title FROM movies WHERE title LIKE '서울%';

-- @ex P3-13 개봉일이 정해지지 않은(비어 있는) 영화의 제목을 조회하세요
-- 힌트: = NULL 은 언제나 0행입니다. IS NULL 을 씁니다 (예제 06-08)
-- 확인: 2편 - 로봇 요리사, 산골 마을 음악회
SELECT title, release_date FROM movies WHERE release_date IS NULL;

-- @ex P3-14 2025년에 개봉한 영화의 제목과 개봉일을 조회하세요
-- 힌트: release_date >= '2025-01-01' AND release_date < '2026-01-01'  (BETWEEN '2025-01-01' AND '2025-12-31' 도 됨)
-- 확인: 5편
SELECT title, release_date
FROM movies
WHERE release_date >= '2025-01-01' AND release_date < '2026-01-01';

-- ---------------------------------------------------------------- 06장. 정렬과 LIMIT
-- @ex P3-15 상영 시간이 긴 영화 5편의 제목과 상영 시간을 긴 순서로 조회하세요
-- 힌트: ORDER BY running_time DESC LIMIT 5
-- 확인: 128, 125, 121, 118, 115분
SELECT title, running_time FROM movies ORDER BY running_time DESC LIMIT 5;

-- @ex P3-16 장르 가나다순으로, 같은 장르 안에서는 개봉일이 최신인 영화가 먼저 오게 제목·장르·개봉일을 조회하세요
-- 힌트: ORDER BY 기준1, 기준2 DESC  - 기준마다 방향을 따로 정합니다
-- 확인: 첫 행은 SF 의 시간을 달리는 택배(2025-10-01). 개봉일이 NULL 인 영화는 DESC 정렬에서 맨 앞에 옵니다
SELECT title, genre, release_date
FROM movies
ORDER BY genre, release_date DESC;

-- @ex P3-17 영화를 번호 순으로 한 페이지에 5편씩 보여 줄 때 '3페이지' 를 조회하세요 (movie_id, title)
-- 힌트: 3페이지는 앞의 10편을 건너뛰고 5편 → LIMIT 5 OFFSET 10
-- 확인: 4편 (11 ~ 14번). 마지막 페이지는 5편이 안 될 수 있습니다
SELECT movie_id, title FROM movies ORDER BY movie_id LIMIT 5 OFFSET 10;

-- ---------------------------------------------------------------- 06장. 집계
-- @ex P3-18 영화 수, 평균 상영 시간(반올림), 가장 긴 상영 시간, 가장 짧은 상영 시간을 한 줄로 구하세요
-- 힌트: count(*), round(avg(...)), max(...), min(...)
-- 확인: 14편, 평균 108분, 최장 128분, 최단 88분
SELECT count(*)                  AS 영화수,
       round(avg(running_time))  AS 평균상영시간,
       max(running_time)         AS 최장,
       min(running_time)         AS 최단
FROM movies;

-- @ex P3-19 장르별 영화 수와 평균 관람료(반올림)를 구하고, 영화 수가 많은 장르부터 보여 주세요 (같으면 장르 가나다순)
-- 힌트: GROUP BY genre, ORDER BY 영화수 DESC, genre
-- 확인: 6행. 드라마·액션 3편이 위에, 평균 관람료가 가장 낮은 장르는 다큐멘터리(10500)
SELECT genre AS 장르, count(*) AS 영화수, round(avg(ticket_price)) AS 평균관람료
FROM movies
GROUP BY genre
ORDER BY 영화수 DESC, genre;

-- @ex P3-20 감독별 영화 수를 구하고, 많은 순서로 보여 주세요 (같으면 감독 이름순)
-- 힌트: GROUP BY director
-- 확인: 김도현 3편이 첫 행
SELECT director AS 감독, count(*) AS 영화수
FROM movies
GROUP BY director
ORDER BY 영화수 DESC, director;

-- @ex P3-21 관람 나이(age_limit)별 영화 수를 관람 나이 순서로 구하세요
-- 힌트: 숫자 컬럼으로도 묶을 수 있습니다
-- 확인: 0세 5편, 12세 4편, 15세 3편, 19세 2편
SELECT age_limit AS 관람나이, count(*) AS 영화수
FROM movies
GROUP BY age_limit
ORDER BY age_limit;

-- @ex P3-22 종합 - 12세 이하가 볼 수 있고(age_limit <= 12) 개봉일이 있는 영화 중 상영 시간이 짧은 3편의 제목·관람 나이·상영 시간을 조회하세요
-- 힌트: WHERE 조건 두 개(AND, IS NOT NULL) → ORDER BY → LIMIT
-- 확인: 깊은 바다의 비밀(88), 용감한 꼬마 기사(90), 고양이 탐정 나비(95)
SELECT title, age_limit, running_time
FROM movies
WHERE age_limit <= 12 AND release_date IS NOT NULL
ORDER BY running_time
LIMIT 3;

-- ---------------------------------------------------------------- 07장. UPDATE
-- @ex P3-23 '마지막 수업' 의 관람료를 10000원으로 바꾸세요. 바꾸기 전에 SELECT 로 대상을 확인하고, 바꾼 뒤 다시 확인하세요
-- 힌트: ① SELECT ... WHERE title = '마지막 수업' ② UPDATE movies SET ... WHERE ... ③ 다시 SELECT  (예제 07-01)
-- 확인: 12000 → 10000
SELECT movie_id, title, ticket_price FROM movies WHERE title = '마지막 수업';
UPDATE movies SET ticket_price = 10000 WHERE title = '마지막 수업';
SELECT movie_id, title, ticket_price FROM movies WHERE title = '마지막 수업';

-- @ex P3-24 다큐멘터리 영화의 관람료를 1000원씩 내리고, 바뀐 제목과 관람료를 RETURNING 으로 확인하세요
-- 힌트: SET ticket_price = ticket_price - 1000  (현재 값에서 계산)
-- 확인: 2행 - 깊은 바다의 비밀 8000, 산골 마을 음악회 11000
UPDATE movies
SET ticket_price = ticket_price - 1000
WHERE genre = '다큐멘터리'
RETURNING title, ticket_price;

-- @ex P3-25 '로봇 요리사' 의 개봉일을 2026-03-01 로, 영화 코드가 없는 '산골 마을 음악회' 의 코드를 'MV-013' 으로 정하고 RETURNING 으로 확인하세요
-- 힌트: UPDATE 를 두 번. 각각 WHERE 로 한 편만 고릅니다
-- 확인: 각각 1행씩 바뀜
UPDATE movies SET release_date = '2026-03-01' WHERE title = '로봇 요리사'
RETURNING title, release_date;
UPDATE movies SET code = 'MV-013' WHERE title = '산골 마을 음악회'
RETURNING title, code;

-- @ex P3-26 [위험 체험] 트랜잭션을 연 뒤 WHERE 없이 모든 관람료를 0 으로 바꾸고, 확인한 다음 ROLLBACK 으로 되돌리세요
-- 힌트: BEGIN; → UPDATE (WHERE 없음) → SELECT → ROLLBACK; → 다시 SELECT  (예제 07-04)
-- 확인: ROLLBACK 전에는 모두 0원, 뒤에는 원래 관람료 그대로
BEGIN;
UPDATE movies SET ticket_price = 0;              -- WHERE 가 없으니 14편 전부!
SELECT title, ticket_price FROM movies ORDER BY movie_id LIMIT 3;
ROLLBACK;                                        -- 없던 일로
SELECT title, ticket_price FROM movies ORDER BY movie_id LIMIT 3;

-- ---------------------------------------------------------------- 07장. DELETE
-- @ex P3-27 상영 시간이 100분 미만인 영화를 모두 지우고, 지운 영화의 번호와 제목을 RETURNING 으로 확인하세요
-- 힌트: 지우기 전에 SELECT ... WHERE running_time < 100 으로 몇 편인지 먼저 보면 안전합니다
-- 확인: 4편 지워짐 (3, 8, 10, 13번)
DELETE FROM movies
WHERE running_time < 100
RETURNING movie_id, title;

-- @ex P3-28 새 영화 '겨울 왕국의 편지 / 오하린 / 드라마 / 107분 / 0세 / 12000원 / MV-015' 를 넣고 RETURNING 으로 번호를 확인하세요
-- 힌트: 지운 번호(3, 8, 10, 13)를 다시 쓰지 않습니다
-- 확인: movie_id 15
INSERT INTO movies (title, director, genre, running_time, age_limit, ticket_price, code)
VALUES ('겨울 왕국의 편지', '오하린', '드라마', 107, 0, 12000, 'MV-015')
RETURNING movie_id, title;

-- @ex P3-29 '조조 할인' 을 한 번에 처리하세요 - 트랜잭션 안에서 SF 는 2000원, 스릴러는 1000원 내린 뒤 COMMIT 하고 결과를 확인하세요
-- 힌트: BEGIN; UPDATE ...; UPDATE ...; COMMIT;  - 두 UPDATE 가 함께 확정됩니다 (예제 07-08)
-- 확인: SF 2편은 12000·11000원, 스릴러 2편은 12000·13000원
BEGIN;
UPDATE movies SET ticket_price = ticket_price - 2000 WHERE genre = 'SF';
UPDATE movies SET ticket_price = ticket_price - 1000 WHERE genre = '스릴러';
COMMIT;
SELECT title, genre, ticket_price FROM movies WHERE genre IN ('SF', '스릴러') ORDER BY movie_id;

-- @ex P3-30 트랜잭션 안에서 오류가 나면 어떻게 될까요? BEGIN 뒤 정상 UPDATE, 관람료를 음수로 만드는 UPDATE, SELECT 를 차례로 실행해 보고 ROLLBACK 하세요 [error]
-- 힌트: 두 번째 UPDATE 는 CHECK (ticket_price >= 0) 위반. 그 뒤의 SELECT 는 'current transaction is aborted' 로 거절됩니다
-- 확인: ROLLBACK 뒤 '푸른 기차역' 관람료는 처음 UPDATE 전 값(12000) 그대로 - 트랜잭션은 전부 되거나 전부 안 됩니다
BEGIN;
UPDATE movies SET ticket_price = 15000 WHERE title = '푸른 기차역';   -- 정상
UPDATE movies SET ticket_price = -1 WHERE title = '달빛 레이서';      -- CHECK 위반 → 오류
SELECT title, ticket_price FROM movies WHERE title = '푸른 기차역';   -- 거절됨
ROLLBACK;                                                            -- 오류 난 트랜잭션은 ROLLBACK 으로 끝낸다
SELECT title, ticket_price FROM movies WHERE title = '푸른 기차역';

-- @ex P3-31 3일차를 마친 movies 를 번호 순으로 조회하세요
-- 힌트: 지금 몇 편인지 count(*) 로도 확인해 보세요
-- 확인: 11편 (14편 - 4편 + 1편)
SELECT movie_id, title, genre, ticket_price, release_date FROM movies ORDER BY movie_id;
