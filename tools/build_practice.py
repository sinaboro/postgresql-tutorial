"""입문 과정 오후 실습지(beginner/practice/) PDF 빌더.

beginner/practice/day*_answers.sql (정답 + 힌트 + 확인 기준)을 실제 PostgreSQL 의 study 데이터베이스에서
학생이 푸는 순서대로 실행해 결과를 모으고,
  1) 문제지  beginner/practice/day*_problems.sql   (정답 SQL 을 뺀 문제·자료·힌트·확인)
  2) 실습지  beginner/docs/PostgreSQL_입문_오후실습.pdf  (원고 beginner/docs/practice/*.md)
를 만든다.

    python tools/build_practice.py

필요한 것은 build_beginner.py 와 같다 (PGHOST/PGPORT/PGUSER/PGPASSWORD, PSQL, D2CODING_DIR).

정답 파일 규칙 (runner 의 @ex 규칙 + 아래 세 가지 주석 줄)
    -- @ex P2-01 문제 문장 [error]
    -- 자료: ...     문제를 풀 때 필요한 데이터·주어진 SQL (문제지와 실습지에 그대로 실림)
    -- 힌트: ...     막혔을 때 볼 실마리
    -- 확인: ...     맞게 풀었는지 스스로 확인하는 기준 (실행해서 맞춰 본 값)
    그 아래가 정답 SQL. 세 가지 주석 줄은 정답 화면에서는 빼고 보여 준다.

원고 지시어 (build_guide / build_beginner 의 지시어에 더해)
    @@pq P2-01 P2-02     문제 카드 (문제 + 자료 + 힌트 + 확인)
    @@pa P2-01 P2-02     정답 SQL + 실행 결과
"""
import copy
import os
import sys
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import build_beginner as bb               # noqa: E402  (study DB 준비, @@file 지시어, 표지 틀)
import runner                             # noqa: E402

bg = bb.bg
from reportlab.lib import colors          # noqa: E402
from reportlab.lib.units import mm        # noqa: E402
from reportlab.platypus import CondPageBreak, KeepTogether, Paragraph, Spacer, Table, TableStyle  # noqa: E402

BASE = bb.BASE
PRACTICE = BASE / "practice"
OUT = BASE / "docs" / "PostgreSQL_입문_오후실습.pdf"
bg.TITLE = "PostgreSQL 입문 - 오후 실습지"     # 쪽 머리글
GREEN = colors.HexColor("#3c8d2f")
N_PROBLEMS = 0                            # main() 에서 실제 문제 수로 채운다
TAGS = ("-- 자료:", "-- 힌트:", "-- 확인:")


def split_tags(block):
    """블록의 SQL 에서 자료·힌트·확인 줄을 떼어 낸다."""
    tags = {t: [] for t in TAGS}
    body = []
    for line in block.sql.split("\n"):
        if line.startswith("-- -----"):          # 다음 장 구분선 (정답 화면에는 넣지 않음)
            continue
        for t in TAGS:
            if line.startswith(t):
                tags[t].append(line[len(t):].strip() if t != "-- 자료:" else line[len(t) + 1:])
                break
        else:
            body.append(line)
    return tags, "\n".join(body).strip("\n")


# ---------------------------------------------------------------- 실행
class PracticeBuilder(bb.BeginnerBuilder):
    def load_examples(self):
        # 2일차: 빈 study 에서 시작
        bb.fresh_db()
        self.run_and_keep(PRACTICE / "day2_answers.sql", sol=True)
        after2 = bb.sh("SELECT * FROM movies ORDER BY movie_id")
        # movies_reset.sql 이 정말 "2일차를 마친 상태" 를 만드는지 확인
        bb.run_file(PRACTICE / "movies_reset.sql")
        if bb.sh("SELECT * FROM movies ORDER BY movie_id") != after2:
            raise SystemExit("movies_reset.sql 의 결과가 2일차를 마친 상태와 다릅니다")
        print("  확인: movies_reset.sql == 2일차 끝 상태", flush=True)
        # 3일차: movies_reset.sql 상태에서
        self.run_and_keep(PRACTICE / "day3_answers.sql", sol=True)
        # 4일차: movies_reset.sql + 게시판 서버가 처음 실행된 상태(schema.sql)에서
        bb.run_file(PRACTICE / "movies_reset.sql")
        bb.sh("DROP TABLE IF EXISTS comments")
        bb.sh("DROP TABLE IF EXISTS posts")
        bb.run_file(BASE / "board" / "schema.sql")
        self.run_and_keep(PRACTICE / "day4_answers.sql", sol=True)
        for b in self.blocks.values():
            if b.id.startswith("P") and not split_tags(b)[0]["-- 확인:"]:
                raise SystemExit(f"{b.id}: '-- 확인:' 줄이 없습니다")

    def parse(self, text):
        flow, buf = [], []
        for line in text.split("\n"):
            s = line.strip()
            if s.startswith("@@pq ") or s.startswith("@@pa "):
                flow += super().parse("\n".join(buf))
                buf = []
                for bid in s.split()[1:]:
                    flow += (problem_card if s.startswith("@@pq") else answer_flow)(self.blocks[bid])
            else:
                buf.append(line)
        return flow + super().parse("\n".join(buf))


