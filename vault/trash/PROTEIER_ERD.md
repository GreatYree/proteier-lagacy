# Proteier ERD (현행)

관련: [[backend/cursorrules]] · [[backend/apps/titanic/\_docs/ENTITY_RULE]] · [[backend/apps/protein_design/\_docs/PROTEIER_ERD]]

`backend/apps` · `init_db` 대상 **11개 테이블** ORM 엔티티 관계도.

**기준 코드:** [`../../../backend/apps/database.py`](../../../backend/apps/database.py) · `*/app/models/*_entity.py`  
**갱신:** Discovery `article_discovery_searches` 단일 테이블 + `matches` JSON · Workflow `discovery_search_id` + `article_id`

| 관련 문서 |
|-----------|
| [ENTITY_RULE.md](./ENTITY_RULE.md) — PK `id` |
| [BACKEND_APPS_ERD.md](./BACKEND_APPS_ERD.md) — Titanic 포함 13엔티티 |

---

## 1. 테이블 목록 (11)

| # | 모듈 | ORM 클래스 | 테이블 | 역할 |
|---|------|-----------|--------|------|
| 1 | secom | `User` | `users` | 일반 회원 |
| 2 | secom | `Admin` | `admins` | 관리자 |
| 3 | secom | `UserLogin` | `user_login` | 회원 로그인 이력 |
| 4 | secom | `AdminLogin` | `admin_login` | 관리자 로그인 이력 |
| 5 | project_design | `Article` | `articles` | 논문 등록(검색 풀) |
| 6 | project_design | `ArticleDiscoverySearch` | `article_discovery_searches` | Discovery 검색 1회 + **matches** |
| 7 | project_design | `WorkflowStepDefinition` | `workflow_step_definitions` | Workflow 단계 사전 |
| 8 | project_design | `ResearchPlanningStepInstance` | `research_planning_step_instances` | 검색×논문×단계 |
| 9 | project_design | `WorkflowStepDeliverable` | `workflow_step_deliverables` | Deliverable 행 |
| 10 | protein_design | `ProteinSequenceSubmission` | `protein_sequence_submissions` | 단백질 서열 제출 |
| 11 | protein_design | `ProteinSubmissionAnalysis` | `protein_submission_analyses` | 제출×분석 1:1 |

**제거됨 (통합):** `article_discovery_search_results` → `article_discovery_searches.matches` JSON.

---

## 2. 키 범례

| 표기 | 의미 |
|------|------|
| **PK** | 기본키 `id` (autoincrement) |
| **FK** | 외래키 |
| **UK** | 단일 컬럼 유일 |
| **UKC** | 복합 유일 — Mermaid 미지원, §6 표 |
| **IX** | 비유일 인덱스 — §6 표 |
| **JSON** | PostgreSQL JSON 컬럼 (DB FK 없음, 논리 참조) |

**Mermaid:** `int id PK` · `int user_id FK` (따옴표로 키 감싸지 않음).

**`users` 컬럼 주의**

| 컬럼 | 의미 |
|------|------|
| `users.id` | DB PK (int) |
| `users.user_id` | 비즈니스 로그인 ID (varchar UK) |
| 자식 `articles.user_id` 등 | **`users.id` FK** (int) — 문자열 `users.user_id` 아님 |

---

## 3. 테이블별 키·인덱스 (요약)

| 테이블 | PK | UK / UKC | FK |
|--------|-----|----------|-----|
| `users` | `id` | `user_id`, `email` | — |
| `admins` | `id` | `user_id`, `email` | — |
| `user_login` | `id` | — | 논리 `users.user_id` |
| `admin_login` | `id` | — | 논리 `admins.user_id` |
| `articles` | `id` | — | `user_id` → `users.id` |
| `article_discovery_searches` | `id` | — | `user_id` → `users.id` |
| `workflow_step_definitions` | `id` | `step_slug` | — |
| `research_planning_step_instances` | `id` | UKC `(discovery_search_id, article_id, step_slug)` | `discovery_search_id`, `article_id`, `step_slug` |
| `workflow_step_deliverables` | `id` | UKC `(step_instance_id, line_order)` | `step_instance_id` |
| `protein_sequence_submissions` | `id` | — | `user_id` → `users.id` |
| `protein_submission_analyses` | `id` | `submission_id` | `submission_id` → submissions |

