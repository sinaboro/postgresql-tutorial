# 교재 안내

@@toc

@@pagebreak

## 이 과정의 목표

이 교재는 **데이터베이스를 처음 배우는 분**을 위한 12시간 입문 과정입니다. Docker 를 한 번도 써 보지 않았어도 괜찮습니다. 프로그램 설치부터 차근차근 따라 하면 과정이 끝날 때 다음을 할 수 있습니다.

- 데이터베이스, 테이블, 행·열, 기본 키·외래 키가 무엇인지 설명할 수 있다.
- Docker 로 PostgreSQL 서버를 실행하고, 멈추고, 지우고, 다시 만들 수 있다.
- SQL 로 데이터를 **넣고(Create) · 읽고(Read) · 고치고(Update) · 지울(Delete)** 수 있다. 이 네 가지를 줄여 **CRUD** 라고 부릅니다.
- FastAPI 로 만든 게시판이 화면 뒤에서 어떤 SQL 을 실행하는지 이해하고 직접 고쳐 볼 수 있다.

## 과정 일정 (12시간)

| 일차 | 장 | 주제 | 시간 |
|---|---|---|---|
| 1일차 | 01 | 데이터베이스란 무엇인가 - 테이블, 행·열, 키, SQL, CRUD | 1시간 |
| | 02 | Docker 처음 써 보기 - 설치, 이미지·컨테이너, docker compose 로 PostgreSQL 실행 | 2시간 |
| 2일차 | 03 | DBeaver 연결과 첫 SQL | 1시간 |
| | 04 | 테이블 만들기 - 자료형과 제약 조건 | 1시간 |
| | 05 | Create - 데이터 넣기 (INSERT) | 1시간 |
| 3일차 | 06 | Read - 데이터 조회하기 (SELECT, WHERE, ORDER BY, 집계) | 2시간 |
| | 07 | Update / Delete - 고치기와 지우기, 트랜잭션 맛보기 | 1시간 |
| 4일차 | 08 | 테이블 관계 - 외래 키와 JOIN | 1시간 |
| | 09 | 미니 프로젝트 - FastAPI + PostgreSQL CRUD 게시판 | 2시간 |

## 준비물

| 준비물 | 용도 | 설치 |
|---|---|---|
| **Docker Desktop** | PostgreSQL 서버와 게시판 서버를 실행 | 2장 |
| **DBeaver Community** | SQL 을 작성하고 실행하는 프로그램 | 3장 |
| 웹 브라우저 | 9장 게시판 화면 (Chrome, Edge 등) | 이미 있음 |
| 코드 편집기 (선택) | 9장 게시판 코드 읽기·고치기. VS Code 추천 | https://code.visualstudio.com |

Python 은 설치하지 않아도 됩니다. 게시판 서버도 Docker 컨테이너 안에서 실행됩니다.

> [!NOTE] 컴퓨터 요구 사항
> Windows 10(22H2 이상) 또는 Windows 11 64비트, 메모리 8GB 이상을 권장합니다. macOS 는 Apple 칩(M1~)과 Intel 모두 됩니다. 회사·학교 PC 는 관리자 권한이 있어야 Docker 를 설치할 수 있습니다.

## 저장소 구조

예제 저장소: **https://github.com/sinaboro/postgresql-tutorial** 의 `beginner` 폴더가 이 과정의 자료입니다. (저장소의 나머지는 이 과정을 마친 뒤 이어서 공부할 20장짜리 본 과정입니다.)

| 경로 | 내용 |
|---|---|
| `beginner/docker-compose.yml` | 실습 서버 설정 - PostgreSQL(db)과 게시판(board) |
| `beginner/sql/` | 장별 예제 SQL (`03_first_sql.sql` ~ `09_board.sql`). 교재의 ‘예제 NN-MM’ 번호와 같습니다 |
| `beginner/sql/00_reset.sql` | 도서(books) 실습 데이터를 처음 상태로 되돌리는 스크립트 |
| `beginner/exercises/` | 실습 문제지 |
| `beginner/solutions/` | 실습 문제 정답 (먼저 직접 풀어 본 뒤 확인하세요) |
| `beginner/practice/` | **오후 실습** 문제지·정답·영화 데이터 되돌리기·게시판 도전 과제 완성본. 실습지는 `docs/PostgreSQL_입문_오후실습.pdf` |
| `beginner/board/` | 9장 FastAPI 게시판 소스 코드 |
| `beginner/docs/` | 이 교재(PDF)와 원고 |

## 이 교재를 읽는 법

| 구성 요소 | 내용 |
|---|---|
| 학습 목표 | 그 장을 마치면 할 수 있어야 하는 것 |
| 예제 | 저장소의 예제 SQL 과 **실제 실행 결과**. 직접 실행해 결과를 비교해 보세요 |
| 핵심 포인트 | 꼭 기억할 내용 |
| TIP / 주의 / 참고 | 알아 두면 좋은 기능, 자주 틀리는 부분, 보충 설명 |
| 자주 묻는 질문 | 수업에서 자주 나오는 질문과 답 |
| 실습 문제 | 장별 확인 문제 (문제지 `exercises/`, 정답 `solutions/`) |

- 회색 상자의 명령은 **명령 프롬프트(터미널)** 에 입력하는 명령이고, 파란 제목의 ‘예제’ 상자는 **DBeaver** 에서 실행하는 SQL 입니다.
- 교재의 ‘실행 결과’는 psql 형식(글자로 그린 표)입니다. DBeaver 에서는 같은 내용이 **결과 그리드(표)** 로 나옵니다.
- SQL 키워드는 대문자(`SELECT`), 테이블·컬럼 이름은 소문자(`books`)로 씁니다. 대소문자를 구분하지는 않지만 읽기 쉽게 하기 위한 습관입니다.
- 제목에 `[error]` 가 붙은 예제는 **일부러 오류를 내 보는 예제**입니다. 오류 메시지를 읽는 연습도 공부입니다.
