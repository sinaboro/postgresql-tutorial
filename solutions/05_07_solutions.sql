-- =====================================================================
-- 실습 문제 정답 : 05장(함수) ~ 07장(JOIN)
--   힌트 = 막혔을 때 볼 실마리, 확인 = 맞게 풀었는지 보는 기준, 풀이 = 왜 이렇게 쓰는지
--   답은 하나가 아닙니다. 쓴 방법이 달라도 '확인' 과 결과가 같으면 맞은 것입니다.
--   결과가 다르면 앞 실습에서 데이터가 바뀐 것일 수 있습니다 → 실습 DB 초기화(교재 1장) 후 다시 실행
-- =====================================================================

-- @ex 05-Q1 고객 이름과 이메일 도메인(@ 뒤)을 출력하고, 이메일 아이디는 앞 2글자만 보이고 나머지는 * 로 가리세요 (고객 3명)
-- 힌트: `split_part(email, '@', 1)` 은 @ 앞, 2 는 뒤. `repeat('*', 개수)` 로 별을 만듭니다
-- 확인: 김민준 → example.com, mi****
-- 풀이: 가릴 글자 수 = 아이디 전체 길이 - 보여 줄 2글자.
-- 풀이: minjun 은 6글자이므로 별이 4개. 안쪽 함수부터 하나씩 SELECT 해 보면 이해하기 쉽다.
SELECT name,
       split_part(email, '@', 2) AS 도메인,
       left(email, 2) || repeat('*', length(split_part(email, '@', 1)) - 2) AS 가린아이디
FROM customers ORDER BY customer_id LIMIT 3;

-- @ex 05-Q2 상품 가격을 '1,290,000원' 형식의 문자열로 출력하세요 (노트북 분류 4)
-- 힌트: `to_char(price, 'FM9,999,999')` 뒤에 `|| '원'`
-- 확인: 2행: 1,290,000원 / 990,000원
-- 풀이: 9 는 '숫자가 있으면 표시' 라는 뜻. 가격보다 자릿수가 모자라면 ### 이 나온다.
-- 풀이: FM 을 빼면 남는 자리만큼 앞에 공백이 붙는다. to_char 의 결과는 글자라서 더하기·정렬용으로는 쓰지 않는다.
SELECT name, to_char(price, 'FM9,999,999') || '원' AS 가격
FROM products WHERE category_id = 4;

-- @ex 05-Q3 직원의 근속 연수(2026-10-23 기준, 만)를 구하고 근속 10년 이상이면 '장기근속', 아니면 '일반'으로 표시하세요
-- 힌트: `age(기준일, hire_date)` 는 '11 years 7 mons …' 같은 기간. 연도만 `EXTRACT(YEAR FROM …)`
-- 확인: 입사가 빠른 5명 중 김대표 11, 최개발 10, 이영업 10 이 장기근속, 박마케 9 는 일반
-- 풀이: 오늘 날짜로 계산하면 실행하는 날마다 답이 달라지므로 기준일을 2026-10-23 으로 고정했다.
-- 풀이: 연도만 빼면(2026 - 2016) 아직 생일이 안 지난 사람처럼 하루 모자란 경우도 10년으로 잘못 센다. age 는 이를 처리해 준다.
-- 풀이: LIMIT 5 는 결과를 짧게 보려고 붙인 것이다. 빼면 15명이 모두 나온다.
SELECT name, hire_date,
       EXTRACT(YEAR FROM age(date '2026-10-23', hire_date)) AS 근속연수,
       CASE WHEN age(date '2026-10-23', hire_date) >= interval '10 years'
            THEN '장기근속' ELSE '일반' END AS 구분
FROM employees ORDER BY hire_date LIMIT 5;

-- @ex 05-Q4 주문을 요일별(월~일)로 집계하세요. 요일은 to_char 로 이름을 출력하고 ISO 요일 번호(1=월) 순으로 정렬
-- 힌트: 번호는 `EXTRACT(ISODOW FROM order_date)`, 이름은 `to_char(order_date, 'FMDay')`
-- 확인: 7행. 월요일 16건, 주문이 가장 많은 요일은 수·토 22건, 모두 더하면 120
-- 풀이: 요일 이름으로 정렬하면 알파벳순(Friday, Monday …)이 되므로 번호로 정렬한다.
-- 풀이: GROUP BY 1, 2 의 숫자는 SELECT 의 첫 번째, 두 번째 컬럼을 뜻한다.
SELECT EXTRACT(ISODOW FROM order_date) AS 번호,
       to_char(order_date, 'FMDay') AS 요일,
       count(*) AS 주문수
