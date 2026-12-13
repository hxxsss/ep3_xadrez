from dataclasses import dataclass


@dataclass
class RestrictionResult:
    title: str
    blocked: bool
    message: str
