"""Fix survived1755 references in all test files."""
import os

replacements = [
    ("survived1755: true,", "survivalStatus: 'intact',"),
    ("survived1755: false,", "survivalStatus: 'destroyed',"),
    ("survived1755: survived,", "survivalStatus: survivalStatus,"),
]

files = [
    r"lib\domains\panorama\test\widgets\poi_marker_test.dart",
]

base = r"c:\Users\franc\Desktop\TileStories_App"
for rel in files:
    path = os.path.join(base, rel)
    text = open(path, encoding="utf-8").read()
    original = text
    for old, new in replacements:
        text = text.replace(old, new)
    if text != original:
        open(path, "w", encoding="utf-8").write(text)
        print(f"Fixed: {rel}")
    else:
        print(f"No changes: {rel}")

print("Done.")
