# Puts the errors and the measured speed on the page of the build, where everyone can read them without signing in
import glob, re

def show(kind, title, lines):
    text = "\n".join(lines)
    for i in range(0, min(len(text), 24000), 3400):
        part = text[i:i + 3400].replace("%", "%25").replace("\r", "").replace("\n", "%0A")
        print(f"::{kind} title={title} {i // 3400 + 1}::{part}")

problems, seen, facts = [], set(), []
for name in sorted(glob.glob("out/*.txt")):
    for line in open(name, errors="replace"):
        line = line.strip().replace("/Users/runner/work/try-app/try-app/", "")
        if re.match(r"\d{4}-\d\d-\d\d \d\d:\d\d", line): continue  # what iOS itself writes down
        if re.search(r"error:|: error|Assertion Failure|Fatal error|crashed", line) and line not in seen:
            seen.add(line); problems.append(line[:900])
        elif line.startswith("speed: "):
            facts.append(line)
if problems: show("error", "Build problems", problems[:80])
if facts: show("notice", "Speed", facts)
