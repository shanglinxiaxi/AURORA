"""SQLite-backed memory context provider for the development API.

This adapter is intentionally replaceable. It performs bounded lexical retrieval
and is not presented as semantic/vector search.
"""
from __future__ import annotations

import re
from typing import Any

from .. import store


class SQLiteMemoryContextProvider:
    def search(self, query: str, limit: int = 5) -> list[dict[str, Any]]:
        """Return a small, relevance-ranked set of memories for an explicit query."""
        limit = max(1, min(limit, 10))
        normalized = query.casefold().strip()
        if not normalized:
            return []

        # Keep CJK runs intact; split Latin text on whitespace/punctuation.
        terms = [
            token for token in re.findall(r"[\u3400-\u9fff]+|[a-z0-9_]+", normalized)
            if len(token) > 1
        ]
        if not terms:
            terms = [normalized]

        candidates = store.list_rows("memories")[:500]
        ranked: list[tuple[int, str, dict[str, Any]]] = []
        for item in candidates:
            content = str(item.get("content", "")).casefold()
            tags = str(item.get("tags", "")).casefold()
            score = 0
            if normalized in content:
                score += 5
            for term in terms:
                score += content.count(term) * 2
                score += tags.count(term)
            if score:
                ranked.append((score, str(item.get("created_at", "")), item))

        ranked.sort(key=lambda row: (row[0], row[1]), reverse=True)
        results = []
        for score, _, item in ranked[:limit]:
            results.append({
                "id": item["id"],
                "content": item["content"],
                "score": score,
            })
        return results
