# Frontend — UI 허브 (Obsidian)

Next.js 기반 **PROTEIER** 프론트엔드 지식 노트.  
코딩 규칙 **원본** 은 코드 트리 [[frontend/cursorrules]] (`cursorrules.md` = `.cursorrules`, vault `vault/frontend/cursorrules.md` 미러).

**상위:** [[vault/cloud.proteier/project-hub]] · [[backend/cursorrules]]

---

## 역할

Wet-Dry 연구 파이프라인을 사용자에게 보여 주는 **단일 웹 앱** (`frontend/`).

- 마케팅 랜딩 + Core Pipeline 상세 (`/#pipeline` → `/pipeline/<slug>`)
- Research Planning: 문헌 Discovery·워크플로
- Computational Design: 구조 시각화 + 단백질 설계 (LigandMPNN)
- Analysis Hub: 통합 분석·Mol* 뷰어

그래프 색: 🟠 `path:frontend/`

---

## 기술 스택

| 항목 | 내용 |
|------|------|
| Framework | Next.js 15 App Router |
| UI | shadcn/ui + Tailwind (`components/ui/`) |
| 도메인 컴포넌트 | `components/proteier/*` |
| 3D | Mol* (`molstar-pdb-viewer.tsx`) |
| 설정 | `lib/pipelines.ts` — pipeline slug·PDB ID·기능 플래그 |

---

## 주요 화면·파일

| 화면 | 경로·컴포넌트 |
|------|----------------|
| 홈 | `app/page.tsx`, `pipeline-section.tsx` |
| Pipeline 상세 | `app/pipeline/[slug]/page.tsx` |
| Research Planning | `research-planning-search-panel.tsx`, `research-planning-workflow-panel.tsx` |
| Computational Design | `computational-design-workspace.tsx` |
| Analysis Hub | `analysis-hub-workspace.tsx` |
| Titanic 데모 | `app/titanic/*` |
| 회원가입 | `app/signup/page.tsx` |

---

## Backend 연동

| UI 영역 | API Route (프론트) | Backend 앱 |
|---------|-------------------|------------|
| Discovery 검색 | `/api/article/discovery-searches` | project_design |
| Workflow | `/api/article/research-planning-workflows` | project_design |
| Article | `/api/article/articles` | project_design |
| Smith 채팅 | `/api/titanic/smith/chat` | titanic |
| LigandMPNN | `app/api/protein-design/...` | protein_design |

환경 변수: `FASTAPI_BASE_URL` → `http://backend:8000` (docker).

---

## 연결

| 문서 | 링크 |
|------|------|
| 코딩 규칙 | [[frontend/cursorrules]] |
| 프로젝트 허브 | [[vault/cloud.proteier/project-hub]] |
| Backend | [[backend/cursorrules]] |
| React 규칙 | [[frontend/\_claude/react_rules]] |

---
*Last Updated: 2026-06-15*
