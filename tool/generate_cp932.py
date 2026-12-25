"""lib/services/cp932_table.dart を作る。使い方: python3 tool/generate_cp932.py"""
import pathlib

rows = []
for lead in [*range(0x81, 0xA0), *range(0xE0, 0xFD)]:
    row = ""
    for trail in [*range(0x40, 0x7F), *range(0x80, 0xFD)]:
        try:
            char = bytes([lead, trail]).decode("cp932")
        except UnicodeDecodeError:
            char = "■"
        # 外字領域 (F040-F9FC) は端末ごとに違うため変換しない
        row += "■" if len(char) != 1 or 0xE000 <= ord(char) < 0xF900 else char
    rows.append("  '" + row.replace("\\", "\\\\").replace("$", "\\$").replace("'", "\\'") + "',")

path = pathlib.Path(__file__).parent.parent / "lib/services/cp932_table.dart"
path.write_text(
    "// tool/generate_cp932.py で生成。直接編集しない。\n\n"
    "/// 1バイト目 (81-9F, E0-FC) ごとの、2バイト目 (40-7E, 80-FC) に対応する文字。\n"
    "/// 割り当ての無い所は「■」。\n"
    "const cp932Table = [\n" + "\n".join(rows) + "\n];\n",
    encoding="utf-8",
)
