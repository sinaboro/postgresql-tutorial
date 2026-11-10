"""입문 과정(beginner/) 교안 PDF 빌더.

beginner/docs/guide/*.md 원고를 읽고, @@ex 가 가리키는 예제(beginner/sql, beginner/solutions)를
실제 PostgreSQL 의 study 데이터베이스에서 실행해 결과를 넣어
beginner/docs/PostgreSQL_입문교안.pdf 를 만든다. 문제지(beginner/exercises/)도 함께 만든다.

    python tools/build_beginner.py

본 과정 빌더(build_guide.py)의 글꼴·스타일·원고 문법을 그대로 쓰고 다음만 다르다.
  - 데이터베이스: shop 대신 빈 study 를 만들어 장 순서대로 실행 (학생이 실습하는 순서와 같음)
  - 원고 지시어 추가: @@file 경로 [시작-끝]   소스 파일(또는 일부 줄)을 코드 상자로 보여 줌
  - 그림: 표의 구조, Docker 개념, 실습 환경 구성도를 matplotlib 으로 그림

필요한 것은 build_guide.py 와 같다 (PGHOST/PGPORT/PGUSER, PSQL, D2CODING_DIR,
pip install reportlab matplotlib psycopg[binary] pandas). SHOP_LOCALE/SHOP_ICU 를 주면
study DB 를 그 로케일로 만든다 (예: SHOP_LOCALE=Korean_Korea.949 SHOP_ICU=ko-KR).
"""
import os
import re
import sys
from datetime import date
from pathlib import Path

os.environ["SHOP_DB"] = "study"           # runner 가 import 될 때 기본 DB 이름으로 쓴다
sys.path.insert(0, str(Path(__file__).parent))

import build_guide as bg                  # noqa: E402  (글꼴 등록, 스타일, 원고 파서)
import runner                             # noqa: E402
from reportlab.lib import colors          # noqa: E402
from reportlab.lib.units import mm        # noqa: E402

ROOT = runner.ROOT
BASE = ROOT / "beginner"
OUT = BASE / "docs" / "PostgreSQL_입문교안.pdf"
IMG = BASE / "docs" / "images"
DB = "study"

bg.TITLE = "PostgreSQL 입문 - Docker 와 CRUD"
# 상자 제목은 ReportLab 마크업으로 들어가므로 & 를 &amp; 로 (그대로 두면 "Q&A;" 로 찍힘)
bg.BOX["QA"] = ("Q&amp;A",) + bg.BOX["QA"][1:]


# ---------------------------------------------------------------- DB 준비
def sh(sql, db=DB):
    out = runner.psql(["-q", "-v", "ON_ERROR_STOP=1", "-c", sql], db=db)
    if "ERROR" in out:
        raise RuntimeError(out)
    return out


def run_file(path):
    out = runner.psql(["-q", "-v", "ON_ERROR_STOP=1", "-f", str(path)])
    if "ERROR" in out:
        raise RuntimeError(f"{path}\n{out}")


def fresh_db():
    """study 를 지우고 빈 DB 로 다시 만든다 (Docker 에서 처음 시작한 상태)."""
    sh(f"DROP DATABASE IF EXISTS {DB} WITH (FORCE)", db="postgres")
    create = f"CREATE DATABASE {DB} TEMPLATE template0 ENCODING 'UTF8'"
    if os.environ.get("SHOP_LOCALE"):
        create += f" LOCALE '{os.environ['SHOP_LOCALE']}'"
        if os.environ.get("SHOP_ICU"):
            create += f" LOCALE_PROVIDER icu ICU_LOCALE '{os.environ['SHOP_ICU']}'"
    sh(create, db="postgres")
    sh(f"ALTER DATABASE {DB} SET timezone = 'Asia/Seoul'", db="postgres")


def books_snapshot():
    return sh("SELECT * FROM books ORDER BY book_id")


def reset_books():
    run_file(BASE / "sql" / "00_reset.sql")


