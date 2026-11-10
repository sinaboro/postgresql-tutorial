"""db.py - 데이터베이스 연결과 게시판 SQL 모음

이 파일이 보여 주는 것
  - psycopg(파이썬용 PostgreSQL 드라이버)로 DB 에 접속하는 방법
  - 게시판의 CRUD 가 결국 SQL 다섯 문장이라는 것
      Create : INSERT   → create_post()
      Read   : SELECT   → list_posts(), get_post()
      Update : UPDATE   → update_post(), add_view()
      Delete : DELETE   → delete_post()
  - SQL 에 값을 넣을 때는 문자열을 이어 붙이지 않고 %s 자리표시자를 쓴다 (SQL 인젝션 방지)

웹 화면(main.py)과 JSON API(api.py)는 둘 다 이 함수들만 불러 씁니다.
"""
import os
from pathlib import Path

import psycopg
from psycopg.rows import dict_row

# 접속 주소: postgresql://사용자:비밀번호@호스트:포트/데이터베이스
#   Docker 로 실행하면 docker-compose.yml 이 DATABASE_URL 을 ...@db:5432/study 로 넣어 준다.
#   PC 에서 직접 실행하면 아래 기본값(localhost)을 쓴다.
DATABASE_URL = os.environ.get("DATABASE_URL", "postgresql://postgres:postgres@localhost:5432/study")

SCHEMA_FILE = Path(__file__).resolve().parent.parent / "schema.sql"


def get_conn():
    """DB 연결을 하나 연다.

    row_factory=dict_row : 결과 한 행을 {'post_id': 1, 'title': ...} 같은 딕셔너리로 받는다.
    with get_conn() as conn: 블록이 오류 없이 끝나면 자동 COMMIT, 오류가 나면 ROLLBACK 후 연결을 닫는다.
    """
    return psycopg.connect(DATABASE_URL, row_factory=dict_row)


def init_db():
    """서버가 시작할 때 schema.sql 을 실행해 posts 테이블을 준비한다."""
    with get_conn() as conn:
        conn.execute(SCHEMA_FILE.read_text(encoding="utf-8"))


# ------------------------------------------------------------------ Read
def list_posts():
    """글 목록 - 최신 글이 위로. 본문(content)은 목록에 필요 없으니 가져오지 않는다."""
    with get_conn() as conn:
        return conn.execute(
            """
            SELECT post_id, title, writer, views, created_at
            FROM posts
            ORDER BY post_id DESC
            """
        ).fetchall()                        # 모든 행 → 딕셔너리의 리스트


def get_post(post_id):
    """글 하나 - 없으면 None."""
    with get_conn() as conn:
        return conn.execute(
            "SELECT * FROM posts WHERE post_id = %s",
            (post_id,),                     # %s 자리에 들어갈 값 (튜플: 값이 하나여도 쉼표!)
        ).fetchone()                        # 한 행 → 딕셔너리, 없으면 None


# ------------------------------------------------------------------ Create
def create_post(title, writer, content):
    """새 글을 넣고 자동으로 만들어진 글 번호를 돌려준다."""
    with get_conn() as conn:
        row = conn.execute(
            """
            INSERT INTO posts (title, writer, content)
            VALUES (%s, %s, %s)
            RETURNING post_id
            """,
            (title, writer, content),
        ).fetchone()
        return row["post_id"]


# ------------------------------------------------------------------ Update
def update_post(post_id, title, content):
    """제목과 본문을 고친다. 고친 행이 있으면 True."""
    with get_conn() as conn:
        cur = conn.execute(
            """
            UPDATE posts
            SET title = %s, content = %s, updated_at = now()
            WHERE post_id = %s
            """,
            (title, content, post_id),
        )
        return cur.rowcount == 1            # rowcount: 바뀐 행 수 (없는 글이면 0)


def add_view(post_id):
    """조회수 1 증가 - 상세 화면을 열 때마다 부른다."""
    with get_conn() as conn:
        conn.execute("UPDATE posts SET views = views + 1 WHERE post_id = %s", (post_id,))


# ------------------------------------------------------------------ Delete
def delete_post(post_id):
    """글을 지운다. 지운 행이 있으면 True."""
    with get_conn() as conn:
        cur = conn.execute("DELETE FROM posts WHERE post_id = %s", (post_id,))
        return cur.rowcount == 1
