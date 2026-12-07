from pathlib import Path
import re, sys
p = Path(__file__).resolve().parents[1] / "SleightWheel"
toc = (p / "SleightWheel.toc").read_text()
version = re.search(r"^## Version: (.+)$", toc, re.M)[1].strip()
assert re.fullmatch(r"\d+\.\d+\.\d+", version)
assert f'SW.version = "{version}"' in (p / "Core.lua").read_text()
for line in toc.splitlines():
    if line.strip() and not line.startswith("#"):
        assert (p / line.strip()).is_file(), line
assert (p / "Media" / "SleightWheelIcon.tga").is_file(), "Missing custom icon asset"
assert not any("ko-fi.com" in f.read_text().lower() for f in p.glob("*.lua"))
if len(sys.argv) > 1:
    assert sys.argv[1] == "v" + version, "Tag/version mismatch"
print(version)