---

## 4. Discovery · Workflow 구조 (통합 후)

```text
users
  │
  ├── articles  (등록 논문 풀 — Discovery가 ILIKE 검색)
  │
  └── article_discovery_searches
        │  query, search_scope, searched_at
        │  matches: [ { "article_id": 3, "rank": 1 }, ... ]   ← 0~N건, JSON
        │
        └── research_planning_step_instances
              │  FK discovery_search_id + article_id  (검색·논문 쌍)
              │  FK step_slug → workflow_step_definitions
              └── workflow_step_deliverables
```

- **검색 1회 = `article_discovery_searches` 행 1개.** 매칭 논문은 **`matches` 배열** (별도 junction 테이블 없음).
- **Workflow**는 `(discovery_search_id, article_id)` 로 “그 검색에서 고른 논문”을 가리킨다.
- `articles`와 `article_discovery_searches` 사이 **물리 FK 없음** — `matches[].article_id`가 논리적으로 `articles.id` 참조.

### `matches` JSON 스키마

```json
[
  { "article_id": 12, "rank": 1 },
  { "article_id": 5, "rank": 2 }
]
```

| 경우 | `matches` |
|------|-------------|
| 일치 0건 | `[]` |
| 1건 | 요소 1개 |
| N건 | 요소 N개 (`rank` 1부터) |

---

## 5. Mermaid ERD (모듈별 · 컬럼·키 표시)

> 관계선에 나온 테이블은 반드시 `{ }` 블록 포함. §5.5는 전체 11테이블.

### 5.1 secom

```mermaid
erDiagram
    USERS {
        int id PK
        string user_id UK
        string email UK
        string nickname
        string password_hash
    }
    ADMINS {
        int id PK
        string user_id UK
        string email UK
        string nickname
        string password_hash
    }
    USER_LOGIN {
        int id PK
        string user_id
        string logged_in_at
    }
    ADMIN_LOGIN {
        int id PK
        string user_id
        string logged_in_at
    }
    USERS ||--o{ USER_LOGIN : audit
    ADMINS ||--o{ ADMIN_LOGIN : audit
```

### 5.2 project_design — Articles · Discovery

```mermaid
erDiagram
    USERS {
        int id PK
        string user_id UK
    }
    ARTICLES {
        int id PK
        int user_id FK
        string title
        string author
        date published_on
        string journal
        string category
    }
    ARTICLE_DISCOVERY_SEARCHES {
        int id PK
        int user_id FK
        string search_scope
        string query
        string searched_at
        string matches
    }
    USERS ||--o{ ARTICLES : owns
    USERS ||--o{ ARTICLE_DISCOVERY_SEARCHES : runs
```

> `matches`는 JSON 배열. 항목 `article_id`는 논리적으로 `ARTICLES.id` (선 없음).

### 5.3 project_design — Workflow

```mermaid
erDiagram
    ARTICLE_DISCOVERY_SEARCHES {
        int id PK
        int user_id FK
        string matches
    }
    ARTICLES {
        int id PK
        int user_id FK
    }
    WORKFLOW_STEP_DEFINITIONS {
        int id PK
        string step_slug UK
        int step_order
        string default_title
    }
    RESEARCH_PLANNING_STEP_INSTANCES {
        int id PK
        int discovery_search_id FK
        int article_id FK
        string step_slug FK
        string summary
        string agent_notes
        string created_at
        string updated_at
    }
    WORKFLOW_STEP_DELIVERABLES {
        int id PK
        int step_instance_id FK
        int line_order
        string deliverable_text
    }
    ARTICLE_DISCOVERY_SEARCHES ||--o{ RESEARCH_PLANNING_STEP_INSTANCES : search_id
    ARTICLES ||--o{ RESEARCH_PLANNING_STEP_INSTANCES : article_id
    WORKFLOW_STEP_DEFINITIONS ||--o{ RESEARCH_PLANNING_STEP_INSTANCES : step_slug
    RESEARCH_PLANNING_STEP_INSTANCES ||--o{ WORKFLOW_STEP_DELIVERABLES : instance_id
```

