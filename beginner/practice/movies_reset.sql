-- =====================================================================
-- movies_reset.sql - 오후 실습용 영화 데이터 되돌리기
--   movies 테이블을 "2일차 오후 실습을 마친 상태"(영화 14편)로 다시 만듭니다.
--   이럴 때 실행하세요.
--     - 3일차 오후 실습을 시작할 때 (2일차를 건너뛰었거나 데이터가 다를 때)
--     - 3일차에 데이터를 고치거나 지워서 결과가 실습지와 다를 때
--     - 4일차 오후 실습을 시작하기 전 (4일차의 reviews 테이블도 지워집니다)
--   실행 방법: 파일 전체를 열고 Alt+X (스크립트 실행)
--   books, publishers, posts 테이블은 건드리지 않습니다.
-- =====================================================================

DROP TABLE IF EXISTS reviews;                 -- 4일차에 만드는 테이블 (movies 를 참조하므로 먼저 지움)
DROP TABLE IF EXISTS movies CASCADE;          -- 있으면 지운다 (없어도 오류 없음)
DROP TABLE IF EXISTS todo;                    -- 2일차 연습 테이블

CREATE TABLE movies (
    movie_id      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,  -- 자동 번호 + 기본 키
    title         VARCHAR(100) NOT NULL,                             -- 제목
    director      VARCHAR(30)  NOT NULL,                             -- 감독
    genre         VARCHAR(10)  NOT NULL,                             -- 장르
    running_time  INTEGER      NOT NULL CHECK (running_time > 0),    -- 상영 시간(분)
    age_limit     INTEGER      NOT NULL DEFAULT 0,                   -- 관람 나이: 0=전체, 12, 15, 19
    ticket_price  INTEGER      NOT NULL DEFAULT 12000 CHECK (ticket_price >= 0),  -- 관람료
    code          VARCHAR(10)  UNIQUE,                               -- 영화 코드
    release_date  DATE                                               -- 개봉일 (개봉 예정이면 NULL)
);

INSERT INTO movies (title, director, genre, running_time, age_limit, ticket_price, code, release_date) VALUES
    ('우주 정거장의 하루', '김도현', 'SF',         128, 12, 14000, 'MV-001', '2024-12-18'),
    ('한여름 밤의 추리',   '이서윤', '스릴러',     112, 15, 13000, 'MV-002', '2025-07-30'),
    ('고양이 탐정 나비',   '박지호', '애니메이션',  95,  0, 11000, 'MV-003', '2025-01-22'),
    ('마지막 수업',        '최유진', '드라마',     121, 12, 12000, 'MV-004', '2023-03-01'),
    ('서울 좀비 대탈출',   '정민혁', '액션',       118, 19, 14000, 'MV-005', '2024-08-14'),
    ('별을 세는 아이',     '한소율', '드라마',     104,  0, 12000, 'MV-006', '2022-05-05'),
    ('시간을 달리는 택배', '김도현', 'SF',         109, 12, 13000, 'MV-007', '2025-10-01'),
    ('깊은 바다의 비밀',   '오하린', '다큐멘터리',  88,  0,  9000, 'MV-008', '2024-06-06'),
    ('그림자 추격자',      '이서윤', '스릴러',     125, 19, 14000, 'MV-009', '2023-11-08'),
    ('용감한 꼬마 기사',   '박지호', '애니메이션',  90,  0, 11000, 'MV-010', '2023-12-20'),
    ('로봇 요리사',        '정민혁', '액션',       101, 12, 13000, 'MV-011', NULL),
    ('푸른 기차역',        '최유진', '드라마',     115, 15, 12000, 'MV-012', '2025-04-16');
INSERT INTO movies (title, director, genre, running_time)                 -- 나머지는 기본값/NULL
VALUES ('산골 마을 음악회', '한소율', '다큐멘터리', 97);
INSERT INTO movies (title, director, genre, running_time, age_limit, ticket_price, code, release_date)
VALUES ('달빛 레이서', '김도현', '액션', 113, 15, 14000, 'MV-014', '2025-12-24');

SELECT count(*) AS 영화수 FROM movies;          -- 14 가 나오면 성공
