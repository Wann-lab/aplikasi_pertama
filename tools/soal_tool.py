#!/usr/bin/env python3
"""
Alat bantu bank soal: CSV (dari Excel/Google Sheets) -> assets/data/<mapel>.json.

Pemakaian (jalankan dari folder root proyek Flutter):

  python3 tools/soal_tool.py template                  # buat tools/template_soal.csv
  python3 tools/soal_tool.py validate tools/soal.csv   # cek isi CSV saja
  python3 tools/soal_tool.py build tools/soal.csv      # tulis JSON + perbarui subjects.json

Kolom CSV (wajib kecuali yang ditandai opsional):
  subject_id    id mapel, huruf kecil tanpa spasi, mis. matematika, fisika
  subject_name  nama mapel untuk ditampilkan (wajib untuk mapel baru)
  category      kategori mapel, mis. Sains, Teknologi (wajib untuk mapel baru)
  id            id soal unik (opsional: dibuat otomatis jika kosong)
  difficulty    Mudah | Sedang | Sulit
  question      teks soal
  option_a..d   empat pilihan jawaban
  correct       A | B | C | D
  explanation   pembahasan jawaban

Perilaku build:
- Soal dengan id yang sudah ada di berkas JSON akan DIGANTI, soal baru DITAMBAHKAN.
- Jika ada baris yang salah, build dibatalkan dan semua galat ditampilkan.
- Gunakan `validate` atau `build --dry-run` untuk mengecek tanpa menulis berkas.
"""

import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "assets" / "data"
INDEX_PATH = DATA_DIR / "subjects.json"
TEMPLATE_PATH = ROOT / "tools" / "template_soal.csv"

HEADER = [
    "subject_id", "subject_name", "category", "id", "difficulty", "question",
    "option_a", "option_b", "option_c", "option_d", "correct", "explanation",
]
DIFFICULTIES = {"mudah": "Mudah", "sedang": "Sedang", "sulit": "Sulit"}
LETTERS = {"A": 0, "B": 1, "C": 2, "D": 3}
SUBJECT_RE = re.compile(r"^[a-z0-9_]+$")


def read_rows(csv_path):
    # utf-8-sig agar BOM dari Excel tidak ikut terbaca.
    with open(csv_path, encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f)
        missing = [c for c in HEADER if c not in (reader.fieldnames or [])]
        if missing:
            raise SystemExit(f"Kolom CSV hilang: {', '.join(missing)}")
        return list(reader)


def validate(rows):
    """Mengembalikan (soal_per_mapel, daftar_galat)."""
    errors = []
    by_subject = {}
    seen_ids = set()
    subject_meta = {}

    for line, row in enumerate(rows, start=2):  # baris 1 = header
        def err(msg):
            errors.append(f"baris {line}: {msg}")

        subject = (row["subject_id"] or "").strip()
        if not SUBJECT_RE.match(subject):
            err(f"subject_id '{subject}' harus huruf kecil/angka/garis bawah")
            continue

        difficulty = DIFFICULTIES.get((row["difficulty"] or "").strip().lower())
        if difficulty is None:
            err("difficulty harus Mudah, Sedang, atau Sulit")

        question = (row["question"] or "").strip()
        if not question:
            err("question kosong")

        options = [(row[f"option_{c}"] or "").strip() for c in "abcd"]
        if any(not o for o in options):
            err("keempat pilihan (option_a..option_d) harus terisi")

        correct = (row["correct"] or "").strip().upper()
        if correct not in LETTERS:
            err("correct harus A, B, C, atau D")

        explanation = (row["explanation"] or "").strip()
        if not explanation:
            err("explanation (pembahasan) kosong")

        qid = (row["id"] or "").strip()
        if qid:
            if qid in seen_ids:
                err(f"id '{qid}' ganda di dalam CSV")
            seen_ids.add(qid)

        if errors and errors[-1].startswith(f"baris {line}:"):
            continue

        name = (row["subject_name"] or "").strip()
        category = (row["category"] or "").strip()
        if name or category:
            subject_meta[subject] = (name or subject, category or "Umum")

        by_subject.setdefault(subject, []).append({
            "id": qid,
            "question": question,
            "options": options,
            "correctIndex": LETTERS[correct],
            "difficulty": difficulty,
            "explanation": explanation,
        })

    return by_subject, subject_meta, errors