# ---------------------------------------------------------------- 그림
def make_figures():
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from matplotlib.patches import FancyBboxPatch, FancyArrowPatch
    plt.rcParams["font.family"] = "Malgun Gothic"
    IMG.mkdir(parents=True, exist_ok=True)
    NAVY, BLUE, ORANGE, GREY = "#1f3a5f", "#336791", "#e8890c", "#6b7280"

    def box(ax, x, y, w, h, text, fc="white", ec=NAVY, color="#1f2933", size=11, bold=False, lw=1.5):
        ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.02,rounding_size=0.12",
                                    fc=fc, ec=ec, lw=lw, zorder=2))
        ax.text(x + w / 2, y + h / 2, text, ha="center", va="center", fontsize=size, color=color,
                fontweight="bold" if bold else "normal", zorder=3, linespacing=1.4)

    def arrow(ax, a, b, text=None, color=ORANGE, both=False, dy=0.12, size=9.5):
        ax.add_patch(FancyArrowPatch(a, b, arrowstyle="<|-|>" if both else "-|>", mutation_scale=14,
                                     color=color, lw=1.8, zorder=1))
        if text:
            ax.text((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 + dy, text, ha="center", va="bottom",
                    fontsize=size, color="#8a5a00")

    # 1) 테이블의 구조 --------------------------------------------------
    fig, ax = plt.subplots(figsize=(10, 4.1))
    ax.set_xlim(0, 10)
    ax.set_ylim(0, 4.1)
    ax.axis("off")
    cols = ["book_id", "title", "author", "price"]
    widths = [1.3, 3.2, 1.5, 1.3]
    rows = [["1", "처음 만나는 데이터베이스", "김하늘", "28000"],
            ["2", "파이썬 첫걸음", "이준호", "25000"],
            ["3", "웹 개발 입문", "박서연", "32000"]]
    x0, y0, rh = 1.2, 2.95, 0.48
    xs = [x0]
    for w in widths:
        xs.append(xs[-1] + w)
    for i, c in enumerate(cols):
        box(ax, xs[i], y0, widths[i], rh, c, fc=NAVY, ec=NAVY, color="white", bold=True, lw=1)
    for r, row in enumerate(rows):
        for i, v in enumerate(row):
            fc = "#fff4e5" if r == 1 else ("#eef3f8" if i == 0 else "white")
            box(ax, xs[i], y0 - rh * (r + 1), widths[i], rh, v, fc=fc, ec="#c9d3df", lw=1, size=10.5)
    ax.text(x0 + sum(widths) / 2, y0 + rh + 0.2, "테이블 books", ha="center", fontsize=12.5,
            fontweight="bold", color=NAVY)
    # 행 표시
    yr = y0 - rh * 2 + rh / 2
    arrow(ax, (x0 + sum(widths) + 0.15, yr), (x0 + sum(widths) + 0.85, yr))
    ax.text(x0 + sum(widths) + 0.95, yr, "행 (row, 레코드)\n= 책 한 권의 정보", va="center", fontsize=10.5)
    # 열 표시
    xc = xs[1] + widths[1] / 2
    ax.add_patch(FancyBboxPatch((xs[1] + 0.05, y0 - rh * 3 - 0.02), widths[1] - 0.1, rh * 4 + 0.04,
                                boxstyle="round,pad=0.02", fc="none", ec=ORANGE, lw=2, ls="--", zorder=4))
    ax.text(xc, y0 - rh * 3 - 0.35, "열 (column, 컬럼) = 같은 종류의 값", ha="center", fontsize=10.5)
    # PK 표시
    ax.annotate("기본 키 (PK)\n행을 구별하는 번호\n중복·빈 값 불가", xy=(x0 + 0.3, y0 - rh * 2.5),
                xytext=(0.05, 0.75), fontsize=10, color="#b5245e",
                arrowprops=dict(arrowstyle="-|>", color="#b5245e", lw=1.4))
    fig.savefig(IMG / "fig_table.png", dpi=170, bbox_inches="tight")
    plt.close(fig)

    # 2) Docker 개념 ----------------------------------------------------
    fig, ax = plt.subplots(figsize=(10, 3.6))
    ax.set_xlim(0, 10)
    ax.set_ylim(0, 3.6)
    ax.axis("off")
    box(ax, 0.1, 1.6, 2.0, 1.2, "Docker Hub\n(이미지 저장소)", fc="#eef3f8", size=10.5)
    box(ax, 3.0, 1.6, 2.0, 1.2, "이미지\npostgres:18", fc="#e8f4fd", ec=BLUE, size=11, bold=True)
    box(ax, 6.0, 1.6, 2.0, 1.2, "컨테이너\npg-study\n(실행 중인 DB 서버)", fc="#fff4e5", ec=ORANGE, size=10.5, bold=True)
    box(ax, 6.0, 0.05, 2.0, 0.85, "볼륨 pgdata\n(데이터 저장)", fc="#f0f7ee", ec="#3c8d2f", size=10)
    box(ax, 8.6, 1.75, 1.35, 0.9, "PC 포트\n5432", fc="white", ec=GREY, size=10)
    arrow(ax, (2.1, 2.2), (3.0, 2.2), "pull\n(내려받기)", dy=0.2)
    arrow(ax, (5.0, 2.2), (6.0, 2.2), "run\n(실행)", dy=0.2)
    arrow(ax, (7.0, 1.6), (7.0, 0.9), both=True, color="#3c8d2f")
    ax.text(7.2, 1.25, "컨테이너를 지워도\n데이터는 볼륨에 남음", fontsize=9, color="#3c6d2f", va="center")
    arrow(ax, (8.0, 2.2), (8.6, 2.2), both=True, color=GREY)
    ax.text(0.1, 3.3, "이미지 = 설치가 끝난 프로그램의 틀(붕어빵 틀)   컨테이너 = 틀로 찍어 낸 실행 중인 프로그램(붕어빵)",
            fontsize=10, color="#374151", ha="left")
    ax.text(3.0, 1.25, "한 이미지로 컨테이너를\n여러 개 만들 수 있다", fontsize=9, color=GREY, ha="left", va="center")
    fig.savefig(IMG / "fig_docker.png", dpi=170, bbox_inches="tight")
    plt.close(fig)

    # 3) 실습 환경 구성도 -----------------------------------------------
    fig, ax = plt.subplots(figsize=(10, 4.6))
    ax.set_xlim(0, 10)
    ax.set_ylim(0, 4.6)
    ax.axis("off")
    ax.add_patch(FancyBboxPatch((0.05, 0.05), 9.9, 4.45, boxstyle="round,pad=0.02", fc="#fafafa",
                                ec=GREY, lw=1.2, ls="--"))
    ax.text(0.25, 4.22, "내 PC", fontsize=12, fontweight="bold", color=GREY)
    ax.add_patch(FancyBboxPatch((4.3, 0.3), 5.45, 3.75, boxstyle="round,pad=0.02", fc="#eef6fc",
                                ec=BLUE, lw=1.5))
    ax.text(4.5, 3.75, "Docker Desktop  (docker compose 로 함께 실행)", fontsize=10.5, color=BLUE, fontweight="bold")
    box(ax, 0.4, 2.55, 2.3, 1.05, "DBeaver\n(SQL 실행 도구)", fc="white", size=10.5, bold=True)
    box(ax, 0.4, 0.75, 2.3, 1.05, "웹 브라우저\n(게시판 화면)", fc="white", size=10.5, bold=True)
    box(ax, 7.2, 2.4, 2.3, 1.15, "db 서비스\n컨테이너 pg-study\nPostgreSQL 18", fc="#fff4e5", ec=ORANGE, size=10, bold=True)
    box(ax, 4.7, 0.6, 2.3, 1.15, "board 서비스\n컨테이너 board-web\nFastAPI 게시판", fc="#f0f7ee", ec="#3c8d2f", size=10, bold=True)
    arrow(ax, (2.7, 3.1), (7.2, 3.0), "localhost:5432  (SQL)", dy=0.06)
    arrow(ax, (2.7, 1.25), (4.7, 1.2), "localhost:8000  (HTTP)", dy=0.06)
    arrow(ax, (7.0, 1.4), (7.9, 2.4), color="#3c8d2f")
    ax.text(7.55, 1.55, "db:5432\n(SQL)", fontsize=9.5, color="#3c6d2f")
    ax.text(4.75, 0.38, "1~8장: db 만 사용   9장: board 추가", fontsize=9, color=GREY)
    fig.savefig(IMG / "fig_architecture.png", dpi=170, bbox_inches="tight")
    plt.close(fig)


# ---------------------------------------------------------------- 예제 실행
class BeginnerBuilder(bg.Builder):
    def run_and_keep(self, path, sol=False):
        print("  실행:", path.relative_to(ROOT), flush=True)
        for b in runner.run(path, reset=False):
            self.blocks[b.id] = b
            if sol:
                self.sol_order.append(b.id)
        bad = runner.problems(self.blocks.values())
        if bad:
            for b in bad:
                print(f"--- [{b.id}] {b.title}\n{b.output}")
            raise SystemExit(f"예상하지 못한 오류: {[b.id for b in bad]}")

    def load_examples(self):
        sql = BASE / "sql"
        sol = BASE / "solutions"
        # 3~5장: 빈 DB 에서 학생이 하는 순서 그대로 이어서 실행
        fresh_db()
        for f in ("03_first_sql.sql", "04_create_table.sql", "05_insert.sql"):
            self.run_and_keep(sql / f)
        after5 = books_snapshot()
        self.run_and_keep(sol / "04_05_solutions.sql", sol=True)
        # 00_reset.sql 이 정말 "5장을 마친 상태" 를 만드는지 확인
        fresh_db()
        reset_books()
        if books_snapshot() != after5:
            raise SystemExit("00_reset.sql 의 결과가 5장을 마친 상태와 다릅니다")
        print("  확인: 00_reset.sql == 5장 끝 상태", flush=True)
        # 6, 7장과 정답: 각각 00_reset.sql 상태에서
        self.run_and_keep(sql / "06_select.sql")
        reset_books()
        self.run_and_keep(sql / "07_update_delete.sql")
        reset_books()
        self.run_and_keep(sol / "06_07_solutions.sql", sol=True)
        # 8장: 00_reset.sql → 08 / 정답은 08 을 모두 실행한 뒤
        reset_books()
        self.run_and_keep(sql / "08_relation.sql")
        reset_books()
        runner.run(sql / "08_relation.sql", reset=False)   # 결과는 버림 ([error] 예제가 있어 run_file 불가)
        self.run_and_keep(sol / "08_solutions.sql", sol=True)
        # 9장: 게시판 서버가 처음 실행된 상태 (schema.sql) 에서
        sh("DROP TABLE IF EXISTS posts")
        run_file(BASE / "board" / "schema.sql")
        self.run_and_keep(sql / "09_board.sql")

    def parse(self, text):
        """@@file 지시어를 처리하고 나머지는 본 과정 파서에 맡긴다."""
        flow, buf = [], []
        for line in text.split("\n"):
            if line.startswith("@@file "):
                flow += super().parse("\n".join(buf))
                buf = []
                _, rel, *rng = line.split()
                src = (ROOT / rel).read_text(encoding="utf-8").rstrip().split("\n")
                label = rel.replace("beginner/", "")
                if rng:
                    a, b = map(int, rng[0].split("-"))
                    src = src[a - 1:b]
                    label += f"  ({a}~{b}줄)"
                blk = runner.Block("파일", label, "\n".join(src))   # 제목 띠: "파일 ∙ 경로"
                flow += bg.example_flow(blk, with_output=False, kind="")
            else:
                buf.append(line)
        return flow + super().parse("\n".join(buf))


def fix_orphans(story):
    """제목(h2/h3) 바로 뒤에 코드 상자가 오면, 상자의 '남은 공간 확인'을 제목 앞으로 옮겨
    제목만 페이지 끝에 홀로 남지 않게 한다."""
    out = list(story)
    for i in range(len(out) - 1):
        a, b = out[i], out[i + 1]
        if (isinstance(a, bg.Paragraph) and a.style.name in ("h2", "h3")
                and isinstance(b, bg.CondPageBreak)):
            out[i], out[i + 1] = b, a
    return out


def make_exercises():
    """solutions/*.sql 에서 문제 문장만 뽑아 exercises/*.sql 문제지를 만든다."""
    for src in sorted((BASE / "solutions").glob("*_solutions.sql")):
        prelude, blocks = runner.parse(src)
        head = [l for l in prelude.split("\n") if l.startswith("--   ")]   # 풀기 전 준비 안내
        chapters = sorted({b.id.split("-")[0] for b in blocks})
        rng = chapters[0] + "장" + (f" ~ {chapters[-1]}장" if len(chapters) > 1 else "")
        out = ["-- =====================================================================",
               f"-- 실습 문제 : {rng}   (정답: solutions/{src.name})",
               *head,
               "--   각 문제 아래에 SQL 을 작성하고 실행해 보세요.",
               "-- =====================================================================", ""]
        for b in blocks:
            out += [f"-- [{b.id}] {b.title.replace(' [error]', '')}", "", "", ""]
        dst = BASE / "exercises" / src.name.replace("_solutions", "_exercises")
        dst.parent.mkdir(exist_ok=True)
        dst.write_text("\n".join(out), encoding="utf-8")
        print(f"  문제지: {dst.relative_to(ROOT)} ({len(blocks)}문제)")


# ---------------------------------------------------------------- 문서
class BeginnerDoc(bg.GuideDoc):
    def __init__(self, path):
        super().__init__(path)
        self.subject = "PostgreSQL 입문 - Docker, 데이터베이스 개념, CRUD, FastAPI 게시판"

    def cover(self, c, doc):
        M, W, H = bg.MARGIN, bg.PAGE_W, bg.PAGE_H
        c.saveState()
        c.setFillColor(bg.NAVY)
        c.rect(0, H * 0.42, W, H * 0.58, fill=1, stroke=0)
        c.setFillColor(colors.HexColor("#f0a500"))
        c.rect(0, H * 0.42 - 6, W, 6, fill=1, stroke=0)
        c.roundRect(M + 4, H - 70 * mm, 46 * mm, 9 * mm, 3, fill=1, stroke=0)
        c.setFillColor(colors.white)
        c.setFont("BodyB", 11)
        c.drawCentredString(M + 4 + 23 * mm, H - 70 * mm + 3 * mm, "입문 과정 · 12시간")
        c.setFont("BodyB", 34)
        c.drawString(M + 4, H - 95 * mm, "PostgreSQL 입문")
        c.setFont("BodyB", 24)
        c.drawString(M + 4, H - 110 * mm, "Docker 로 시작하는 데이터베이스와 CRUD")
        c.setFont("Body", 12)
        c.setFillColor(colors.HexColor("#d6e2f0"))
        c.drawString(M + 4, H - 124 * mm,
                     "Docker 설치 · 데이터베이스 개념 · INSERT / SELECT / UPDATE / DELETE · FastAPI 게시판")
        c.setFillColor(bg.NAVY)
        c.setFont("BodyB", 15)
        c.drawString(M + 4, 70 * mm, f"강사  {bg.INSTRUCTOR}")
        c.setFont("Body", 10.5)
        c.setFillColor(colors.HexColor("#374151"))
        c.drawString(M + 4, 60 * mm, f"작성일  {date.today():%Y.%m.%d}")
        c.drawString(M + 4, 52 * mm, "실습 환경  Docker Desktop · PostgreSQL 18 · DBeaver Community · FastAPI")
        c.drawString(M + 4, 44 * mm, f"예제 저장소  https://{bg.REPO}  (beginner 폴더)")
        c.setFont("Body", 8.5)
        c.setFillColor(bg.GREY)
        c.drawString(M + 4, 28 * mm,
                     "이 교재의 모든 '실행 결과'는 저장소의 예제 SQL 을 PostgreSQL 18 에서 실제로 실행해 넣은 것입니다.")
        c.restoreState()


def main():
    make_figures()
    b = BeginnerBuilder()
    print("예제 실행 중 ...")
    b.load_examples()
    make_exercises()
    story = [bg.NextPageTemplate("cover"), bg.Spacer(1, 1)]
    for md in sorted((BASE / "docs" / "guide").glob("*.md")):
        print("  원고:", md.name, flush=True)
        story += b.parse(md.read_text(encoding="utf-8"))
    doc = BeginnerDoc(OUT)
    doc.multiBuild(fix_orphans(story))
    print("완료:", OUT)


if __name__ == "__main__":
    main()
