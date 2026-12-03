"""Keyword search over the policy templates shipped with the agent.

This keeps Agent Runtime independent of the AlloyDB proxy used by the Cloud Run service.
"""

from __future__ import annotations

import math
import os
import re
from functools import lru_cache
from pathlib import Path
from typing import Any

POLICY_FILES = (
    "acceptable-use.md",
    "access-control.md",
    "change-management.md",
    "data-classification.md",
    "incident-management.md",
)
SOURCE_URL = "https://github.com/Inblade/security-policy-pack/blob/main/policies/"
STOPWORDS = frozenset(
    "a about an and any are as at be by can do does for from get how i if in is it me my of on "
    "or our policy say should someone that the their this to we what when which who with you "
    "your".split()
)


def _folder() -> Path | None:
    here = Path(__file__).resolve()
    candidates = [
        # `adk deploy --extra_packages` places the folder at /app/Grounding_Sources.
        Path("/app/Grounding_Sources"),
        *(parent / "docs" / "Grounding_Sources" for parent in here.parents),
    ]
    if configured := os.getenv("POLICY_DIR"):
        candidates.insert(0, Path(configured))
    return next((path for path in candidates if (path / POLICY_FILES[0]).is_file()), None)


def _terms(text: str) -> list[str]:
    words = re.findall(r"[a-z0-9]+", text.lower())
    # Trim simple plurals so "credentials" also matches "credential".
    return [
        word[:-1] if len(word) > 3 and word.endswith("s") and not word.endswith("ss") else word
        for word in words
        if word not in STOPWORDS
    ]


@lru_cache(maxsize=1)
def _sections() -> tuple[tuple[str, str, str, frozenset[str], frozenset[str]], ...]:
    folder = _folder()
    if folder is None:
        raise FileNotFoundError("Policy templates are missing from the deployment")
    sections = []
    for name in POLICY_FILES:
        parts = re.split(
            r"^#{1,4}\s+(.+?)\s*$", (folder / name).read_text("utf-8"), flags=re.MULTILINE
        )
        for heading, body in zip(parts[1::2], parts[2::2], strict=True):
            if body.strip():
                sections.append(
                    (name, heading, body.strip(),
                     frozenset(_terms(heading)), frozenset(_terms(body)))
                )
    return tuple(sections)


def search_policy(question: str) -> dict[str, Any]:
    """Find cited passages in the security policy templates.

    Args:
        question: A short question or keywords, without personal or incident details.
    """
    try:
        sections = _sections()
    except OSError:
        return {"ok": False, "status": "unavailable"}
    query = set(_terms(question))
    scored = []
    for name, heading, body, heading_terms, body_terms in sections:
        score = 0.0
        for term in query & (heading_terms | body_terms):
            frequency = sum(term in item[3] or term in item[4] for item in sections)
            weight = math.log(1 + len(sections) / frequency)
            score += weight * (2 if term in heading_terms else 1)
        if score:
            scored.append((score, name, heading, body))
    scored.sort(key=lambda item: -item[0])
    return {
        "ok": True,
        "status": "found" if scored else "no_match",
        "passages": [
            {
                "citation": f"{name} — {heading} (External policy template)",
                "source_url": SOURCE_URL + name,
                "text": body[:2500],
            }
            for _, name, heading, body in scored[:3]
        ],
    }
