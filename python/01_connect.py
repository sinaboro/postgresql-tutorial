"""19-01 접속하고 첫 쿼리 실행하기"""
from db import connect          # 같은 폴더의 db.py 에 있는 connect 함수

# with 블록을 벗어나면 커넥션이 자동으로 닫힌다
with connect() as conn:
    # 커서(cursor): SQL 을 보내고 결과를 받아 오는 통로
    with conn.cursor() as cur:
        cur.execute("SELECT current_database(), current_user, version()")
        # fetchone() 은 결과 한 행을 튜플로 준다 → 값 3개를 변수 3개에 나눠 담는다
        db, user, version = cur.fetchone()
        print("DB      :", db)
        print("USER    :", user)
        print("VERSION :", version.split(",")[0])

        cur.execute("SELECT count(*) FROM customers")
        # 결과가 값 하나여도 (20,) 같은 튜플이므로 [0] 으로 첫 값을 꺼낸다
        print("고객 수 :", cur.fetchone()[0])
