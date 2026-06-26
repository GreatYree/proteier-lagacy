# PROTEIER — 프로젝트 허브 (Obsidian)

`cloud.proteier` 모노레포 **지식 그래프 진입 노트**.  
에이전트 코딩 규칙 원본: 루트 [[root-cursorrules]] (`.cursorrules` · Obsidian `root-cursorrules.md`).

**코드 트리 허브:** [[backend-cursorrules]] · [[frontend-cursorrules]] · [[titanic-cursorrules]] · [[project-design-cursorrules]] · [[protein-design-cursorrules]]
**Vault 미러 (cursorrules만):** `vault/<동일경로>/cursorrules.md` · `.cursorrules` → 코드 트리

---

## 서비스 구성

| 서비스 | 역할 | 경로 |
|--------|------|------|
| Frontend | Next.js 15, 3 Core Pipeline | `frontend/` |
| Backend | FastAPI | `backend/main.py`, `backend/apps/*` |
| Redis + MMseqs | 시퀀스 워커 | `backend/tools/mmseqs2/` |
| Ollama | 로컬 LLM | `:11434` |

`docker compose up` → frontend `:3000`, backend `:8000`.

---

## Core Pipeline

설정: `frontend/lib/pipelines.ts`

| Pipeline | slug |
|----------|------|
| Research Planning | `research-planning` |
| Computational Design | `computational-design` |
| Integrated Data Analysis | `integrated-data-analysis` |

---

## Backend 앱

| 앱 | 패턴 | Obsidian `_docs` |
|----|------|------------------|
| titanic | 헥사고날 · `/titanic/*` | [[titanic-cursorrules]] |
| project_design | hexagonal | [[project-design-cursorrules]] |
| protein_design | LigandMPNN API | [[protein-design-cursorrules]] |
| secom | 인증 | — |

---

## 문서 연결

| 주제 | 링크 |
|------|------|
| Frontend UI 허브 | [[vault/frontend/overview]] |
| PK·엔티티 규칙 | `titanic/_docs/ENTITY_RULE.md` (경유: [[titanic-cursorrules]]) |
| Titanic 피처 | [[titanic-cursorrules]] → [[TITANIC_FEATURE_COLUMNS]] |
| Titanic ML | [[titanic-cursorrules]] → [[titanic-algorithm]] |
| Titanic ERD | [[titanic-cursorrules]] → [[TITANIC_ERD]] |
| Project Design ERD | [[project-design-cursorrules]] → [[PROJECT_DESIGN_ERD]] |
| Protein Design ERD | [[protein-design-cursorrules]] → [[PROTEIER_ERD]] |

---

## Vault 심볼릭 링크

| Vault 경로 | 코드 트리 |
|------------|-----------|
| `vault/cloud.proteier/root-cursorrules.md` | `root-cursorrules.md` |
| `vault/cloud.proteier/.cursorrules` | `.cursorrules` |
| `vault/backend/backend-cursorrules.md` | `backend/backend-cursorrules.md` |
| `vault/backend/.cursorrules` | `backend/.cursorrules` |
| `vault/frontend/frontend-cursorrules.md` | `frontend/frontend-cursorrules.md` |
| `vault/frontend/.cursorrules` | `frontend/.cursorrules` |

Titanic · Project Design · Protein Design `_docs`는 코드 트리 `backend/apps/<app>/_docs/<app>-cursorrules.md`만 사용 (**vault 미러 없음**).

재생성: `scripts\link-cursor-rules.ps1`

규칙 본문을 vault에 **복사**하지 않는다. 허브 전용 내용은 `project-hub.md`, `overview.md`처럼 **다른 이름**을 쓴다.

---
*Last Updated: 2026-06-15*
