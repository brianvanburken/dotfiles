import re
import sys

TIMESTAMP = re.compile(r"^\d{2}:\d{2}:\d{2},\d{3} --> \d{2}:\d{2}:\d{2},\d{3}\s*$")
USAGE = """usage:
  srt_lines.py trim <srt>
  srt_lines.py extract <srt>
  srt_lines.py apply <srt> <source.txt> <target.txt> <output.srt>"""


def is_text_line(lines, index):
    line = lines[index]
    if not line.strip() or TIMESTAMP.match(line):
        return False
    next_is_timestamp = index + 1 < len(lines) and TIMESTAMP.match(lines[index + 1])
    return not (line.strip().isdigit() and next_is_timestamp)


def read_lines(path):
    with open(path, encoding="utf-8", newline="") as file:
        return file.read().splitlines(keepends=True)


def write_lines(path, lines):
    with open(path, "w", encoding="utf-8", newline="") as file:
        file.writelines(lines)


def trim_overlaps(srt_path):
    lines = read_lines(srt_path)
    timestamp_indexes = [index for index, line in enumerate(lines) if TIMESTAMP.match(line)]
    for current, following in zip(timestamp_indexes, timestamp_indexes[1:]):
        start, end = lines[current].rstrip().split(" --> ")
        next_start = lines[following].split(" --> ")[0]
        if next_start < end:
            line_ending = lines[current][len(lines[current].rstrip("\r\n")):]
            lines[current] = f"{start} --> {next_start}{line_ending}"
    write_lines(srt_path, lines)


def extract_unique_text(srt_path):
    lines = read_lines(srt_path)
    seen = set()
    for index, line in enumerate(lines):
        text = line.rstrip("\r\n")
        if is_text_line(lines, index) and text not in seen:
            seen.add(text)
            print(text)


def read_translations(source_path, target_path):
    with open(source_path, encoding="utf-8") as file:
        sources = file.read().split("\n")[:-1]
    with open(target_path, encoding="utf-8") as file:
        targets = file.read().rstrip("\n").split("\n")
    if len(sources) != len(targets):
        sys.exit(f"line count mismatch: {len(sources)} source, {len(targets)} target")
    return dict(zip(sources, targets))


def apply_translations(srt_path, source_path, target_path, output_path):
    lines = read_lines(srt_path)
    translations = read_translations(source_path, target_path)
    missing = []
    output = []
    for index, line in enumerate(lines):
        text = line.rstrip("\r\n")
        if is_text_line(lines, index):
            if text not in translations:
                missing.append(text)
                continue
            line = translations[text] + line[len(text):]
        output.append(line)
    if missing:
        sys.exit("missing translations:\n" + "\n".join(dict.fromkeys(missing)))
    write_lines(output_path, output)


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "trim":
        trim_overlaps(sys.argv[2])
    elif len(sys.argv) == 3 and sys.argv[1] == "extract":
        extract_unique_text(sys.argv[2])
    elif len(sys.argv) == 6 and sys.argv[1] == "apply":
        apply_translations(*sys.argv[2:])
    else:
        sys.exit(USAGE)
