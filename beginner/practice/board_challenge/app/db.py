"""db.py - 데이터베이스 연결과 게시판 SQL 모음  (도전 과제 1~4 완성본)

원래 board/app/db.py 에서 바뀐 곳은 [과제 N] 표시가 붙어 있습니다.
  [과제 1] 페이지 나누기  : list_posts(page) 에 LIMIT / OFFSET
  [과제 2] 제목 검색      : list_posts(keyword) 에 WHERE title ILIKE %s
  [과제 3] 글 수 통계     : count_posts(), count_by_writer()  - count(*), GROUP BY
  [과제 4] 댓글           : list_comments(), create_comment()  - comments 테이블 (schema.sql)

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
PAGE_SIZE = 10          # [과제 1] 한 페이지에 보여 줄 글 수


def search_condition(keyword):
    """[과제 2] 검색어가 있으면 WHERE 절과 값을, 없으면 빈 문자열과 빈 튜플을 돌려준다.

    값 쪽에 % 를 붙이고(f"%{keyword}%") SQL 에는 %s 자리표시자만 둔다.
    "... LIKE '%" + keyword + "%'" 처럼 SQL 문자열에 직접 이어 붙이면 SQL 인젝션 위험!
    """
    if keyword:
        return "WHERE title ILIKE %s", (f"%{keyword}%",)   # ILIKE: 영어 대소문자 구별 안 함
    return "", ()


def list_posts(page=1, keyword=""):
    """글 목록 - 최신 글이 위로, 한 페이지(PAGE_SIZE 개)만.

    [과제 1] page 페이지는 앞의 (page - 1) × PAGE_SIZE 개를 건너뛴다 → OFFSET
    [과제 2] keyword 가 있으면 제목에 그 글자가 들어간 글만
    기본값(page=1, keyword="") 덕분에 db.list_posts() 처럼 그냥 부르면 1페이지 전체 목록이 나온다.
    """
    where, params = search_condition(keyword)
    offset = (page - 1) * PAGE_SIZE
    with get_conn() as conn:
        return conn.execute(
            f"""
            SELECT post_id, title, writer, views, created_at
            FROM posts
            {where}
            ORDER BY post_id DESC
            LIMIT %s OFFSET %s
            """,                            # f-string 에는 우리가 정한 WHERE 문장만 넣는다 (사용자 입력은 %s 로)
            (*params, PAGE_SIZE, offset),   # 자리표시자 순서대로: (검색어), LIMIT, OFFSET
        ).fetchall()


def count_posts(keyword=""):
    """[과제 1·3] 글 수 - 전체 페이지 수 계산과 '전체 n개' 표시에 쓴다."""
    where, params = search_condition(keyword)
    with get_conn() as conn:
        row = conn.execute(f"SELECT count(*) AS n FROM posts {where}", params).fetchone()
        return row["n"]


def count_by_writer():
    """[과제 3] 작성자별 글 수 - 많이 쓴 사람부터 (6장 GROUP BY)."""
    with get_conn() as conn:
        return conn.execute(
            """
            SELECT writer, count(*) AS n
            FROM posts
            GROUP BY writer
            ORDER BY n DESC, writer
            """
        ).fetchall()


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


# ------------------------------------------------------------------ [과제 4] 댓글
def list_comments(post_id):
    """글 하나에 달린 댓글 - 오래된 것부터."""
    with get_conn() as conn:
        return conn.execute(
            """
            SELECT comment_id, writer, content, created_at
            FROM comments
            WHERE post_id = %s
            ORDER BY comment_id
            """,
            (post_id,),
        ).fetchall()


def create_comment(post_id, writer, content):
    """댓글을 단다. 없는 글 번호면 외래 키 오류(psycopg.errors.ForeignKeyViolation)가 난다."""
    with get_conn() as conn:
        conn.execute(
            "INSERT INTO comments (post_id, writer, content) VALUES (%s, %s, %s)",
            (post_id, writer, content),
        )
