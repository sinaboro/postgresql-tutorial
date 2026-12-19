-- =====================================================================
-- 실습 문제 : 04장 ~ 05장   (정답: solutions/04_05_solutions.sql)
--   회원 테이블 members 를 만들고 데이터를 넣습니다. books 와는 관계없습니다.
--   다시 풀고 싶으면 DROP TABLE members; 를 실행한 뒤 처음부터 하세요.
--   각 문제 아래에 SQL 을 작성하고 실행해 보세요.
-- =====================================================================

-- [04-Q1] 회원 테이블 members 만들기 - member_id(자동 번호, 기본 키), name(필수, 30자), email(필수, 100자, 중복 불가), age(정수, 0 이상), joined(날짜, 기본값 오늘)



-- [05-Q1] members 에 김철수(chulsoo@example.com, 25세), 이영희(younghee@example.com, 31세), 박민준(minjun@example.com, 19세) 3명을 한 번에 넣고, 만들어진 member_id 와 name 을 RETURNING 으로 확인하세요



-- [05-Q2] 나이(age)를 생략하고 회원 최수아(sua@example.com) 1명을 넣은 뒤, 모든 회원의 member_id, name, age 를 번호 순으로 조회하세요



-- [05-Q3] 이미 있는 이메일(chulsoo@example.com)로 회원을 넣으면 어떤 오류가 나는지 확인하세요


