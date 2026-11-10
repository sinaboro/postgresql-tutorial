-- =====================================================================
-- 09장. 게시판의 CRUD 를 SQL 로 먼저 해 보기
--   게시판 서버(app/db.py)가 실행하는 SQL 과 같은 문장입니다.
--   posts 테이블이 필요합니다. 게시판 서버를 한 번 실행했다면 이미 있고,
--   아니라면 board/schema.sql 을 먼저 실행하세요.
--   웹 화면에서 쓴 글이 있다면 결과의 번호·개수는 교재와 다를 수 있습니다.
-- =====================================================================

-- @ex 09-01 Create - 새 글 쓰기 (자동 번호를 RETURNING 으로 받는다)
INSERT INTO posts (title, writer, content)
VALUES ('SQL 로 쓴 첫 글', '김학생', 'DBeaver 에서 INSERT 로 썼습니다.')
RETURNING post_id;

-- @ex 09-02 Read - 글 목록 (최신 글이 위로, 본문은 빼고)
SELECT post_id, title, writer, views
FROM posts
ORDER BY post_id DESC;

-- @ex 09-03 Read - 글 하나 읽기 + 조회수 1 증가
UPDATE posts SET views = views + 1 WHERE post_id = 2;
SELECT post_id, title, writer, content, views FROM posts WHERE post_id = 2;

-- @ex 09-04 Update - 제목과 본문 고치기 (수정 시각도 기록)
UPDATE posts
SET title = 'SQL 로 쓴 첫 글 (수정)', content = 'UPDATE 로 고쳤습니다.', updated_at = now()
WHERE post_id = 2;
SELECT post_id, title, content, updated_at IS NOT NULL AS 수정됨 FROM posts WHERE post_id = 2;

-- @ex 09-05 Delete - 글 지우기
DELETE FROM posts WHERE post_id = 2;
SELECT post_id, title FROM posts ORDER BY post_id DESC;