> UKC `(discovery_search_id, article_id, step_slug)` · `(step_instance_id, line_order)` → §6.

### 5.4 protein_design

```mermaid
erDiagram
    USERS {
        int id PK
        string user_id UK
    }
    PROTEIN_SEQUENCE_SUBMISSIONS {
        int id PK
        int user_id FK
        string submitted_at
        string sequence
    }
    PROTEIN_SUBMISSION_ANALYSES {
        int id PK
        int submission_id FK UK
        float mean_plddt
        string model_name
        string analyzed_at
    }
    USERS ||--o{ PROTEIN_SEQUENCE_SUBMISSIONS : submits
    PROTEIN_SEQUENCE_SUBMISSIONS ||--o| PROTEIN_SUBMISSION_ANALYSES : submission_id
```

### 5.5 전체 관계 맵 (11테이블 · 컬럼·키)

```mermaid
erDiagram
    USERS {
        int id PK
        string user_id UK
        string email UK
        string nickname
        string password_hash
    }
    ADMINS {
        int id PK
        string user_id UK
        string email UK
        string nickname
        string password_hash
    }
    USER_LOGIN {
        int id PK
        string user_id
        string logged_in_at
    }
    ADMIN_LOGIN {
        int id PK
        string user_id
        string logged_in_at
    }
    ARTICLES {
        int id PK
        int user_id FK
        string title
        string author
        date published_on
        string journal
        string category
    }
    ARTICLE_DISCOVERY_SEARCHES {
        int id PK
        int user_id FK
        string search_scope
        string query
        string searched_at
        string matches
    }
    WORKFLOW_STEP_DEFINITIONS {
        int id PK
        string step_slug UK
        int step_order
        string default_title
    }
    RESEARCH_PLANNING_STEP_INSTANCES {
        int id PK
        int discovery_search_id FK
        int article_id FK
        string step_slug FK
        string summary
        string agent_notes
        string created_at
        string updated_at
    }
    WORKFLOW_STEP_DELIVERABLES {
        int id PK
        int step_instance_id FK
        int line_order
        string deliverable_text
    }
    PROTEIN_SEQUENCE_SUBMISSIONS {
        int id PK
        int user_id FK
        string submitted_at
        string sequence
    }
    PROTEIN_SUBMISSION_ANALYSES {
        int id PK
        int submission_id FK UK
        float mean_plddt
        string model_name
        string analyzed_at
    }
    USERS ||--o{ USER_LOGIN : audit
    ADMINS ||--o{ ADMIN_LOGIN : audit
    USERS ||--o{ ARTICLES : owns
    USERS ||--o{ ARTICLE_DISCOVERY_SEARCHES : runs
    USERS ||--o{ PROTEIN_SEQUENCE_SUBMISSIONS : submits
    ARTICLE_DISCOVERY_SEARCHES ||--o{ RESEARCH_PLANNING_STEP_INSTANCES : search_id
    ARTICLES ||--o{ RESEARCH_PLANNING_STEP_INSTANCES : article_id
    WORKFLOW_STEP_DEFINITIONS ||--o{ RESEARCH_PLANNING_STEP_INSTANCES : step_slug
    RESEARCH_PLANNING_STEP_INSTANCES ||--o{ WORKFLOW_STEP_DELIVERABLES : instance_id
    PROTEIN_SEQUENCE_SUBMISSIONS ||--o| PROTEIN_SUBMISSION_ANALYSES : submission_id
```

