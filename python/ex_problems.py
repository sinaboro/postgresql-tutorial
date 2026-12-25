"""19장 실습 문제

실행:  python ex_problems.py
함수 네 개를 완성하면 파일 맨 아래의 채점 코드가 '맞음 / 다시' 를 알려 줍니다.
힌트를 보기 전에 01 ~ 04 예제 가운데 비슷한 것을 먼저 찾아보세요.
"""
import pandas as pd

from db import connect


# @ex 19-Q1 등급(grade)을 받아 그 등급 고객의 이름을 고객 번호 순서의 리스트로 돌려주는 함수를 만드세요
# 힌트: 02_query_params.py 의 1)번과 같습니다. 값은 `%s` 로 넘기고, 값이 하나여도 `(grade,)` 처럼 쉼표를 붙입니다
# 확인: customers_by_grade("VIP") 가 이름 2개짜리 리스트
def customers_by_grade(conn, grade):
    # TODO: 여기에 코드를 쓰고, 아래 return None 을 지우거나 고치세요
    return None


# @ex 19-Q2 검색어가 이름에 들어 있는 상품을 찾아 이름 리스트(상품 번호 순)를 돌려주는 함수를 만드세요
# 힌트: SQL 은 `name LIKE %s`, 앞뒤의 % 는 SQL 이 아니라 값에 붙입니다: `f"%{word}%"`
# 확인: "노트북" 은 3개, "' OR '1'='1" 같은 공격 문자열은 0개
def search_products(conn, word):
    # TODO: 여기에 코드를 쓰고, 아래 return None 을 지우거나 고치세요
    return None


# @ex 19-Q3 재고가 충분할 때만 qty 만큼 줄이고 True, 모자라면 아무것도 바꾸지 않고 False 를 돌려주는 함수를 만드세요
# 힌트: `UPDATE … WHERE product_id = %s AND stock >= %s` 를 실행한 뒤 커서의 `rowcount`(바뀐 행 수)를 봅니다
# 확인: 재고 6개인 3번 상품에서 2개는 True(재고 4), 100개는 False(재고 그대로 4)
def sell(conn, product_id, qty):
    # TODO: 여기에 코드를 쓰고, 아래 return None 을 지우거나 고치세요
    return None


# @ex 19-Q4 배송 도시별 매출(취소 제외) 상위 3곳을 DataFrame(열 이름: city, sales)으로 돌려주는 함수를 만드세요
# 힌트: 집계와 정렬은 SQL 로 끝내고(07-Q5), DataFrame 만들기는 04_pandas_report.py 를 보세요
# 확인: 서울 35208400, 광주 16331300, 인천 12576100
def top_cities(conn):
    # TODO: 여기에 코드를 쓰고, 아래 return None 을 지우거나 고치세요
    return None


# ---------------------------------------------------------------- 채점 (고치지 않습니다)
def check(name, got, want):
    print(f"[{'맞음' if got == want else '다시'}] {name}")
    if got != want:
        print("       내 결과 :", got)
        print("       기대값  :", want)


if __name__ == "__main__":
    with connect() as conn:
        check("19-Q1 VIP 고객", customers_by_grade(conn, "VIP"), ["김민준", "윤지호"])
        check("19-Q2 '노트북' 검색", search_products(conn, "노트북"),
              ["비즈니스 노트북 15", "게이밍 노트북 X17", "노트북 거치대"])
        check("19-Q2 공격 문자열", search_products(conn, "' OR '1'='1"), [])

        def stock():
            return conn.execute("SELECT stock FROM products WHERE product_id = 3").fetchone()[0]

        check("19-Q3 재고 충분", (sell(conn, 3, 2), stock()), (True, 4))
        check("19-Q3 재고 부족", (sell(conn, 3, 100), stock()), (False, 4))
        conn.rollback()                 # 시험 삼아 줄인 재고를 되돌린다 → 여러 번 실행해도 결과가 같다

        df = top_cities(conn)
        check("19-Q4 도시별 매출", None if df is None else df.values.tolist(),
              [["서울", 35208400], ["광주", 16331300], ["인천", 12576100]])
