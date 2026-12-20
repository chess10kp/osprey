"""Fuzzy matching and scoring of a query against candidate strings, with matched positions."""

obj FuzzyMatch {
    has score: int = 0,
        positions: list[int] = [];
}

glob FUZZY_BOUNDARIES: str = " _-./\\:>|<([{+=",
     FUZZY_SCORE_NONE: int = -1;

def _is_fuzzy_boundary(ch: str) -> bool;

def _char_bonus(text: str, i: int) -> int;

def _match_from(query: str, text: str, start: int) -> FuzzyMatch | None;

def fuzzy_match(query: str, text: str) -> FuzzyMatch | None;

def fuzzy_score(query: str, text: str) -> int;

def fuzzy_rank(query: str, rows: list[str], limit: int = 0) -> list[int];

def fuzzy_filter(query: str, rows: list[str], limit: int = 0) -> list[str];
