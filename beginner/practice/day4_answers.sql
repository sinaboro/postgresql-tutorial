-- =====================================================================
-- 4일차 오후 실습 정답 : 08장(외래 키와 JOIN) ~ 09장(게시판 SQL)   문제지: practice/day4_problems.sql
--   먼저 practice/movies_reset.sql 을 실행해 movies 를 영화 14편 상태로 만든 뒤 P4-01 부터 순서대로 푸세요.
--   P4-15 부터는 게시판 테이블 posts 를 씁니다. 게시판 서버를 한 번 실행했다면 이미 있고,
--   아니라면 board/schema.sql 을 먼저 실행하세요. 웹 화면에서 쓴 글이 있으면 번호·개수가 실습지와 다를 수 있습니다.
--   다시 풀고 싶으면 movies_reset.sql 을 실행하고(리뷰도 지워짐) 처음부터 하세요.
-- =====================================================================
--
-- 각 문제의 '-- 힌트:' 는 막혔을 때 볼 실마리, '-- 확인:' 은 맞게 풀었는지 스스로 확인하는 기준입니다.

-- ---------------------------------------------------------------- 08장. 외래 키
-- @ex P4-01 관람평 테이블 reviews 를 만드세요 - review_id(자동 번호, 기본 키), movie_id(필수, movies 의 movie_id 를 참조), writer(필수, 30자), score(필수, 1~5점), memo(200자)
-- 힌트: 외래 키는 컬럼 정의 뒤에 REFERENCES movies (movie_id).  1~5점은 CHECK (score BETWEEN 1 AND 5)
-- 확인: 오류 없이 만들어지면 성공. 영화 1편 : 관람평 여러 개 → 1 : N 관계
CREATE TABLE reviews (
    review_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    movie_id   INTEGER NOT NULL REFERENCES movies (movie_id),   -- 외래 키: 있는 영화 번호만
    writer     VARCHAR(30) NOT NULL,
    score      INTEGER NOT NULL CHECK (score BETWEEN 1 AND 5),   -- 별점 1~5
    memo       VARCHAR(200)                                      -- 한 줄 평 (비워도 됨)
);

-- @ex P4-02 아래 '자료' 의 관람평 10개를 INSERT 한 번으로 넣고 전체를 번호 순으로 조회하세요
-- 자료: -- (movie_id, writer, score, memo)
-- 자료: (1,  '영화광', 5, '우주 장면이 압도적'),
-- 자료: (1,  '팝콘',   4, '조금 길지만 재밌음'),
-- 자료: (2,  '추리왕', 5, '반전에 소름'),
-- 자료: (2,  '영화광', 3, '중반이 늘어짐'),
-- 자료: (3,  '초코',   5, '아이와 함께 봤어요'),
-- 자료: (5,  '팝콘',   4, '시원한 액션'),
-- 자료: (5,  '겁쟁이', 2, '너무 무서워요'),
-- 자료: (7,  '영화광', 4, NULL),
-- 자료: (9,  '추리왕', 4, '긴장감 최고'),
-- 자료: (12, '초코',   5, '눈물 났어요')
-- 힌트: 문제지(.sql)에서는 자료 줄을 복사한 뒤 줄 앞의 '-- 자료: ' 만 지우면 됩니다. 실습지(PDF)의 자료 상자는 그대로 복사해 쓰세요
-- 힌트: INSERT INTO reviews (movie_id, writer, score, memo) VALUES (...), (...), ...;
-- 확인: 10행
INSERT INTO reviews (movie_id, writer, score, memo) VALUES
    (1,  '영화광', 5, '우주 장면이 압도적'),
    (1,  '팝콘',   4, '조금 길지만 재밌음'),
    (2,  '추리왕', 5, '반전에 소름'),
    (2,  '영화광', 3, '중반이 늘어짐'),
    (3,  '초코',   5, '아이와 함께 봤어요'),
    (5,  '팝콘',   4, '시원한 액션'),
    (5,  '겁쟁이', 2, '너무 무서워요'),
    (7,  '영화광', 4, NULL),
    (9,  '추리왕', 4, '긴장감 최고'),
    (12, '초코',   5, '눈물 났어요');
SELECT * FROM reviews ORDER BY review_id;