def load_index():
    if INDEX_PATH.exists():
        return json.loads(INDEX_PATH.read_text(encoding="utf-8"))
    return {"subjects": []}


def build(by_subject, subject_meta, dry_run=False):
    index = load_index()
    existing = {s["id"]: s for s in index["subjects"]}
    report = []

    for subject, new_questions in by_subject.items():
        path = DATA_DIR / f"{subject}.json"
        info = existing.get(subject)

        if path.exists():
            doc = json.loads(path.read_text(encoding="utf-8"))
        else:
            name, category = subject_meta.get(subject, (None, None))
            if not info and not name:
                raise SystemExit(
                    f"Mapel baru '{subject}' perlu subject_name dan category di CSV."
                )
            doc = {"subjectId": subject, "subjectName": name or info["name"],
                   "category": category or (info or {}).get("category", "Umum"),
                   "questions": []}

        if subject in subject_meta:  # perbarui nama/kategori bila diisi di CSV
            doc["subjectName"], doc["category"] = subject_meta[subject]

        questions = doc["questions"]
        used_ids = {q["id"] for q in questions}
        counter = len(questions) + 1
        replaced = added = 0

        for q in new_questions:
            if not q["id"]:
                while f"{subject[:3]}{counter:04d}" in used_ids:
                    counter += 1
                q["id"] = f"{subject[:3]}{counter:04d}"
                used_ids.add(q["id"])
            pos = next((i for i, old in enumerate(questions) if old["id"] == q["id"]), None)
            if pos is None:
                questions.append(q)
                added += 1
            else:
                questions[pos] = q
                replaced += 1

        report.append(f"{subject}: +{added} baru, {replaced} diganti, total {len(questions)}")

        if not dry_run:
            path.write_text(json.dumps(doc, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

        entry = {"id": subject, "name": doc["subjectName"], "category": doc["category"],
                 "file": path.name, "questionCount": len(questions)}
        if info:
            info.update(entry)
        else:
            index["subjects"].append(entry)

    if not dry_run:
        DATA_DIR.mkdir(parents=True, exist_ok=True)
        INDEX_PATH.write_text(json.dumps(index, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return report


def main(argv):
    if len(argv) < 2 or argv[1] not in {"template", "validate", "build"}:
        print(__doc__)
        return 1

    cmd = argv[1]
    if cmd == "template":
        TEMPLATE_PATH.parent.mkdir(parents=True, exist_ok=True)
        with open(TEMPLATE_PATH, "w", encoding="utf-8-sig", newline="") as f:
            csv.writer(f).writerow(HEADER)
        print(f"Template dibuat: {TEMPLATE_PATH}")
        return 0

    if len(argv) < 3:
        print("Berikan path CSV, mis. tools/soal.csv")
        return 1

    rows = read_rows(argv[2])
    by_subject, subject_meta, errors = validate(rows)

    if errors:
        print(f"Ditemukan {len(errors)} galat. Build dibatalkan:")
        for e in errors:
            print("  -", e)
        return 1

    total = sum(len(v) for v in by_subject.values())
    print(f"CSV valid: {total} soal untuk {len(by_subject)} mapel.")

    if cmd == "validate":
        return 0

    dry_run = "--dry-run" in argv
    for line in build(by_subject, subject_meta, dry_run=dry_run):
        print(" ", line)
    print("Dry-run, tidak ada berkas yang ditulis." if dry_run else "Selesai. Jalankan: flutter test")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
