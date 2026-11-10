-- =====================================================================
-- 03장. DBeaver 로 첫 SQL 실행하기
--   DBeaver 에서 study 데이터베이스에 연결한 뒤 실행합니다.
--   예제 하나(-- @ex 부터 다음 -- @ex 앞까지)를 마우스로 선택하고 Alt+X 를 누르세요.
--   한 문장만 실행할 때는 커서를 그 문장에 두고 Ctrl+Enter.
-- =====================================================================

-- @ex 03-01 SQL 로 계산기처럼 질문해 보기
SELECT 1 + 2;                         -- SELECT 는 "결과를 보여 줘" 라는 뜻
SELECT 10 * 3 AS 곱하기, 10 / 3 AS 정수나누기, 10 / 3.0 AS 실수나누기;   -- AS 는 결과 열 이름

-- @ex 03-02 문자열은 작은따옴표로 감싼다
SELECT 'Hello, PostgreSQL!' AS 인사;
SELECT '데이터' || '베이스' AS 이어붙이기;     -- || 는 문자열 이어 붙이기
SELECT length('안녕하세요') AS 글자수;

-- @ex 03-03 서버에게 물어보기 - 버전, 현재 DB, 접속 사용자
SELECT version();                     -- 어떤 PostgreSQL 인지
SELECT current_database() AS 데이터베이스, current_user AS 사용자;

-- @ex 03-04 오늘 날짜와 현재 시각 (실행할 때마다 값이 다릅니다)
SELECT current_date AS 오늘, now() AS 지금;
SELECT current_date + 100 AS 백일후;   -- 날짜 + 정수 = 며칠 뒤

-- @ex 03-05 오타가 있으면 오류 메시지가 나온다 [error]
SELEC 1 + 2;                          -- SELECT 의 T 가 빠졌다 → syntax error