---

## 6. 엔티티 컬럼 상세 (정본)

### `users`

| 컬럼 | 타입 | 키 | 비고 |
|------|------|-----|------|
| `id` | int | **PK** | autoincrement |
| `user_id` | varchar(64) | **UK**, IX | 비즈니스 로그인 ID · API `X-User-Id` |
| `email` | varchar(255) | **UK**, IX | |
| `nickname` | varchar(128) | | |
| `password_hash` | varchar(255) | | |

### `admins`

| 컬럼 | 타입 | 키 | 비고 |
|------|------|-----|------|
| `id` | int | **PK** | |
| `user_id` | varchar(64) | **UK**, IX | |
| `email` | varchar(255) | **UK**, IX | |
| `nickname` | varchar(128) | | |
| `password_hash` | varchar(255) | | |

### `user_login` · `admin_login`

| 컬럼 | 타입 | 키 | 비고 |
|------|------|-----|------|
| `id` | int | **PK** | |
| `user_id` | varchar(64) | IX | FK 없음, 비즈니스 ID 복사 |
| `logged_in_at` | timestamptz | | |

### `articles`

| 컬럼 | 타입 | 키 | 비고 |
|------|------|-----|------|
| `id` | int | **PK** | |
| `user_id` | int | **FK**, IX | → `users.id` RESTRICT |
| `title` | varchar(512) | | |
| `author` | varchar(255) | | |
| `published_on` | date | | |
| `journal` | varchar(512) | | |
| `category` | varchar(255) | | |

### `article_discovery_searches`

| 컬럼 | 타입 | 키 | 비고 |
|------|------|-----|------|
| `id` | int | **PK** | |
| `user_id` | int | **FK**, IX | → `users.id` RESTRICT |
| `search_scope` | varchar(64) | IX | 예: `combined_chain` |
| `query` | text | | 감사용 쿼리 문자열 |
| `searched_at` | timestamptz | | |
| `matches` | json | | `[{"article_id": int, "rank": int}, ...]` |

### `workflow_step_definitions`

| 컬럼 | 타입 | 키 | 비고 |
|------|------|-----|------|
| `id` | int | **PK** | |
| `step_slug` | varchar(64) | **UK**, IX | 시드 4행 |
| `step_order` | int | | |
| `default_title` | varchar(255) | | |

| step_slug | step_order |
|-----------|------------|
| `source-and-query-setup` | 1 |
| `crawl-and-ingest` | 2 |
| `target-shortlist` | 3 |
| `research-plan-draft` | 4 |

### `research_planning_step_instances`

| 컬럼 | 타입 | 키 | 비고 |
|------|------|-----|------|
| `id` | int | **PK** | |
| `discovery_search_id` | int | **FK**, IX | → `article_discovery_searches.id` CASCADE |
| `article_id` | int | **FK**, IX | → `articles.id` CASCADE · `matches`에 있어야 함 |
| `step_slug` | varchar(64) | **FK**, IX | → `workflow_step_definitions.step_slug` |
| `summary` | text | | |
| `agent_notes` | text | | |
| `created_at` | timestamptz | | |
| `updated_at` | timestamptz | | |
| *(제약)* | | **UKC** | `(discovery_search_id, article_id, step_slug)` |

### `workflow_step_deliverables`

| 컬럼 | 타입 | 키 | 비고 |
|------|------|-----|------|
| `id` | int | **PK** | |
| `step_instance_id` | int | **FK**, IX | → `research_planning_step_instances.id` CASCADE |
| `line_order` | int | | |
| `deliverable_text` | varchar(512) | | |
| *(제약)* | | **UKC** | `(step_instance_id, line_order)` |

### `protein_sequence_submissions` · `protein_submission_analyses`

