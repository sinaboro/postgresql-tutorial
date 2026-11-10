# =====================================================================
# 게시판 서버 이미지 만들기
#   docker compose up -d --build 를 하면 이 파일의 순서대로 이미지를 만든다.
# =====================================================================

# 1) 파이썬 3.12 가 설치된 가벼운 리눅스 이미지에서 시작
FROM python:3.12-slim

# 2) 컨테이너 안의 작업 폴더
WORKDIR /code

# 3) 필요한 패키지 설치 (requirements.txt 가 바뀔 때만 다시 설치된다)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 4) 소스 코드 복사 (수업 중에는 docker-compose.yml 의 volumes 가 PC 폴더를 연결해 덮어쓴다)
COPY . .

# 5) 서버 실행 - 0.0.0.0: 컨테이너 밖(PC 브라우저)에서도 접속 허용, --reload: 코드 고치면 자동 재시작
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]
