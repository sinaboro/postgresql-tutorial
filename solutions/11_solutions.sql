-- =====================================================================
-- 실습 문제 정답 : 11장(데이터 모델링과 정규화)
--   힌트 = 막혔을 때 볼 실마리, 확인 = 맞게 풀었는지 보는 기준, 풀이 = 왜 이렇게 쓰는지
--   답은 하나가 아닙니다. 쓴 방법이 달라도 '확인' 과 결과가 같으면 맞은 것입니다.
--   결과가 다르면 앞 실습에서 데이터가 바뀐 것일 수 있습니다 → 실습 DB 초기화(교재 1장) 후 다시 실행
-- =====================================================================

-- @ex 11-Q1 수강표(학번, 이름, 과목, 교수, 연구실)를 한 표 campus.enroll_flat 에 만들어 4행을 넣고, 한 행의 연구실만 바꿔 '수정 이상' 을 확인하세요
-- 힌트: 교수 한 명이 과목을 여러 학생에게 가르치는 데이터를 넣고 `WHERE student_no = 1 AND course = 'DB'` 한 행만 UPDATE
-- 확인: 같은 김교수의 연구실이 A101 과 B205 두 가지로 나옴 (잘못된 데이터)
-- 풀이: 교수의 연구실은 한 가지 사실인데 수강 행마다 반복해서 적혀 있다. 하나만 고치면 서로 어긋난다.
DROP SCHEMA IF EXISTS campus CASCADE;      -- 다시 풀 때를 위해 먼저 지운다
CREATE SCHEMA campus;                      -- shop 의 표와 섞이지 않게 따로 만든 폴더
CREATE TABLE campus.enroll_flat (
    student_no   INTEGER,
    student_name VARCHAR(20),
    course       VARCHAR(20),
    professor    VARCHAR(20),
    office       VARCHAR(10),
    PRIMARY KEY (student_no, course)       -- 한 학생은 같은 과목을 한 번만 듣는다
);
INSERT INTO campus.enroll_flat VALUES
    (1, '김하나', 'DB',     '김교수', 'A101'),
    (1, '김하나', 'Python', '박교수', 'C303'),
    (2, '이두리', 'DB',     '김교수', 'A101'),
    (3, '박세찬', 'DB',     '김교수', 'A101');
UPDATE campus.enroll_flat SET office = 'B205' WHERE student_no = 1 AND course = 'DB';
SELECT DISTINCT professor, office FROM campus.enroll_flat WHERE professor = '김교수' ORDER BY office;

-- @ex 11-Q2 11-Q1 의 표를 제3정규형으로 나누세요 (학생, 교수, 과목, 수강 4개 표)
-- 힌트: '무엇이 정해지면 무엇이 정해지나' 를 적어 보세요. 학번→이름, 과목→교수, 교수→연구실
-- 확인: 표 4개(course, enrollment, professor, student)가 나옴 (enroll_flat 은 제외)
-- 풀이: 이름은 학번에만, 교수는 과목에만 달려 있다 → 복합 키의 일부에만 종속(2NF 위반) → 학생·과목 표로 분리.
-- 풀이: 연구실은 과목이 아니라 교수에 달려 있다 → 이행 종속(3NF 위반) → 교수 표로 분리.
-- 풀이: 학생과 과목은 N:M 관계라서 enrollment 가 가운데에서 이어 준다.
CREATE TABLE campus.student (
    student_no INTEGER PRIMARY KEY,
    name       VARCHAR(20) NOT NULL
);
CREATE TABLE campus.professor (
    name   VARCHAR(20) PRIMARY KEY,        -- 실습을 간단히 하려고 이름을 키로 썼다 (실무라면 교수 번호)
    office VARCHAR(10) NOT NULL            -- 연구실은 이제 여기 한 곳에만 있다
);
CREATE TABLE campus.course (
    name      VARCHAR(20) PRIMARY KEY,
    professor VARCHAR(20) NOT NULL REFERENCES campus.professor
);
CREATE TABLE campus.enrollment (
    student_no INTEGER     REFERENCES campus.student,
    course     VARCHAR(20) REFERENCES campus.course,
    PRIMARY KEY (student_no, course)
);
SELECT table_name FROM information_schema.tables
WHERE table_schema = 'campus' AND table_name <> 'enroll_flat' ORDER BY table_name;

-- @ex 11-Q3 나눈 표에 데이터를 넣고 김교수의 연구실을 B205 로 바꾼 뒤, JOIN 으로 원래 수강표 모양을 다시 만드세요
-- 힌트: 부모(student, professor, course)부터 넣고 enrollment 는 마지막. UPDATE 는 professor 한 행이면 됩니다
-- 확인: 4행이고 김교수가 나오는 3행 모두 B205
-- 풀이: 연구실이 한 곳에만 저장되어 있어 한 번만 고치면 모든 수강 행에 반영된다. 11-Q1 의 수정 이상이 사라졌다.
INSERT INTO campus.student VALUES (1, '김하나'), (2, '이두리'), (3, '박세찬');
INSERT INTO campus.professor VALUES ('김교수', 'A101'), ('박교수', 'C303');
INSERT INTO campus.course VALUES ('DB', '김교수'), ('Python', '박교수');
INSERT INTO campus.enrollment VALUES (1, 'DB'), (1, 'Python'), (2, 'DB'), (3, 'DB');
UPDATE campus.professor SET office = 'B205' WHERE name = '김교수';
SELECT s.student_no, s.name AS 학생, c.name AS 과목, p.name AS 교수, p.office AS 연구실
FROM campus.enrollment e
JOIN campus.student   s ON s.student_no = e.student_no
JOIN campus.course    c ON c.name = e.course
JOIN campus.professor p ON p.name = c.professor
ORDER BY s.student_no, c.name;