-- @ex P4-03 없는 영화(99번)에 관람평을 넣어 보세요 [error]
-- 힌트: 외래 키가 막아 줍니다
-- 확인: ERROR: insert or update on table "reviews" violates foreign key constraint
INSERT INTO reviews (movie_id, writer, score) VALUES (99, '유령', 5);

-- @ex P4-04 별점 6점짜리 관람평을 넣어 보세요 [error]
-- 힌트: CHECK (score BETWEEN 1 AND 5)
-- 확인: ERROR: ... violates check constraint "reviews_score_check"
INSERT INTO reviews (movie_id, writer, score) VALUES (1, '과장왕', 6);

-- ---------------------------------------------------------------- 08장. JOIN
-- @ex P4-05 관람평마다 영화 제목, 작성자, 별점을 관람평 번호 순으로 조회하세요
-- 힌트: FROM reviews r JOIN movies m ON r.movie_id = m.movie_id  (r, m 은 테이블 별칭)
-- 확인: 10행, 첫 행은 우주 정거장의 하루 / 영화광 / 5
SELECT r.review_id, m.title AS 제목, r.writer AS 작성자, r.score AS 별점
FROM reviews r
JOIN movies m ON r.movie_id = m.movie_id
ORDER BY r.review_id;

-- @ex P4-06 '영화광' 이 쓴 관람평의 영화 제목과 별점을 조회하세요
-- 힌트: JOIN 한 뒤 WHERE r.writer = '영화광'
-- 확인: 3행 - 우주 정거장의 하루 5, 한여름 밤의 추리 3, 시간을 달리는 택배 4
SELECT m.title AS 제목, r.score AS 별점
FROM reviews r
JOIN movies m ON r.movie_id = m.movie_id
WHERE r.writer = '영화광'
ORDER BY r.review_id;

-- @ex P4-07 별점이 5점인 관람평의 영화 제목, 장르, 한 줄 평을 조회하세요
-- 힌트: WHERE r.score = 5
-- 확인: 4행
SELECT m.title AS 제목, m.genre AS 장르, r.memo AS 한줄평
FROM reviews r
JOIN movies m ON r.movie_id = m.movie_id
WHERE r.score = 5
ORDER BY r.review_id;

-- @ex P4-08 관람평이 있는 영화마다 관람평 수와 평균 별점(소수 첫째 자리까지 반올림)을 구하고, 평균 별점이 높은 순으로 보여 주세요 (같으면 제목순)
-- 힌트: JOIN → GROUP BY m.title → round(avg(r.score), 1)
-- 확인: 7행. 평균 별점 5.0 인 고양이 탐정 나비, 푸른 기차역이 맨 위
SELECT m.title AS 제목, count(*) AS 관람평수, round(avg(r.score), 1) AS 평균별점
FROM reviews r
JOIN movies m ON r.movie_id = m.movie_id
GROUP BY m.title
ORDER BY 평균별점 DESC, m.title;

-- @ex P4-09 모든 영화의 제목과 관람평 수를 영화 번호 순으로 조회하세요 - 관람평이 없는 영화는 0 으로
-- 힌트: FROM movies m LEFT JOIN reviews r ... 그리고 count(*) 가 아니라 count(r.review_id)  (예제 08-07)
-- 확인: 14행, 관람평이 없는 영화는 0
SELECT m.movie_id, m.title AS 제목, count(r.review_id) AS 관람평수
FROM movies m
LEFT JOIN reviews r ON r.movie_id = m.movie_id
GROUP BY m.movie_id, m.title
ORDER BY m.movie_id;

-- @ex P4-10 관람평이 하나도 없는 영화의 제목만 조회하세요
-- 힌트: LEFT JOIN 하면 짝이 없는 행의 r 쪽 컬럼은 NULL → WHERE r.review_id IS NULL
-- 확인: 7편
SELECT m.title AS 관람평없는영화
FROM movies m
LEFT JOIN reviews r ON r.movie_id = m.movie_id
WHERE r.review_id IS NULL
ORDER BY m.movie_id;