FROM orders
GROUP BY 1, 2 ORDER BY 1;

-- @ex 05-Q5 전화번호가 없으면 '미등록', 생일이 없으면 '알수없음'을 표시하세요 (해당 고객만)
-- 힌트: `COALESCE(값, 대신할 값)`. 두 값의 자료형이 같아야 하므로 날짜는 `::text` 로
-- 확인: 5행. 한소율만 전화번호가 있고 생일이 '알수없음'
-- 풀이: COALESCE 는 앞에서부터 NULL 이 아닌 첫 값을 돌려준다.
-- 풀이: birth_date 를 ::text 로 바꾸지 않으면 '알수없음' 을 날짜로 읽으려다 오류가 난다.
SELECT name,
       COALESCE(phone, '미등록') AS phone,
       COALESCE(birth_date::text, '알수없음') AS birth
FROM customers
WHERE phone IS NULL OR birth_date IS NULL
ORDER BY customer_id;

-- @ex 06-Q1 고객 등급(grade)별 고객 수와 평균 나이(2026-10-23 기준, 소수 1자리)를 구하세요
-- 힌트: 나이는 `EXTRACT(YEAR FROM age(date '2026-10-23', birth_date))`, 그 값에 `avg`, 다시 `round(…, 1)`
-- 확인: BRONZE 9명 26.1, SILVER 5명 39.8, GOLD 4명 33.5, VIP 2명 40.5
-- 풀이: 생일이 NULL 인 고객은 count(*) 에는 들어가지만 avg 계산에서는 빠진다.
-- 풀이: GROUP BY 에 없는 컬럼(name 등)을 SELECT 에 쓰면 오류가 난다. 등급마다 이름이 여러 개이기 때문이다.
SELECT grade, count(*) AS 고객수,
       round(avg(EXTRACT(YEAR FROM age(date '2026-10-23', birth_date))), 1) AS 평균나이
FROM customers GROUP BY grade ORDER BY 고객수 DESC;

-- @ex 06-Q2 배송 도시(ship_city)별 주문 수가 15건 이상인 도시만, 주문 수 내림차순으로 조회하세요
-- 힌트: 그룹을 만든 뒤의 조건은 WHERE 가 아니라 `HAVING count(*) >= 15`
-- 확인: 2행: 서울 46, 대전 19
-- 풀이: WHERE 는 묶기 전에 행을, HAVING 은 묶은 뒤에 그룹을 거른다.
-- 풀이: WHERE count(*) >= 15 라고 쓰면 '집계 함수는 WHERE 에 쓸 수 없다' 는 오류가 난다.
SELECT ship_city, count(*) AS 주문수
FROM orders GROUP BY ship_city
HAVING count(*) >= 15
ORDER BY 주문수 DESC;

-- @ex 06-Q3 2025년 분기별 주문 수와 취소 건수, 취소율(%)을 한 번에 구하세요
-- 힌트: 조건에 맞는 것만 세기: `count(*) FILTER (WHERE status = 'CANCELLED')`
-- 확인: 4행. 취소율이 가장 높은 분기는 3분기 23.5%
-- 풀이: FILTER 덕분에 전체 건수와 취소 건수를 한 번에 구한다.
-- 풀이: 100.0 * 을 먼저 곱해야 소수로 계산된다. 4 / 17 은 정수 나눗셈이라 0 이 된다.
SELECT EXTRACT(QUARTER FROM order_date) AS 분기,
       count(*) AS 주문수,
       count(*) FILTER (WHERE status = 'CANCELLED') AS 취소,
       round(100.0 * count(*) FILTER (WHERE status = 'CANCELLED') / count(*), 1) AS 취소율
FROM orders
WHERE order_date >= '2025-01-01' AND order_date < '2026-01-01'
GROUP BY 1 ORDER BY 1;

-- @ex 06-Q4 리뷰 평점별 개수와 평점 5점 리뷰가 1개 이상인 상품 수를 구하세요
-- 힌트: 두 문장으로 풉니다. 상품 수는 `count(DISTINCT product_id)`
-- 확인: 5점 22개, 4점 22개 …, 5점을 받은 상품은 11개
-- 풀이: 한 상품이 5점을 여러 번 받을 수 있어서 DISTINCT 가 없으면 상품 수가 아니라 리뷰 수 22 가 나온다.
SELECT rating, count(*) AS 리뷰수 FROM reviews GROUP BY rating ORDER BY rating DESC;
SELECT count(DISTINCT product_id) AS 만점상품수 FROM reviews WHERE rating = 5;

