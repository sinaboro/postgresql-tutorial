# 부록 ∙ 빠른 참조

## Docker 명령 모음

| 명령 | 하는 일 |
|---|---|
| `docker --version` | 설치 확인 |
| `docker run hello-world` | 시험용 컨테이너 실행 |
| `docker images` | 내려받은 이미지 목록 |
| `docker ps` / `docker ps -a` | 실행 중인 / 모든 컨테이너 목록 |
| `docker logs 컨테이너` | 컨테이너 로그 |
| `docker exec -it 컨테이너 명령` | 컨테이너 안에서 명령 실행 |
| `docker stop` / `start` / `rm 컨테이너` | 멈춤 / 다시 시작 / 삭제 |
| `docker compose up -d db` | (beginner 폴더에서) DB 만 시작 |
| `docker compose up -d --build` | DB + 게시판 시작 (게시판 이미지 새로 만들기) |
| `docker compose ps` | 상태 확인 (healthy 확인) |
| `docker compose logs -f board` | 게시판 로그 계속 보기 (Ctrl+C 로 종료) |
| `docker compose restart board` | 게시판 서버 다시 시작 |
| `docker compose stop` | 모두 멈춤 (데이터 유지) |
| `docker compose down -v` | 컨테이너 + 볼륨 삭제 (데이터 삭제, 완전 초기화) |
| `docker exec -it pg-study psql -U postgres -d study` | psql 로 study 에 접속 |

## SQL 문법 요약

| 분류 | 문법 | 장 |
|---|---|---|
| 테이블 만들기 | `CREATE TABLE t (id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY, ...);` | 4 |
| 테이블 지우기 | `DROP TABLE t;` | 4 |
| 컬럼 추가 | `ALTER TABLE t ADD COLUMN c 자료형;` | 8 |
| Create | `INSERT INTO t (a, b) VALUES (1, 'x'), (2, 'y') RETURNING id;` | 5 |
| Read | `SELECT a, b FROM t WHERE 조건 ORDER BY a DESC LIMIT 10 OFFSET 0;` | 6 |
| 집계 | `SELECT c, count(*), avg(p) FROM t GROUP BY c;` | 6 |
| Update | `UPDATE t SET a = a + 1 WHERE id = 3 RETURNING *;` | 7 |
| Delete | `DELETE FROM t WHERE id = 3 RETURNING *;` | 7 |
| 트랜잭션 | `BEGIN; ... COMMIT;` 또는 `ROLLBACK;` | 7 |
| 외래 키 | `c INTEGER REFERENCES 부모 (부모_id)` | 8 |
| JOIN | `SELECT ... FROM a JOIN b ON a.fk = b.pk;` / `LEFT JOIN` | 8 |

## 자주 만나는 오류 메시지

| 메시지 | 원인 | 해결 |
|---|---|---|
| `syntax error at or near "xxx"` | 오타, 쉼표·괄호·세미콜론 빠짐 | 표시된 단어와 그 바로 앞을 확인 |
| `relation "xxx" does not exist` | 테이블 이름 오타, 아직 안 만듦, 다른 DB 에 접속 | 테이블 이름과 DBeaver 의 활성 연결(study) 확인 |
| `relation "xxx" already exists` | 같은 이름의 테이블이 이미 있음 | 그대로 쓰거나 `DROP TABLE` 후 다시 |
| `column "xxx" does not exist` | 컬럼 오타, 또는 문자열을 큰따옴표로 씀 | 문자열 값은 작은따옴표 `'...'` |
| `null value in column ... violates not-null constraint` | 필수 컬럼에 값 없음 | INSERT 에 그 컬럼 값 추가 |
| `duplicate key value violates unique constraint` | 기본 키·UNIQUE 컬럼에 같은 값 | 값 확인. INSERT 를 두 번 실행하지 않았는지 |
| `violates check constraint` | CHECK 조건 위반 (음수 가격 등) | 값 확인 |
| `violates foreign key constraint` | 없는 번호를 외래 키에 넣음 / 연결된 부모 행 삭제 | 부모 테이블 값 확인 |
| `cannot insert a non-DEFAULT value into column` | 자동 번호(IDENTITY) 컬럼에 값을 넣음 | INSERT 컬럼 목록에서 그 컬럼 빼기 |
| `must appear in the GROUP BY clause` | GROUP BY 규칙 위반 | GROUP BY 에 추가하거나 집계 함수로 |
| `current transaction is aborted` | 트랜잭션 안에서 오류가 났음 | `ROLLBACK;` 후 다시 |
| `Connection refused` (DBeaver) | DB 컨테이너가 꺼져 있음 | `docker compose up -d db` |

## Docker 없이 게시판 실행하기 (선택)

PC 에 Python 3.10 이상이 있다면 게시판을 컨테이너 대신 PC 에서 직접 실행할 수도 있습니다. DB 는 Docker 의 `pg-study` 를 그대로 씁니다.

```
cd beginner\board
python -m venv .venv
.venv\Scripts\activate                 # macOS: source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload          # http://localhost:8000
```

이때는 PC 에서 실행되므로 db.py 의 기본 접속 주소(`localhost:5432`)를 씁니다. Docker 의 board 컨테이너와 포트(8000)가 겹치므로 `docker compose stop board` 로 컨테이너를 먼저 멈추세요.

## 다음 단계

이 과정을 마쳤다면 같은 저장소의 **본 과정**(저장소 최상위, `docs/PostgreSQL_학습교안.pdf`)으로 이어서 공부할 수 있습니다. 본 과정은 쇼핑몰 데이터베이스 `shop` 으로 실습하며, 본 과정의 `docker-compose.yml` 도 5432 포트를 쓰므로 **입문 과정 서버를 먼저 멈추고**(`docker compose stop`) 시작하세요.

| 더 배우고 싶은 것 | 본 과정 장 |
|---|---|
| UPSERT(있으면 수정, 없으면 입력), MERGE | 3장 |
| 문자열·날짜 함수, CASE | 5장 |
| HAVING, ROLLUP | 6장 |
| 여러 테이블 JOIN, SELF JOIN | 7장 |
| 서브쿼리, CTE, 윈도우 함수(순위·누적) | 8~10장 |
| 정규화와 데이터 모델링 | 11장 |
| 인덱스와 실행 계획 (빠른 조회) | 13장 |
| 트랜잭션과 동시성 | 14장 |
| Python 에서 PostgreSQL 다루기, pandas | 19장 |