-- @ex P4-11 장르별 평균 별점(소수 첫째 자리)과 관람평 수를 구하세요 (관람평이 있는 장르만, 평균 별점 높은 순)
-- 힌트: GROUP BY m.genre
-- 확인: 5행. 드라마·애니메이션이 5.0 으로 맨 위, 액션이 3.0 으로 맨 아래
SELECT m.genre AS 장르, count(*) AS 관람평수, round(avg(r.score), 1) AS 평균별점
FROM reviews r
JOIN movies m ON r.movie_id = m.movie_id
GROUP BY m.genre
ORDER BY 평균별점 DESC, m.genre;

-- @ex P4-12 관람평이 달린 영화 '우주 정거장의 하루'(1번)를 지워 보세요 [error]
-- 힌트: 관람평이 이 영화를 가리키고 있으므로 외래 키가 막습니다 (예제 08-08)
-- 확인: ERROR: update or delete on table "movies" violates foreign key constraint ... on table "reviews"
DELETE FROM movies WHERE movie_id = 1;

-- @ex P4-13 관람평이 없는 영화 '마지막 수업'(4번)은 지울 수 있습니다. 지우고 RETURNING 으로 제목을 확인하세요
-- 힌트: DELETE ... WHERE movie_id = 4 RETURNING title
-- 확인: 마지막 수업 1행
DELETE FROM movies WHERE movie_id = 4 RETURNING movie_id, title;

-- @ex P4-14 reviews 에 '좋아요 수' 컬럼 likes(정수, 필수, 기본값 0)를 추가하고, 1번 관람평에 12, 3번에 30, 6번에 7 을 넣은 뒤 좋아요가 많은 관람평 3개를 영화 제목과 함께 조회하세요
-- 힌트: ALTER TABLE reviews ADD COLUMN likes INTEGER NOT NULL DEFAULT 0;  (예제 08-02) 그다음 UPDATE 세 번
-- 확인: 반전에 소름(30) → 우주 장면이 압도적(12) → 시원한 액션(7)
ALTER TABLE reviews ADD COLUMN likes INTEGER NOT NULL DEFAULT 0;   -- 기존 행은 0 으로 채워진다
UPDATE reviews SET likes = 12 WHERE review_id = 1;
UPDATE reviews SET likes = 30 WHERE review_id = 3;
UPDATE reviews SET likes = 7  WHERE review_id = 6;
SELECT m.title AS 제목, r.memo AS 한줄평, r.likes AS 좋아요
FROM reviews r
JOIN movies m ON r.movie_id = m.movie_id
ORDER BY r.likes DESC
LIMIT 3;

-- ---------------------------------------------------------------- 09장. 게시판 SQL (도전 과제 준비)
-- @ex P4-15 게시판에 연습 글 25개를 한 번에 넣으세요. 아래 SQL 을 그대로 실행한 뒤 전체 글 수를 세어 보세요
-- 자료: INSERT INTO posts (title, writer, content)
-- 자료: SELECT '연습 글 ' || n, CASE WHEN n % 3 = 0 THEN '이수강' ELSE '김학생' END, n || '번째 연습 글입니다.'
-- 자료: FROM generate_series(1, 25) AS n;
-- 힌트: 문제지(.sql)에서는 자료 줄을 복사한 뒤 줄 앞의 '-- 자료: ' 만 지우면 됩니다. 실습지(PDF)의 자료 상자는 그대로 복사해 쓰세요
-- 힌트: generate_series(1, 25) 는 1~25 숫자 25행을 만들어 주는 함수입니다. 숫자마다 글이 하나씩 들어갑니다
-- 확인: 처음 상태(환영 글 1개)였다면 26개
INSERT INTO posts (title, writer, content)
SELECT '연습 글 ' || n,                                      -- 제목: 연습 글 1, 연습 글 2, ...
       CASE WHEN n % 3 = 0 THEN '이수강' ELSE '김학생' END,  -- 3의 배수 번째 글만 이수강
       n || '번째 연습 글입니다.'
FROM generate_series(1, 25) AS n;
SELECT count(*) AS 전체글수 FROM posts;

