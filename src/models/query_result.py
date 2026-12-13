from dataclasses import dataclass


@dataclass
class QueryResult:
    title: str
    columns: list
    rows: list
