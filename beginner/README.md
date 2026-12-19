# PostgreSQL 입문 - Docker 로 시작하는 데이터베이스와 CRUD (12시간)

데이터베이스를 처음 배우는 사람을 위한 12시간 입문 과정입니다. **Docker 를 한 번도 써 보지 않았어도** 설치부터 따라 할 수 있고, 마지막에는 FastAPI + PostgreSQL 로 CRUD 게시판을 실행해 봅니다.

- **강사**: 김대철
- **교재(PDF)**: [`docs/PostgreSQL_입문교안.pdf`](docs/PostgreSQL_입문교안.pdf)
- **오후 실습지(PDF)**: [`docs/PostgreSQL_입문_오후실습.pdf`](docs/PostgreSQL_입문_오후실습.pdf) - 일차별 오후 3시간 분량, 문제마다 힌트와 확인 기준, 정답과 실행 결과
- **실습 환경**: Docker Desktop(PostgreSQL 18) + **DBeaver Community** + 웹 브라우저 (Python 설치 불필요 - 게시판도 Docker 로 실행)

교재에 실린 SQL 실행 결과는 이 폴더의 예제를 PostgreSQL 18 에서 실제로 실행해 넣은 것입니다.

## 과정 일정

| 일차 | 장 | 주제 | 시간 | 예제 |
|---|---|---|---|---|
| 1일차 | 01 | 데이터베이스란 무엇인가 - 테이블, 행·열, 키, SQL, CRUD | 1h | |
| | 02 | Docker 처음 써 보기 - 설치, 이미지·컨테이너·볼륨, docker compose | 2h | |
| 2일차 | 03 | DBeaver 연결과 첫 SQL | 1h | [03_first_sql.sql](sql/03_first_sql.sql) |
| | 04 | 테이블 만들기 - 자료형과 제약 조건 | 1h | [04_create_table.sql](sql/04_create_table.sql) |
| | 05 | **C**reate - INSERT | 1h | [05_insert.sql](sql/05_insert.sql) |
| 3일차 | 06 | **R**ead - SELECT, WHERE, ORDER BY, LIMIT, 집계 | 2h | [06_select.sql](sql/06_select.sql) |
| | 07 | **U**pdate / **D**elete - 트랜잭션 맛보기 | 1h | [07_update_delete.sql](sql/07_update_delete.sql) |
| 4일차 | 08 | 테이블 관계 - 외래 키와 JOIN | 1h | [08_relation.sql](sql/08_relation.sql) |
| | 09 | 미니 프로젝트 - FastAPI + PostgreSQL CRUD 게시판 | 2h | [09_board.sql](sql/09_board.sql), [board/](board/) |

## 빠른 시작

