# Obsidian 그래프 뷰 — 색 그룹 표기법

설정 원본: [`.obsidian/graph.json`](../.obsidian/graph.json)

---

## 표시 필터

```text
(path:frontend/ OR path:backend/ OR path:/^cursorrules\.md$/) -file:README
```

| 표시 | 경로 |
|------|------|
| 🟣 루트 | `cursorrules.md` (볼트 루트만) |
| 🔵 Backend | `backend/**` |
| 🟠 Frontend | `frontend/**` |
| 숨김 | `README.md`, `vault/`, `docs/`, `AGENTS` 등 |

`showOrphans: false` — 링크 없는 고립 노드 숨김.  
`hideUnresolved: true` — 존재하지 않는 위키링크(회색 유령 노드) 숨김.

---

## 색상 범례

| 색 | 영역 | 쿼리 |
|----|------|------|
| 🟠 오렌지 | Frontend | `path:frontend/` |
| 🔵 네이비 | Backend | `path:backend/` |
| 🟣 보라 | 루트 허브 | `path:/^cursorrules\.md$/` |

---

## 연결 구조

```text
        [[cursorrules]]  (루트 · 보라)
           /         \
[[backend/cursorrules]]  [[frontend/cursorrules]]
      (네이비)              (오렌지)
         |                      |
    backend/* docs      frontend/_claude/*
```

- **영역 간:** 루트 `cursorrules`만 양쪽 허브에 연결 (backend ↔ frontend 직접 링크 없음)
- **영역 내:** 각 `cursorrules` 허브가 하위 문서를 `[[...]]`로 묶음

---

## Frontend가 끊겨 보였던 이유

1. **필터가 루트를 제외했음** — `[[cursorrules]]` 링크 대상이 그래프에 없어 backend·frontend가 두 덩어리로 분리됨
2. **문서 수가 적음** — frontend `.md`는 3개뿐 (`cursorrules`, `_claude/react_rules`, `_claude/cursorrules`). backend(8개+)보다 시각적으로 빈약함
3. **고립 노드 숨김** — `showOrphans: false`라 위키링크가 깨지면 해당 노드가 통째로 사라짐
4. **일반 Markdown 링크** — `진입점`의 `[CURSOR.md](../CURSOR.md)` 등은 그래프 **엣지를 만들지 않음** (위키링크 `[[...]]`만 엣지 생성)
5. **`_docs` / `_claude` 경로** — 위키링크에 `_`가 있으면 Obsidian이 이탤릭으로 잘못 파싱할 수 있음 → `[[backend/apps/titanic/\_docs/ENTITY_RULE]]`처럼 백슬래시 이스케이프
6. **삭제된 `backend/_claude/`** — 더 이상 링크하지 않음. ERD·규칙은 `backend/apps/*/_docs/` 또는 `docs/Devops/Backend/` 사용

---

## 유지보수

- Groups 패널에서 그룹을 추가하면 `graph.json`이 덮어써질 수 있음
- 루트 허브가 사라지면 `search`에 `path:/^cursorrules\.md$/` 포함 여부 확인
