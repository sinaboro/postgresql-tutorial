-- =====================================================================
-- schema.sql - 게시판 테이블 (도전 과제 완성본: 댓글 테이블 comments 추가)
--   게시판 서버(app/db.py 의 init_db)가 시작할 때마다 이 파일을 실행합니다.
--   IF NOT EXISTS / WHERE NOT EXISTS 덕분에 여러 번 실행해도 안전합니다.
--   DBeaver 에서 직접 실행해도 됩니다.
-- =====================================================================

CREATE TABLE IF NOT EXISTS posts (
    post_id     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,  -- 글 번호 (자동)
    title       VARCHAR(200) NOT NULL,                  -- 제목
    writer      VARCHAR(50)  NOT NULL,                  -- 작성자
    content     TEXT         NOT NULL,                  -- 본문 (길이 제한 없는 문자열)
    views       INTEGER      NOT NULL DEFAULT 0,        -- 조회수
    created_at  TIMESTAMP    NOT NULL DEFAULT now(),    -- 작성 시각 (자동)
    updated_at  TIMESTAMP                               -- 마지막 수정 시각 (수정 전에는 NULL)
);

-- 게시판이 비어 있을 때만 환영 글 하나를 넣는다
INSERT INTO posts (title, writer, content)
SELECT '게시판에 오신 것을 환영합니다', '관리자',
       '이 게시판은 FastAPI 와 PostgreSQL 로 만든 CRUD 예제입니다.' || E'\n' ||
       '글을 쓰고(Create), 읽고(Read), 고치고(Update), 지워(Delete) 보세요.'
WHERE NOT EXISTS (SELECT 1 FROM posts);

-- [과제 4] 댓글 테이블 - 글 1개 : 댓글 여러 개 (1 : N, 8장 외래 키)
--   ON DELETE CASCADE : 글을 지우면 그 글의 댓글도 함께 지운다 (없으면 댓글 달린 글은 지울 수 없음)
CREATE TABLE IF NOT EXISTS comments (
    comment_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,                  -- 댓글 번호 (자동)
    post_id     INTEGER NOT NULL REFERENCES posts (post_id) ON DELETE CASCADE,     -- 어느 글의 댓글인지
    writer      VARCHAR(50)  NOT NULL,                                             -- 작성자
    content     VARCHAR(500) NOT NULL,                                             -- 댓글 내용
    created_at  TIMESTAMP    NOT NULL DEFAULT now()                                -- 작성 시각 (자동)
);