def problem_card(block):
    tags, _ = split_tags(block)
    title = block.title.replace(" [error]", "")
    mark = " <font color='#ffd6d6'>[일부러 오류]</font>" if block.expect_error else ""
    head = Table([[Paragraph(f"문제 {block.id}&nbsp;&nbsp;∙&nbsp;&nbsp;{bg.inline(title)}{mark}", bg.S["extitle"])]],
                 colWidths=[bg.TEXT_W])
    head.setStyle(TableStyle([("BACKGROUND", (0, 0), (-1, -1), GREEN),
                              ("LEFTPADDING", (0, 0), (-1, -1), 8),
                              ("TOPPADDING", (0, 0), (-1, -1), 3),
                              ("BOTTOMPADDING", (0, 0), (-1, -1), 4)]))
    parts = [head]
    if tags["-- 자료:"]:
        parts.append(bg.code_table("\n".join(tags["-- 자료:"]), bg.CODE_BG, GREEN, label="자료"))
    rows = [[Paragraph("<b>힌트</b>", bg.S["cell"]), Paragraph(bg.inline(" / ".join(tags["-- 힌트:"])), bg.S["cell"])],
            [Paragraph("<b>확인</b>", bg.S["cell"]), Paragraph(bg.inline(" / ".join(tags["-- 확인:"])), bg.S["cell"])]]
    t = Table(rows, colWidths=[12 * mm, bg.TEXT_W - 12 * mm])
    t.setStyle(TableStyle([("BACKGROUND", (0, 0), (0, -1), colors.HexColor("#f0f7ee")),
                           ("BACKGROUND", (1, 0), (1, 0), colors.HexColor("#fafafa")),
                           ("BACKGROUND", (1, 1), (1, 1), colors.HexColor("#fffbea")),
                           ("GRID", (0, 0), (-1, -1), 0.4, colors.HexColor("#c8dcc2")),
                           ("VALIGN", (0, 0), (-1, -1), "TOP"),
                           ("TOPPADDING", (0, 0), (-1, -1), 2.5),
                           ("BOTTOMPADDING", (0, 0), (-1, -1), 3.5)]))
    parts.append(t)
    return [CondPageBreak(30 * mm), KeepTogether(parts), Spacer(1, 7)]


def answer_flow(block):
    tags, body = split_tags(block)
    b = copy.copy(block)
    b.sql = body
    b.title = block.title.replace(" [error]", "")
    return bg.example_flow(b, kind="정답")


# ---------------------------------------------------------------- 문제지
def make_problem_sheets():
    """정답 파일에서 정답 SQL 만 빼고 문제·자료·힌트·확인과 장 구분선을 남겨 문제지를 만든다."""
    for src in sorted(PRACTICE.glob("day*_answers.sql")):
        prelude, blocks = runner.parse(src)
        dst = PRACTICE / src.name.replace("_answers", "_problems")
        out = []
        for l in prelude.split("\n"):
            if " 정답 : " in l:                     # 첫 줄: '... 정답 : ...  문제지: ...' → '... 문제 : ...  정답: ...'
                l = l.replace(" 정답 : ", " 문제 : ").replace(f"문제지: practice/{dst.name}", f"정답: practice/{src.name}")
            out.append(l)
            if l.startswith("-- 각 문제의"):
                out.append("-- 문제 아래 빈 줄에 SQL 을 작성하고 실행해 보세요. 다 풀었으면 정답 파일과 비교해 보세요.")
        for b in blocks:
            tags, _ = split_tags(b)
            title = b.title.replace(" [error]", "  (일부러 오류를 내 보는 문제)")
            out.append(f"-- [{b.id}] {title}")
            out += [f"-- 자료: {l}" for l in tags["-- 자료:"]]
            out += [f"-- 힌트: {l}" for l in tags["-- 힌트:"]]
            out += [f"-- 확인: {l}" for l in tags["-- 확인:"]]
            out += ["", "", ""]
            out += [l + "\n" for l in b.sql.split("\n") if l.startswith("-- -----")]   # 다음 장 구분선
        dst.write_text("\n".join(out).rstrip() + "\n", encoding="utf-8")
        print(f"  문제지: {dst.relative_to(runner.ROOT)} ({len(blocks)}문제)")