-- @ex 07-Q1 상품명, 분류명, 상위 분류명을 함께 출력하세요 (상위 분류가 없으면 NULL, 상품 1~5)
-- 힌트: categories 를 두 번 조인합니다. 두 번째는 `parent` 같은 다른 별칭으로, `parent.category_id = c.parent_id`
-- 확인: 5행. 게이밍 노트북 X17 → 게이밍 노트북 → 노트북
-- 풀이: 같은 표라도 별칭이 다르면 다른 표처럼 쓸 수 있다.
-- 풀이: 최상위 분류는 parent_id 가 NULL 이라 JOIN 이면 사라진다. 그래서 두 번째는 LEFT JOIN.
SELECT p.name AS 상품, c.name AS 분류, parent.name AS 상위분류
FROM products p
JOIN categories c           ON c.category_id = p.category_id
LEFT JOIN categories parent ON parent.category_id = c.parent_id
WHERE p.product_id <= 5 ORDER BY p.product_id;

-- @ex 07-Q2 한 번도 팔리지 않은 상품을 LEFT JOIN 으로 찾으세요
-- 힌트: `LEFT JOIN order_items` 를 한 뒤, 짝을 못 찾은 행만 `IS NULL` 로
-- 확인: 2행: 19번 남성 정장 세트, 20번 탄산수 24입
-- 풀이: LEFT JOIN 은 짝이 없으면 오른쪽 컬럼을 NULL 로 채운다. NULL 인 행 = 한 번도 안 팔린 상품.
-- 풀이: IS NULL 검사는 원래 NULL 이 될 수 없는 컬럼(기본 키의 일부인 order_id)으로 해야 안전하다.
SELECT p.product_id, p.name
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
WHERE oi.order_id IS NULL;

-- @ex 07-Q3 부서별 직원 수와 평균 연봉을 구하되, 직원이 없는 부서도 0명으로 나오게 하세요 (부서 없는 직원 제외)
-- 힌트: departments 를 왼쪽에 두고 LEFT JOIN. `count(*)` 와 `count(e.emp_id)` 의 차이를 생각해 보세요
-- 확인: 5행: 경영지원 1, 영업 5, 마케팅 2, 개발 4, 물류 2 (모두 더하면 14)
-- 풀이: count(*) 는 짝이 없는 부서도 1로 센다. count(e.emp_id) 는 NULL 을 세지 않아 0 이 된다.
-- 풀이: 직원은 15명인데 합이 14 인 것은 부서가 없는 인턴 1명이 빠졌기 때문이다.
-- 풀이: 지금 데이터에는 직원이 0명인 부서가 없다. INSERT INTO departments (name) VALUES ('신설팀'); 을 넣고 다시 실행하면 0 이 보인다.
SELECT d.name AS 부서, count(e.emp_id) AS 직원수, round(avg(e.salary)) AS 평균연봉
FROM departments d
LEFT JOIN employees e ON e.dept_id = d.dept_id
GROUP BY d.dept_id, d.name ORDER BY d.dept_id;

-- @ex 07-Q4 자기 상사보다 입사일이 빠른 직원이 있는지 SELF JOIN 으로 확인하세요
-- 힌트: employees 를 직원(e)과 상사(m)로 두 번 씁니다: `e.manager_id = m.emp_id`
-- 확인: 0행이 정답입니다. 상사보다 먼저 입사한 직원이 없습니다
-- 풀이: 결과가 비어 있는 것도 답이다. 쿼리가 맞는지 불안하면 부등호를 > 로 바꿔 보면 행이 나온다.
-- 풀이: 대표는 상사가 없어(manager_id 가 NULL) JOIN 에서 저절로 빠진다.
SELECT e.name AS 직원, e.hire_date, m.name AS 상사, m.hire_date AS 상사입사일
FROM employees e JOIN employees m ON e.manager_id = m.emp_id
WHERE e.hire_date < m.hire_date;

-- @ex 07-Q5 도시별 매출 TOP 3 (주문의 배송 도시 기준, 취소 제외)
-- 힌트: 매출 = `sum(quantity * unit_price)`. 주문 상태는 orders 에, 수량은 order_items 에 있습니다
-- 확인: 서울 35208400, 광주 16331300, 인천 12576100
-- 풀이: 취소 제외는 묶기 전에 걸러야 하므로 WHERE 에 쓴다.
-- 풀이: products.price 가 아니라 주문 당시 가격인 unit_price 로 계산한다.
SELECT o.ship_city, sum(oi.quantity * oi.unit_price) AS 매출
FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status <> 'CANCELLED'
GROUP BY o.ship_city ORDER BY 매출 DESC LIMIT 3;
