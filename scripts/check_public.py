#!/usr/bin/env python3
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEXT_SUFFIXES = {".md", ".py", ".sh", ".csv", ".json", ".yml", ".yaml", ".example", ".toml"}
IP_RE = re.compile(r"(?:[0-9]{1,3}\.){3}[0-9]{1,3}")
SECRET_PATTERNS = {
    "private key": re.compile(r"BEGIN [A-Z ]*PRIVATE KEY"),
    "GitHub token": re.compile(r"(?:gho_[A-Za-z0-9_]{10,}|github_pat_[A-Za-z0-9_]+)"),
    "Hugging Face token": re.compile(r"hf_[A-Za-z0-9]{30,}"),
    "VEGA FORGE API key": re.compile(r"vf_[A-Za-z0-9_-]{20,}"),
    "local user path": re.compile("(?:/" + "Users" + r"/|/home/[A-Za-z0-9._-]+)"),
    "session history": re.compile(r"(?:wire\.jsonl|session_[0-9a-f-]{36})"),
}
ALLOWED_IPS = {"127.0.0.1", "0.0.0.0"}
OWN_PATHS = [
    ROOT / "README.md",
    ROOT / "NOTICE.md",
    ROOT / "scripts/build.sh",
    ROOT / "scripts/run-qwen4.sh",
    ROOT / "scripts/check_public.py",
    ROOT / "systemd",
    ROOT / "docker",
    ROOT / ".github/workflows/validate.yml",
]


def files():
    result = []
    for path in OWN_PATHS:
        if path.is_file():
            result.append(path)
        elif path.is_dir():
            result.extend(p for p in path.rglob("*") if p.is_file())
    assert result
    return result


def main():
    count = 0
    for path in files():
        if path.suffix not in TEXT_SUFFIXES and path.name not in {"Dockerfile", ".gitignore", ".dockerignore"}:
            continue
        text = path.read_text(encoding="utf-8")
        relative = path.relative_to(ROOT)
        for line_number, line in enumerate(text.splitlines(), 1):
            assert line == line.rstrip(" \t"), f"Trailing whitespace in {relative}:{line_number}"
        for label, pattern in SECRET_PATTERNS.items():
            match = pattern.search(text)
            assert not match, f"{label} pattern in {relative}"
        ips = set(IP_RE.findall(text))
        assert ips <= ALLOWED_IPS, f"Unexpected IP addresses in {relative}: {sorted(ips)}"
        if path.suffix == ".md":
            assert text.count("```") % 2 == 0, f"Unclosed code fence: {relative}"
            assert not re.search(r"[А-Яа-яЁё]", text), f"Non-English prose in {relative}"
        count += 1
    print(f"Public-content check passed: {count} owned text files")


if __name__ == "__main__":
    main()
