# 코딩 규칙 (에이전트 진입점)

LLM은 그 자체보다 **주변 하네스**(맥락, 도구, 검증 루프)가 품질을 결정한다. 이 저장소(`cloud.proteier`)에서 에이전트는 하네스를 **얇고 측정 가능하게** 유지한다.

Cursor 에이전트는 **`.cursorrules`** (본 문서와 동일 inode)를 진입점으로 규칙을 인지한다.  
구현·리팩터·버그 수정 전에 이 페이지를 읽고, 아래 링크된 문서를 **작업 영역에 맞게** 따른다.

## Obsidian 그래프

- [[backend-cursorrules]]
- [[frontend-cursorrules]]
- [[vault/cloud.proteier/project-hub]]

> **Backend 체인:** [[root-cursorrules]] → [[backend-cursorrules]] → 앱 `*-cursorrules` → `_docs` (앱 간 링크 없음)

---

## 프로젝트 한 줄

**PROTEIER** — Research Planning · Computational Design · Integrated Data Analysis(Wet-Dry) 파이프라인 UI와 FastAPI 백엔드를 한 모노레포에서 운영한다.

| 층 | 경로 | 실행 |
|----|------|------|
| Frontend | `frontend/` | Next.js 15 (`:3000`) |
| Backend | `backend/` | FastAPI `main.py` (`:8000`) |
| 인프라 | `docker-compose.yaml` | backend, frontend, redis, mmseqs-worker, ollama |
| 지식 허브 | `vault/` | Obsidian 메모 (코드 규칙 **미러** — 편집 원본은 코드 트리) |

---

## 읽는 순서

| 순서 | 문서 | 용도 |
|------|------|------|
| 1 | **본 문서** (`root-cursorrules.md` / `.cursorrules`) | 하네스 계약·영역별 분기 |
| 2 | [`CLAUDE.md`](CLAUDE.md) | 구현 전 사고, 단순성, 수술적 diff, 완료 조건 |
| 3 | [`AGENTS.md`](AGENTS.md) | Cursor 에이전트 하네스 (필독) |
| 4 | [`.cursor/rules/`](.cursor/rules/) | 파일 패턴별 자동 규칙 (`*.mdc`) |
| 5 | [`CURSOR.md`](CURSOR.md) | 재사용 프롬프트·Cursor 실무 |

**충돌 시:** 검증·범위가 더 엄격한 쪽을 따른다.

---

## 영역별 규칙

| 영역 | 경로 | 규칙 |
|------|------|------|
| Frontend | `frontend/**` | [[frontend-cursorrules]] · [[frontend/\_claude/react_rules]] |
| Backend (공통) | `backend/**` | [[backend-cursorrules]] |
| Titanic (헥사) | `backend/apps/titanic/**` | `titanic-cursorrules.md` |
| Project Design | `backend/apps/project_design/**` | `project-design-cursorrules.md` |
| Protein Design | `backend/apps/protein_design/**` | `protein-design-cursorrules.md` |
| Secom | `backend/apps/secom/**` | 인증·사용자·관리자 |
| Vault (Obsidian) | `vault/**` | [[vault/cloud.proteier/project-hub]] |

형제 앱은 `backend/apps/<app>/_docs/*-cursorrules.md` + `.cursorrules`(동일 내용) 패턴으로 추가한다.

---

## 코딩 규칙 인지 (필수)

1. **본 문서** — 진입점·목차
2. [`CLAUDE.md`](CLAUDE.md), [`AGENTS.md`](AGENTS.md), [`.cursor/rules/`](.cursor/rules/)
3. 작업 경로에 맞는 영역 `*-cursorrules.md`를 **추가로** 따른다

---

## 관련 문서

- [README.md](README.md)
- [[vault/cloud.proteier/project-hub]]