1. [Docker Desktop](https://www.docker.com/products/docker-desktop/) 과 [DBeaver Community](https://dbeaver.io/download/) 를 설치합니다. (자세한 설치 방법은 교재 2장, 3장)
2. 저장소를 받고 `beginner` 폴더에서 DB 서버를 시작합니다.

```bash
git clone https://github.com/sinaboro/postgresql-tutorial.git
cd postgresql-tutorial/beginner
docker compose up -d db
docker compose ps          # pg-study 의 STATUS 가 (healthy) 이면 준비 완료
```

3. DBeaver 에서 PostgreSQL 연결을 만듭니다.

| 항목 | 값 |
|---|---|
| Host / Port | `localhost` / `5432` |
| Database | `study` |
| Username / Password | `postgres` / `postgres` |

4. `sql/` 의 예제 파일을 열고(`File → Open File`), `-- @ex` 로 나뉜 예제 블록을 선택해 `Alt+X` 로 실행합니다. `study` 는 빈 데이터베이스로 시작하며, 4장에서 직접 테이블을 만듭니다.

5. (9장) 게시판까지 실행합니다.

```bash
docker compose up -d --build
```

브라우저에서 http://localhost:8000 (게시판), http://localhost:8000/docs (JSON API 시험 화면) 를 엽니다.

| 명령 | 하는 일 |
|---|---|
| `docker compose stop` | 서버 중지 (데이터 유지) |
| `docker compose logs -f board` | 게시판 로그 보기 |
| `docker compose down -v` | 컨테이너와 데이터 볼륨 삭제 (완전 초기화) |
| `docker exec -it pg-study psql -U postgres -d study` | 컨테이너 안의 psql 로 접속 |

- 도서(books) 데이터만 처음 상태(도서 12권)로 되돌리려면 DBeaver 에서 [`sql/00_reset.sql`](sql/00_reset.sql) 을 실행합니다.
- 본 과정(`../docker-compose.yml`, 컨테이너 `pg-shop`)과 같은 5432 포트를 쓰므로 둘 중 하나만 실행하세요. 동시에 쓰려면 이 폴더 `docker-compose.yml` 의 `"5432:5432"` 를 `"5433:5432"` 로 바꾸고 DBeaver 에서 5433 으로 접속합니다.

## 오후 실습 (`practice/`)

오전에 교재로 배우고, 오후에는 실습지로 혼자 풀어 봅니다. 오후 실습은 도서(`books`) 대신 **영화(`movies`)·관람평(`reviews`)** 데이터를 직접 만들어 씁니다. 문제마다 **힌트**와 스스로 맞춰 볼 **확인 기준**(실제 실행 결과)이 붙어 있습니다.

| 일차 | 오후 실습 | 문제지 | 정답 |
|---|---|---|---|
| 1일차 | 개념 확인 10 · Docker 미션 10 · 일부러 오류 내 보기 4 | 실습지 PDF | 실습지 PDF 부록 |
| 2일차 | 첫 SQL · movies 만들기 · 14편 INSERT · 제약 조건 오류 (21문제) + 교재 04~05장 4문제 | [day2_problems.sql](practice/day2_problems.sql) | [day2_answers.sql](practice/day2_answers.sql) |
| 3일차 | WHERE · 정렬 · 집계 22문제, UPDATE · DELETE · 트랜잭션 9문제 + 교재 06~07장 8문제 | [day3_problems.sql](practice/day3_problems.sql) | [day3_answers.sql](practice/day3_answers.sql) |
| 4일차 | 외래 키 · JOIN · LEFT JOIN 14문제, 게시판 SQL 8문제 + 교재 08장 3문제 + 게시판 도전 과제 1~4 | [day4_problems.sql](practice/day4_problems.sql) | [day4_answers.sql](practice/day4_answers.sql), [board_challenge/](practice/board_challenge/) |

- 3일차·4일차는 시작할 때 [`practice/movies_reset.sql`](practice/movies_reset.sql) 을 실행합니다 (영화 14편 = 2일차를 마친 상태).
- 게시판 도전 과제 완성본(페이지 나누기 · 제목 검색 · 글 수 · 댓글)은 내 게시판 옆에서 띄워 볼 수 있습니다.

```bash
docker compose --profile answer up -d --build board-answer   # http://localhost:8001 (완성본), :8000 은 내 게시판
```

## 미니 게시판 (9장)

| 화면 | 주소 | SQL |
|---|---|---|
| 글 목록 | `GET /` | `SELECT ... ORDER BY post_id DESC` |
| 글쓰기 | `GET /posts/new` → `POST /posts` | `INSERT ... RETURNING post_id` |
| 글 읽기 | `GET /posts/{id}` | `UPDATE ... views + 1`, `SELECT ... WHERE post_id = %s` |
| 글 수정 | `GET /posts/{id}/edit` → `POST /posts/{id}/edit` | `UPDATE ... WHERE post_id = %s` |
| 글 삭제 | `POST /posts/{id}/delete` | `DELETE ... WHERE post_id = %s` |
| JSON API | `/api/posts` (GET/POST), `/api/posts/{id}` (GET/PUT/DELETE) | 위와 같은 함수 재사용 |

![게시판 목록](docs/images/board_list.png)

SQL 은 모두 [`board/app/db.py`](board/app/db.py) 에 모여 있고, 값은 `%s` 자리표시자로 넘깁니다(SQL 인젝션 방지).

## 폴더 구조

```
docker-compose.yml  db(PostgreSQL 18, 컨테이너 pg-study) + board(FastAPI, 컨테이너 board-web) + board-answer(도전 과제 완성본, 선택)
sql/                장별 예제 SQL, 00_reset.sql(도서 데이터 되돌리기)
exercises/          교재 실습 문제지 (15문제)
solutions/          교재 실습 문제 정답
practice/           오후 실습: dayN_problems.sql(문제지), dayN_answers.sql(정답), movies_reset.sql, board_challenge/(도전 과제 완성본)
board/              9장 게시판 (Dockerfile, schema.sql, app/db.py·main.py·api.py, templates/, static/)
docs/               교재 PDF, 원고(docs/guide/*.md), 그림·화면 캡처(docs/images/)
```

## 교재 다시 만들기 (관리용)

저장소 최상위에서 실행합니다. 필요한 도구와 환경변수는 본 과정과 같습니다(최상위 README 참고).

```bash
python tools/build_beginner.py   # 예제·정답 실행 → 문제지(exercises/) 생성 → docs/PostgreSQL_입문교안.pdf
python tools/build_practice.py   # 오후 실습 정답 실행 → 문제지(practice/dayN_problems.sql) 생성 → docs/PostgreSQL_입문_오후실습.pdf
```
