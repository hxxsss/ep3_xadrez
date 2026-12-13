from pathlib import Path


REPOSITORY_PATH = Path(__file__).resolve().parent.parent / "repository"

def load_sql(file_name):
    return (REPOSITORY_PATH / file_name).read_text(encoding="utf-8")
