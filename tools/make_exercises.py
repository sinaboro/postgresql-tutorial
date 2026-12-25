"""정답 파일에서 문제·힌트·확인만 뽑아 수강생용 문제지를 만든다. (정답 SQL 과 풀이는 빠진다)

    python tools/make_exercises.py

    solutions/*_solutions.sql  →  exercises/*_exercises.sql
    python/ex_answers.py       →  python/ex_problems.py   ([정답 시작] ~ [정답 끝] 사이를 비운다)
"""
import re

import runner


def py_questions():
    """python/ex_answers.py 의 '# @ex 19-Q1 제목' 블록을 Block 목록으로 읽는다."""
    blocks = []
    for line in (runner.ROOT / "python" / "ex_answers.py").read_text(encoding="utf-8").splitlines():
        m = re.match(r"# @ex (\S+) (.*)", line)
        if m:
            blocks.append(runner.Block(m.group(1), m.group(2), ""))
        elif blocks:
            blocks[-1].sql += line + "\n"
    return blocks


def make_sql():
    total = 0
    for src in sorted((runner.ROOT / "solutions").glob("*_solutions.sql")):
        _, blocks = runner.parse(src)
        chapters = sorted({b.id.split("-")[0] for b in blocks})
        span = f"{chapters[0]}장" + (f" ~ {chapters[-1]}장" if len(chapters) > 1 else "")
        out = [
            "-- =====================================================================",
            f"-- 실습 문제 : {span}   (정답과 풀이: solutions/{src.name})",
            "--   1) 힌트를 보기 전에 먼저 5분쯤 스스로 써 봅니다.",
            "--   2) 각 문제 아래 빈 곳에 SQL 을 쓰고, 그 부분만 선택해 Alt+X 로 실행합니다.",
            "--   3) 결과가 '확인' 과 같으면 맞은 것입니다. 쓰는 방법은 달라도 됩니다.",
            "--   4) 결과가 다르면 앞 실습에서 데이터가 바뀌었는지 의심하고 실습 DB 를 초기화합니다(교재 1장).",
            "-- =====================================================================",
        ]
        cur = None
        for b in blocks:
            tags, _ = runner.split_tags(b.sql)
            if not (tags["힌트"] and tags["확인"] and tags["풀이"]):
                raise SystemExit(f"{src.name} {b.id}: 힌트·확인·풀이 가운데 빠진 줄이 있습니다")
            ch = b.id.split("-")[0]
            if ch != cur:
                cur = ch
                out += ["", f"-- ------------------------------------------------------------ {ch}장"]
            out += ["", f"-- [{b.id}] {b.title}"]
            out += [f"-- 힌트: {t}" for t in tags["힌트"]] + [f"-- 확인: {t}" for t in tags["확인"]]
            out += ["", "", ""]
        dst = runner.ROOT / "exercises" / src.name.replace("_solutions", "_exercises")
        dst.write_text("\n".join(out).rstrip() + "\n", encoding="utf-8", newline="\n")
        print(f"{dst.relative_to(runner.ROOT)}: {len(blocks)} 문제")
        total += len(blocks)
    return total


def make_py():
    src = (runner.ROOT / "python" / "ex_answers.py").read_text(encoding="utf-8")
    text, n = re.subn(r"    # \[정답 시작\]\n.*?    # \[정답 끝\]\n",
                      "    # TODO: 여기에 코드를 쓰고, 아래 return None 을 지우거나 고치세요\n    return None\n", src, flags=re.S)
    text = re.sub(r"# 풀이:.*\n", "", text)
    text = text.replace("19장 실습 문제 정답", "19장 실습 문제").replace("python ex_answers.py", "python ex_problems.py")
    (runner.ROOT / "python" / "ex_problems.py").write_text(text, encoding="utf-8", newline="\n")
    print(f"python/ex_problems.py: {n} 문제")
    return n


if __name__ == "__main__":
    print("모두", make_sql() + make_py(), "문제")