# ---------------------------------------------------------------- 문서
class PracticeDoc(bb.BeginnerDoc):
    def __init__(self, path):
        super().__init__(path)
        self.subject = "PostgreSQL 입문 - 오후 실습지 (Docker 미션, SQL 실습, 게시판 도전 과제)"

    def cover(self, c, doc):
        M, W, H = bg.MARGIN, bg.PAGE_W, bg.PAGE_H
        c.saveState()
        c.setFillColor(bg.NAVY)
        c.rect(0, H * 0.42, W, H * 0.58, fill=1, stroke=0)
        c.setFillColor(colors.HexColor("#f0a500"))
        c.rect(0, H * 0.42 - 6, W, 6, fill=1, stroke=0)
        c.setFillColor(GREEN)
        c.roundRect(M + 4, H - 70 * mm, 46 * mm, 9 * mm, 3, fill=1, stroke=0)
        c.setFillColor(colors.white)
        c.setFont("BodyB", 11)
        c.drawCentredString(M + 4 + 23 * mm, H - 70 * mm + 3 * mm, "입문 과정 · 오후 실습")
        c.setFont("BodyB", 34)
        c.drawString(M + 4, H - 95 * mm, "PostgreSQL 입문")
        c.setFont("BodyB", 24)
        c.drawString(M + 4, H - 110 * mm, "오후 실습지 - 4일 동안 혼자 풀어 보기")
        c.setFont("Body", 12)
        c.setFillColor(colors.HexColor("#d6e2f0"))
        c.drawString(M + 4, H - 124 * mm,
                     f"Docker 미션 · SQL 실습 문제 {N_PROBLEMS}개 · 게시판 도전 과제 완성본 · 정답과 실행 결과")
        c.setFillColor(bg.NAVY)
        c.setFont("BodyB", 15)
        c.drawString(M + 4, 70 * mm, f"강사  {bg.INSTRUCTOR}")
        c.setFont("Body", 10.5)
        c.setFillColor(colors.HexColor("#374151"))
        c.drawString(M + 4, 60 * mm, f"작성일  {date.today():%Y.%m.%d}")
        c.drawString(M + 4, 52 * mm, "실습 환경  Docker Desktop · PostgreSQL 18 · DBeaver Community · FastAPI")
        c.drawString(M + 4, 44 * mm, f"예제 저장소  https://{bg.REPO}  (beginner/practice 폴더)")
        c.setFont("Body", 8.5)
        c.setFillColor(bg.GREY)
        c.drawString(M + 4, 28 * mm,
                     "이 실습지의 '확인' 기준과 정답의 '실행 결과'는 PostgreSQL 18 에서 실제로 실행해 맞춘 것입니다.")
        c.restoreState()


def main():
    b = PracticeBuilder()
    print("실습 정답 실행 중 ...")
    b.load_examples()
    make_problem_sheets()
    global N_PROBLEMS
    N_PROBLEMS = sum(1 for k in b.blocks if k.startswith("P"))
    print(f"  SQL 실습 문제 {N_PROBLEMS}개")
    story = [bg.NextPageTemplate("cover"), bg.Spacer(1, 1)]
    for md in sorted((BASE / "docs" / "practice").glob("*.md")):
        print("  원고:", md.name, flush=True)
        story += b.parse(md.read_text(encoding="utf-8"))
    doc = PracticeDoc(OUT)
    doc.multiBuild(bb.fix_orphans(story))
    print("완료:", OUT)


if __name__ == "__main__":
    main()