| 테이블 | 주요 FK |
|--------|---------|
| `protein_sequence_submissions` | `user_id` → `users.id` RESTRICT |
| `protein_submission_analyses` | `submission_id` → submissions UK 1:1 CASCADE |

---

## 7. 물리 FK · CASCADE

| 부모 | 자식 | FK | ON DELETE |
|------|------|-----|-----------|
| `users` | `articles` | `user_id` | RESTRICT |
| `users` | `article_discovery_searches` | `user_id` | RESTRICT |
| `users` | `protein_sequence_submissions` | `user_id` | RESTRICT |
| `article_discovery_searches` | `research_planning_step_instances` | `discovery_search_id` | CASCADE |
| `articles` | `research_planning_step_instances` | `article_id` | CASCADE |
| `workflow_step_definitions` | `research_planning_step_instances` | `step_slug` | — |
| `research_planning_step_instances` | `workflow_step_deliverables` | `step_instance_id` | CASCADE |
| `protein_sequence_submissions` | `protein_submission_analyses` | `submission_id` | CASCADE |

**논리 참조 (FK 없음):** `matches[].article_id` → `articles.id` · `user_login.user_id` → `users.user_id`

---

## 8. API · 인증

| API | 메서드 | 쓰기 테이블 |
|-----|--------|-------------|
| `/signup`, `/login` | POST | `users`, `user_login` |
| `/article/articles` | POST | `articles` |
| `/article/discovery-searches` | POST | `article_discovery_searches` (`matches` 포함) |
| `/article/research-planning-workflows` | GET, POST | `research_planning_step_instances`, `workflow_step_deliverables` |
| `/protein-design/sequence-submissions` | POST | `protein_sequence_submissions`, `protein_submission_analyses` |

**Discovery 응답 (논문 1건 예):** `discovery_search_id`, `article_id`, `rank`, 논문 필드.

**Workflow 요청:** `discovery_search_id`, `article_id`, `step_slug`, …

**인증:** `X-User-Id` = `users.user_id` → DB에는 `users.id` FK 저장.

---

## 9. 엔티티 ↔ 파일

| 테이블 | 파일 (`backend/apps/`) |
|--------|-------------------------|
| `users` | `secom/app/models/user_entity.py` |
| `admins` | `secom/app/models/admin_entity.py` |
| `user_login` | `secom/app/models/user_login_entity.py` |
| `admin_login` | `secom/app/models/admin_login_entity.py` |
| `articles` | `project_design/app/models/article_entity.py` |
| `article_discovery_searches` | `project_design/app/models/article_discovery_search_entity.py` |
| `workflow_step_definitions` | `project_design/app/models/workflow_step_definition_entity.py` |
| `research_planning_step_instances` | `project_design/app/models/research_planning_step_instance_entity.py` |
| `workflow_step_deliverables` | `project_design/app/models/workflow_step_deliverable_entity.py` |
| `protein_sequence_submissions` | `protein_design/app/models/protein_sequence_submission_entity.py` |
| `protein_submission_analyses` | `protein_design/app/models/protein_submission_analysis_entity.py` |

시드: `project_design/app/models/workflow_step_definitions_data.py`

---

## 10. 개발 DB 초기화

Discovery 통합·Workflow FK 변경 후:

```sql
DROP TABLE IF EXISTS workflow_step_deliverables;
DROP TABLE IF EXISTS research_planning_step_instances;
DROP TABLE IF EXISTS workflow_step_definitions;
DROP TABLE IF EXISTS article_discovery_search_results;
DROP TABLE IF EXISTS protein_submission_analyses;
DROP TABLE IF EXISTS protein_sequence_submissions;
DROP TABLE IF EXISTS article_discovery_searches;
DROP TABLE IF EXISTS articles;
```

API 재시작 → `init_db` → Workflow API 최초 호출 시 **단계 정의 4행 시드**.

`article_discovery_searches`에 **`matches` JSON 컬럼**이 있어야 한다. 구 테이블에 컬럼이 없으면 `DROP` 후 재생성.
