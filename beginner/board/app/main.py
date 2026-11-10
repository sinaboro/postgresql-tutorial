"""main.py - 미니 게시판 웹 서버 (FastAPI + Jinja2 템플릿)

이 파일이 보여 주는 것
  - 주소(URL)마다 함수를 하나씩 연결하는 FastAPI 의 기본 구조 (@app.get, @app.post)
  - 화면 요청 → db.py 의 함수(SQL 실행) → 결과를 HTML 템플릿에 채워 돌려주기
  - HTML <form> 은 GET/POST 만 보낼 수 있으므로 수정·삭제도 POST 로 받는다

  주소                      방식   하는 일                 CRUD
  /                         GET    글 목록                 Read
  /posts/new                GET    글쓰기 화면
  /posts                    POST   새 글 저장              Create
  /posts/{post_id}          GET    글 읽기 (조회수 +1)      Read
  /posts/{post_id}/edit     GET    수정 화면
  /posts/{post_id}/edit     POST   수정 내용 저장           Update
  /posts/{post_id}/delete   POST   글 삭제                 Delete
  /docs                            JSON API 시험 화면 (api.py)

실행: docker compose up -d --build  →  http://localhost:8000
"""
from contextlib import asynccontextmanager
from pathlib import Path

from fastapi import FastAPI, Form, HTTPException, Request
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates

from app import api, db

BASE_DIR = Path(__file__).resolve().parent


@asynccontextmanager
async def lifespan(app: FastAPI):
    db.init_db()            # 서버가 켜질 때 한 번: posts 테이블이 없으면 만든다
    yield                   # 여기서부터 요청을 받는다


app = FastAPI(title="미니 게시판", lifespan=lifespan)
# CSS 파일은 /static/... 주소로 그대로 내려준다
app.mount("/static", StaticFiles(directory=BASE_DIR / "static"), name="static")
# JSON API(/api/posts ...)를 붙인다. 아래 화면용 주소는 include_in_schema=False 로
# /docs 목록에서 숨겨서 /docs 에는 JSON API 만 보이게 한다
app.include_router(api.router)
# HTML 틀. 템플릿 안의 {{ 값 }} 자리를 파이썬이 넘긴 값으로 채운다
templates = Jinja2Templates(directory=BASE_DIR / "templates")


def find_post_or_404(post_id: int):
    """글이 없으면 404 오류 화면을, 있으면 글(딕셔너리)을 돌려준다."""
    post = db.get_post(post_id)
    if post is None:
        raise HTTPException(status_code=404, detail="글을 찾을 수 없습니다")
    return post


# ------------------------------------------------------------------ Read: 목록
@app.get("/", response_class=HTMLResponse, include_in_schema=False)
def post_list(request: Request):
    posts = db.list_posts()                                       # SELECT ... ORDER BY post_id DESC
    return templates.TemplateResponse(request, "list.html", {"posts": posts})


# ------------------------------------------------------------------ Create
@app.get("/posts/new", response_class=HTMLResponse, include_in_schema=False)
def new_form(request: Request):
    # 같은 form.html 을 글쓰기·수정에 함께 쓴다. post=None 이면 글쓰기 화면
    return templates.TemplateResponse(request, "form.html", {"post": None})


@app.post("/posts", include_in_schema=False)
def create(title: str = Form(), writer: str = Form(), content: str = Form()):
    # Form() : <input name="title"> 처럼 이름이 같은 입력 칸의 값을 받는다
    post_id = db.create_post(title.strip(), writer.strip(), content.strip())   # INSERT ... RETURNING
    # 저장 후에는 새 글 화면으로 이동시킨다 (303: "이 주소로 GET 해서 가세요")
    return RedirectResponse(f"/posts/{post_id}", status_code=303)


# ------------------------------------------------------------------ Read: 상세
@app.get("/posts/{post_id}", response_class=HTMLResponse, include_in_schema=False)
def detail(request: Request, post_id: int):        # {post_id} 자리의 값이 정수로 들어온다
    db.add_view(post_id)                            # UPDATE posts SET views = views + 1
    post = find_post_or_404(post_id)                # SELECT * FROM posts WHERE post_id = %s
    return templates.TemplateResponse(request, "detail.html", {"post": post})


# ------------------------------------------------------------------ Update
@app.get("/posts/{post_id}/edit", response_class=HTMLResponse, include_in_schema=False)
def edit_form(request: Request, post_id: int):
    post = find_post_or_404(post_id)                # 기존 내용을 입력 칸에 채워 보여 준다
    return templates.TemplateResponse(request, "form.html", {"post": post})


@app.post("/posts/{post_id}/edit", include_in_schema=False)
def update(post_id: int, title: str = Form(), content: str = Form()):
    if not db.update_post(post_id, title.strip(), content.strip()):   # UPDATE ... WHERE post_id = %s
        raise HTTPException(status_code=404, detail="글을 찾을 수 없습니다")
    return RedirectResponse(f"/posts/{post_id}", status_code=303)


# ------------------------------------------------------------------ Delete
@app.post("/posts/{post_id}/delete", include_in_schema=False)
def delete(post_id: int):
    db.delete_post(post_id)                         # DELETE FROM posts WHERE post_id = %s
    return RedirectResponse("/", status_code=303)   # 목록으로
