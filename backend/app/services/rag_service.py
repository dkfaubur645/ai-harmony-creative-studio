import re

from sqlalchemy import select
from sqlalchemy.orm import Session

from ..models import KnowledgeDocument


def _terms(text: str) -> set[str]:
    return set(re.findall(r"[\u4e00-\u9fff]|[a-z0-9]+", text.lower()))


def retrieve(db: Session, query: str, limit: int = 3) -> list[KnowledgeDocument]:
    query_terms = _terms(query)
    if not query_terms:
        return []
    rows = db.scalars(
        select(KnowledgeDocument).order_by(KnowledgeDocument.created_at.desc()).limit(100)
    ).all()
    ranked: list[tuple[int, KnowledgeDocument]] = []
    for row in rows:
        searchable = f"{row.title}\n{row.content}".lower()
        score = sum(searchable.count(term) for term in query_terms)
        if score > 0:
            ranked.append((score, row))
    ranked.sort(key=lambda item: item[0], reverse=True)
    return [item[1] for item in ranked[:limit]]
