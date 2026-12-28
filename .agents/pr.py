"""Publikasikan satu kartu ke PR dari branch kerja. Python 3.9+, Git dan gh."""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent
LANES = ("not-started", "in-progress", "done")
PROTECTED = {"main", "master", "dev", "develop", "development", "dev-fe", "dev-be", "production", "staging", "release", "trunk"}


def require(test, message):
    if not test:
        raise SystemExit("Berhenti. " + message)


def run(*args, data=None):
    result = subprocess.run(args, cwd=ROOT, input=data, text=True, encoding="utf-8",
                            stdout=subprocess.PIPE, check=True)
    return result.stdout.strip()


def git(*args):
    return run("git", *args)


def validate_remote(raw, repo):
    pattern = r"(?:https://github\.com/|git@github\.com:|ssh://git@github\.com/)" + re.escape(repo) + r"(?:\.git)?/?"
    require(re.fullmatch(pattern, raw, re.I), "Origin harus menunjuk ke satu repo github.com yang sesuai dengan --repo.")


def publish():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("id", type=str.upper, help="Contoh FE-01")
    ap.add_argument("--repo", required=True, help="OWNER/REPO dari origin")
    ap.add_argument("--base", default="dev-fe", help="Branch integrasi frontend")
    ap.add_argument("--ready", action="store_true", help="Ajukan untuk review setelah pengujian")
    ap.add_argument("--check", action="store_true", help="Periksa rencana tanpa push atau perubahan PR")
    a = ap.parse_args()
    require(re.fullmatch(r"FE-[0-9]{2}", a.id), "ID kartu tidak valid.")
    require(re.fullmatch(r"[\w.-]+/[\w.-]+", a.repo, re.ASCII), "Gunakan OWNER/REPO.")
    require(re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_./-]*", a.base) and
            a.base.lower() not in {"main", "master", "production", "trunk"}, "Gunakan branch integrasi frontend.")
    require(Path(git("rev-parse", "--show-toplevel")).resolve() == ROOT, "Taruh .agents di root Git.")
    head = git("branch", "--show-current")
    require(head and head.lower() not in PROTECTED | {a.base.lower()}, "Gunakan branch tugas, jangan branch bersama atau detached HEAD.")
    require(re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_./-]*", head), "Gunakan nama branch sederhana.")
    git("check-ref-format", "--branch", a.base)
    require(not git("status", "--porcelain"), "Tinjau perubahan yang belum dikomit. Jangan sertakan pekerjaan orang lain.")
    for flags in [[], ["--push"]]:
        validate_remote(git("remote", "get-url", *flags, "--all", "origin"), a.repo)
    paths = [f for lane in LANES for f in (ROOT / ".agents" / lane).glob(a.id + "-*.md")]
    require(len(paths) == 1 and not paths[0].is_symlink(), "Kartu harus ada tepat sekali.")
    path = paths[0]
    require(path.parent.name == ("done" if a.ready else "in-progress"), "Periksa folder kartu dan opsi --ready.")
    rel = path.relative_to(ROOT).as_posix()
    text = git("show", "HEAD:" + rel)
    require(text.startswith("# " + a.id + " "), "Judul dan ID kartu tidak cocok.")
    require("| Branch aktif | " + head + " |" in text, "Isi Branch aktif di kartu sesuai branch Git tanpa backtick.")
    require(re.search(r"^\| PIC GitHub \| @[A-Za-z0-9-]+ \|$", text, re.M), "Isi PIC GitHub dengan @username.")
    login = run("gh", "api", "user", "--jq", ".login")
    require(("| PIC GitHub | @" + login + " |").lower() in text.lower(), "Akun GitHub aktif berbeda dari PIC.")
    if a.ready:
        require("- [ ]" not in text and text.lower().count("- [x]") >= 4, "Kriteria belum terpenuhi.")
        require("Perintah uji dan hasil aktual" not in text, "Ganti templat bukti dengan hasil pengujian.")
    info = json.loads(run("gh", "repo", "view", a.repo, "--json", "defaultBranchRef,nameWithOwner"))
    require(info["nameWithOwner"].lower() == a.repo.lower(), "Identitas repo berbeda.")
    require(info["defaultBranchRef"]["name"].lower() != head.lower(), "Branch default tidak boleh dipush.")
    base = "refs/remotes/origin/" + a.base
    git("fetch", "--no-tags", "origin", "refs/heads/" + a.base + ":" + base)
    diff = git("diff", "--name-only", "--no-renames", base + "...HEAD").splitlines()
    require(rel in diff, "Tidak ada perubahan kartu dibandingkan basis PR.")
    require(all(not f.startswith(".agents/") or f == rel or f == ".agents/not-started/" + path.name
                for f in diff), "Ada perubahan kartu lain atau konfigurasi .agents. Pisahkan PR.")
    require(not any(re.search(r"(^|/)(\.env($|\.)|id_rsa$|key\.properties$)|\.(pem|p12|jks|keystore)$", f, re.I)
                    for f in diff), "Ada berkas sensitif dalam perubahan.")
    require(not a.ready or any(f.endswith(".dart") for f in diff) or
            re.search(r"Implementasi terverifikasi [0-9a-f]{7,40} [^\n]+\.dart", text),
            "Sertakan perubahan Dart atau catat SHA dan path implementasi terverifikasi.")
    git("diff", "--check", base + "...HEAD")
    prs = json.loads(run("gh", "pr", "list", "-R", a.repo, "--state", "open", "--limit", "500",
                         "--json", "number,title,author,headRefName,baseRefName,url,isDraft,isCrossRepository"))
    require(len(prs) < 500, "Daftar PR terlalu panjang untuk memastikan tidak ada duplikasi.")
    matches = [p for p in prs if p["headRefName"] == head or
               re.search(r"\b" + a.id + r"\b", p["title"], re.I)]
    require(len(matches) <= 1, "Ada lebih dari satu PR yang cocok.")
    current = matches[0] if matches else None
    if current:
        require(current["author"]["login"].lower() == login.lower(), "PR milik pengguna lain.")
        require(current["headRefName"] == head and current["baseRefName"] == a.base and
                not current["isCrossRepository"] and current["title"].upper().startswith("[" + a.id + "]"),
                "Kartu sudah diambil atau branch, repo, judul dan base PR tidak cocok.")
        require(a.ready or current["isDraft"], "PR sudah siap review. Periksa status sebelum memperbarui.")
    sha = git("rev-parse", "HEAD")
    print(a.repo, head, "->", a.base, sha[:10], "review" if a.ready else "draft", flush=True)
    if a.check:
        print("Pemeriksaan selesai tanpa push atau perubahan PR.")
        return
    require(git("branch", "--show-current") == head and git("rev-parse", "HEAD") == sha, "Branch atau commit berubah.")
    git("-c", "push.followTags=false", "-c", "remote.origin.mirror=false", "push", "--set-upstream", "origin",
        "refs/heads/" + head + ":refs/heads/" + head)
    if current:
        if a.ready and current["isDraft"]:
            run("gh", "pr", "ready", str(current["number"]), "-R", a.repo)
        url = current["url"]
    else:
        title = "[" + a.id + "] " + text.splitlines()[0].split(" ", 2)[2]
        body = ("## " + title + "\n\n" + text.splitlines()[2] +
                "\n\nBuka tab Files changed dan cari " + path.name +
                " untuk memeriksa kriteria, kontrak data, hasil uji dan kendala pada revisi terakhir." +
                "\n\nReviewer memeriksa perubahan Flutter, bukti uji dan batas akses sebelum merge.\n")
        url = run("gh", "pr", "create", "-R", a.repo, "--base", a.base, "--head", head,
                  "--title", title, "--body-file", "-", *([] if a.ready else ["--draft"]), data=body)
    print(url)


if __name__ == "__main__":
    os.environ["GH_PROMPT_DISABLED"] = "1"
    os.environ["GH_HOST"] = "github.com"
    try:
        publish()
    except FileNotFoundError as err:
        sys.exit("Perintah tidak tersedia. Periksa Git dan GitHub CLI. " + str(err.filename))
    except subprocess.CalledProcessError as err:
        sys.exit("Gagal menjalankan " + err.cmd[0] + " " + err.cmd[1] +
                 ". Periksa status remote dan PR sebelum mencoba ulang. Jangan force push.")