-- @ex P4-16 [도전 과제 1 준비] 최신 글이 위로 오게 한 페이지에 10개씩 보여 줄 때 2페이지의 post_id, title 을 조회하세요
-- 힌트: ORDER BY post_id DESC LIMIT 10 OFFSET 10  - n 페이지의 OFFSET 은 (n - 1) × 10
-- 확인: 10행 (연습 글 15 ~ 연습 글 6)
SELECT post_id, title
FROM posts
ORDER BY post_id DESC
LIMIT 10 OFFSET 10;

-- @ex P4-17 [도전 과제 2 준비] 제목에 '글 1' 이 들어간 글을 최신순으로 찾으세요. 대소문자를 가리지 않는 ILIKE 를 써 보세요
-- 힌트: WHERE title ILIKE '%글 1%'  - ILIKE 는 영어 대소문자를 구별하지 않는 LIKE
-- 확인: 11개 (연습 글 1, 10~19)
SELECT post_id, title FROM posts WHERE title ILIKE '%글 1%' ORDER BY post_id DESC;

-- @ex P4-18 [도전 과제 3 준비] 전체 글 수, 그리고 작성자별 글 수를 많은 순으로 구하세요
-- 힌트: count(*) 와 GROUP BY writer
-- 확인: 김학생 17, 이수강 8, 관리자 1 (처음 상태에서 시작한 경우)
SELECT count(*) AS 전체글수 FROM posts;
SELECT writer AS 작성자, count(*) AS 글수
FROM posts
GROUP BY writer
ORDER BY 글수 DESC, writer;

-- @ex P4-19 [도전 과제 4 준비] 댓글 테이블 comments 를 만드세요 - comment_id(자동 번호, 기본 키), post_id(필수, posts 참조, 글을 지우면 댓글도 함께 삭제), writer(필수, 50자), content(필수, 500자), created_at(기본값 지금)
-- 힌트: REFERENCES posts (post_id) ON DELETE CASCADE  - CASCADE 는 '부모 글이 지워지면 자식 댓글도 따라 지워라'
-- 확인: 오류 없이 만들어지면 성공
CREATE TABLE IF NOT EXISTS comments (
    comment_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    post_id     INTEGER NOT NULL REFERENCES posts (post_id) ON DELETE CASCADE,  -- 글 삭제 → 댓글도 삭제
    writer      VARCHAR(50)  NOT NULL,
    content     VARCHAR(500) NOT NULL,
    created_at  TIMESTAMP    NOT NULL DEFAULT now()
);

-- @ex P4-20 가장 최근 글에 댓글 2개를 달고, 그 글의 댓글을 오래된 순으로 조회하세요
-- 힌트: 가장 최근 글 번호는 (SELECT max(post_id) FROM posts) 로 구할 수 있습니다. 번호를 직접 확인해 숫자로 써도 됩니다
-- 확인: 2행
INSERT INTO comments (post_id, writer, content) VALUES
    ((SELECT max(post_id) FROM posts), '이수강', '좋은 글이네요'),
    ((SELECT max(post_id) FROM posts), '김학생', '감사합니다!');
SELECT comment_id, writer, content
FROM comments
WHERE post_id = (SELECT max(post_id) FROM posts)
ORDER BY comment_id;

-- @ex P4-21 글 목록에 댓글 수를 함께 보여 주세요 - 최신 글 5개의 post_id, title, 댓글 수
-- 힌트: posts p LEFT JOIN comments c ... GROUP BY p.post_id, p.title,  count(c.comment_id)
-- 확인: 5행, 첫 행(연습 글 25)만 댓글 2, 나머지는 0
SELECT p.post_id, p.title, count(c.comment_id) AS 댓글수
FROM posts p
LEFT JOIN comments c ON c.post_id = p.post_id
GROUP BY p.post_id, p.title
ORDER BY p.post_id DESC
LIMIT 5;

-- @ex P4-22 댓글이 달린 가장 최근 글을 지우면 댓글은 어떻게 될까요? 글을 지운 뒤 댓글 수를 세어 보세요
-- 힌트: ON DELETE CASCADE 덕분에 외래 키 오류 없이 댓글도 함께 지워집니다 (P4-12 와 비교)
-- 확인: 댓글 수 0
DELETE FROM posts WHERE post_id = (SELECT max(post_id) FROM posts) RETURNING post_id, title;
SELECT count(*) AS 남은댓글 FROM comments;
