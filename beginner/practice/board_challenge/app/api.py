"""api.py - 게시판 JSON API (REST 방식)  (도전 과제 완성본: 목록에 page, q 추가)

이 파일이 보여 주는 것
  - 화면(HTML) 없이 데이터(JSON)만 주고받는 API. 앱·프런트엔드가 이런 API 를 부른다.
  - CRUD 와 HTTP 메서드의 짝
        Create  POST    /api/posts
        Read    GET     /api/posts, /api/posts/{post_id}
        Update  PUT     /api/posts/{post_id}
        Delete  DELETE  /api/posts/{post_id}
  - Pydantic 모델(BaseModel)로 들어오는 JSON 을 검사한다 (빈 제목이면 자동으로 422 오류)

브라우저에서 http://localhost:8000/docs 를 열면 이 API 를 버튼으로 시험해 볼 수 있다.
SQL 은 직접 쓰지 않고 db.py 의 함수를 그대로 다시 쓴다 (화면과 API 가 같은 SQL 사용).
"""
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field

from app import db

router = APIRouter(prefix="/api/posts", tags=["게시판 API"])


class PostCreate(BaseModel):
    """새 글 JSON 의 모양 - Field 로 길이 규칙을 정한다 (DB 의 NOT NULL·VARCHAR 와 맞춤)."""
    title: str = Field(min_length=1, max_length=200, examples=["API 로 쓴 글"])
    writer: str = Field(min_length=1, max_length=50, examples=["홍길동"])
    content: str = Field(min_length=1, examples=["본문입니다"])


class PostUpdate(BaseModel):
    """수정 JSON - 작성자는 바꾸지 않는다."""
    title: str = Field(min_length=1, max_length=200)
    content: str = Field(min_length=1)


@router.get("")
def read_all(page: int = 1, q: str = ""):  # [과제 1·2] /api/posts?page=2&q=도커 처럼 쓸 수 있다
    return db.list_posts(page, q.strip())   # 딕셔너리 리스트 → FastAPI 가 JSON 으로 바꿔 준다


@router.get("/{post_id}")
def read_one(post_id: int):
    post = db.get_post(post_id)
    if post is None:
        raise HTTPException(status_code=404, detail="글을 찾을 수 없습니다")
    return post


@router.post("", status_code=201)           # 201 Created: 새로 만들었다
def create(body: PostCreate):
    post_id = db.create_post(body.title, body.writer, body.content)
    return db.get_post(post_id)             # 만들어진 글 전체를 돌려준다


@router.put("/{post_id}")
def update(post_id: int, body: PostUpdate):
    if not db.update_post(post_id, body.title, body.content):
        raise HTTPException(status_code=404, detail="글을 찾을 수 없습니다")
    return db.get_post(post_id)


@router.delete("/{post_id}", status_code=204)   # 204 No Content: 지웠고 돌려줄 내용은 없다
def delete(post_id: int):
    if not db.delete_post(post_id):
        raise HTTPException(status_code=404, detail="글을 찾을 수 없습니다")
