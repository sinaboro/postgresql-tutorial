# 정답과 실행 결과

이 장의 SQL 정답은 저장소의 `practice/dayN_answers.sql` 과 같고, ‘실행 결과’ 는 그 정답을 PostgreSQL 18 에서 실습지 순서대로 실제로 실행한 결과입니다. 내 SQL 이 정답과 모양이 달라도 **결과가 같으면 정답**입니다. 예를 들어 `IN ('A', 'B')` 와 `= 'A' OR = 'B'`, `BETWEEN` 과 `>= AND <=` 는 같은 결과를 냅니다.

## 1일차 - 개념 확인 정답

| 번호 | 정답 |
|---|---|
| A1 | DB 는 여러 사람과 프로그램이 함께 쓰려고 체계적으로 모아 둔 **데이터 자체**, DBMS 는 그 데이터를 저장·검색·수정·보호하는 **프로그램**. PostgreSQL 은 DBMS |
| A2 | 행 = 데이터 한 건(학생 한 명), 열 = 데이터의 항목 하나(이름, 학번, 학과). 모든 행이 같은 열을 가진다 |
| A3 | **중복 불가, 빈 값(NULL) 불가**. 이름은 같은 사람이 있을 수 있고(중복), 한 사람을 콕 집어 낼 수 없으므로 학번 같은 번호를 쓴다 |
| A4 | Create = `INSERT`, Read = `SELECT`, Update = `UPDATE`, Delete = `DELETE` |
| A5 | ① Read ② Update ③ Create ④ Delete ⑤ Read 와 Update (글을 읽으면서 조회수를 고침) |
| A6 | 호스트 `localhost`, 포트 `5432`, 데이터베이스 `study`, 사용자 `postgres`, 비밀번호 `postgres` |
| A7 | DDL(구조 정의) `CREATE`·`ALTER`·`DROP`, DML(데이터 조작) `INSERT`·`SELECT`·`UPDATE`·`DELETE`, TCL(트랜잭션) `BEGIN`·`COMMIT`·`ROLLBACK` |
| A8 | 여러 사람이 동시에 써도 안전, 자료형·제약 조건으로 잘못된 값을 막음, 많은 데이터도 빠르게 찾음, 트랜잭션·백업으로 복구, 프로그램과 SQL 로 연결 (이 중 3가지) |
| A9 | DBeaver (사람이 SQL 을 직접 보냄), 게시판 웹 서버 FastAPI (프로그램이 SQL 을 대신 보냄) |
| A10 | 다른 테이블의 **기본 키**를 가리키는 열. 도서 테이블의 `publisher_id` 가 출판사 테이블의 `publisher_id`(기본 키)를 가리킨다 |

## 1일차 - Docker 미션 정답

| 번호 | 정답 |
|---|---|
| B2 생각해 보기 | 2개. `docker run` 은 실행할 때마다 **새 컨테이너**를 만든다. 이미지는 내려받아 둔 것을 다시 쓰므로 두 번째는 다운로드 없이 바로 실행된다 |
| B5-1 | `postgres:18` |
| B5-2 | `pg-study`. `docker exec -it pg-study ...`, `docker logs pg-study` 처럼 docker 명령에서 컨테이너를 부를 때 |
| B5-3 | 왼쪽 5432 = **PC** 의 포트(DBeaver 가 접속하는 곳), 오른쪽 5432 = **컨테이너 안** PostgreSQL 의 포트 |
| B5-4 | 데이터베이스 `study`, 비밀번호 `postgres` (`POSTGRES_DB`, `POSTGRES_PASSWORD`) |
| B5-5 | 볼륨 `pgdata` (Docker 에서는 프로젝트 이름이 붙어 `beginner_pgdata`) |
| B5-6 | `--name` → `container_name`, `-e` → `environment`, `-p` → `ports` |

## 2일차 - 첫 SQL, 테이블, INSERT

@@pa P2-01 P2-02 P2-03 P2-04 P2-05 P2-06 P2-07 P2-08 P2-09 P2-10 P2-11 P2-12 P2-13 P2-14 P2-15 P2-16 P2-17 P2-18 P2-19 P2-20 P2-21

## 3일차 - SELECT, UPDATE, DELETE

@@pa P3-01 P3-02 P3-03 P3-04 P3-05 P3-06 P3-07 P3-08 P3-09 P3-10 P3-11 P3-12 P3-13 P3-14 P3-15 P3-16 P3-17 P3-18 P3-19 P3-20 P3-21 P3-22 P3-23 P3-24 P3-25 P3-26 P3-27 P3-28 P3-29 P3-30 P3-31

## 4일차 - JOIN, 게시판 SQL

@@pa P4-01 P4-02 P4-03 P4-04 P4-05 P4-06 P4-07 P4-08 P4-09 P4-10 P4-11 P4-12 P4-13 P4-14 P4-15 P4-16 P4-17 P4-18 P4-19 P4-20 P4-21 P4-22
