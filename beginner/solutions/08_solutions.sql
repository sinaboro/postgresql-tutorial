-- =====================================================================
-- 실습 문제 정답 : 08장(테이블 관계와 JOIN)
--   sql/00_reset.sql → sql/08_relation.sql 을 차례로 모두 실행한 뒤 푸세요.
-- =====================================================================

-- @ex 08-Q1 출판사가 '푸른책방' 인 책의 제목과 가격을 조회하세요 (JOIN)
SELECT b.title, b.price
FROM books b
JOIN publishers p ON b.publisher_id = p.publisher_id
WHERE p.name = '푸른책방';

-- @ex 08-Q2 출판사 이름별 책의 평균 가격(반올림)을 구하세요 (책이 있는 출판사만)
SELECT p.name AS 출판사, round(avg(b.price)) AS 평균가격
FROM books b
JOIN publishers p ON b.publisher_id = p.publisher_id
GROUP BY p.name
ORDER BY 평균가격 DESC;

-- @ex 08-Q3 서울에 있는 출판사의 책을 제목, 출판사 이름과 함께 책 번호 순으로 조회하세요
SELECT b.book_id, b.title, p.name AS 출판사
FROM books b
JOIN publishers p ON b.publisher_id = p.publisher_id
WHERE p.city = '서울'
ORDER BY b.book_id;
