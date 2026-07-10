# Backend (FastAPI)

상위: [[root-cursorrules]]

## Obsidian 그래프

- [[root-cursorrules]]
- [[titanic-cursorrules]]
- [[project-design-cursorrules]]
- [[protein-design-cursorrules]]
- [[msa-generation-cursorrules]]
- [[evolution-analysis-cursorrules]]
- [[silicon-valley-cursorrules]]

## 진입점

- [[root-cursorrules]] — 영역별 분기
- [`docs/Devops/Backend/ENTITY_RULE.md`](../docs/Devops/Backend/ENTITY_RULE.md)
- [`CLAUDE.md`](../CLAUDE.md), [`AGENTS.md`](../AGENTS.md)

## 앱별 규칙

| 앱 | 규칙 |
|----|------|
| titanic | [[titanic-cursorrules]] |
| project_design | [[project-design-cursorrules]] |
| protein_design | [[protein-design-cursorrules]] |
| msa_generation | [[msa-generation-cursorrules]] |
| evolution_analysis | [[evolution-analysis-cursorrules]] |
| silicon_valley | [[silicon-valley-cursorrules]] |

## 경로·import

- `backend/main.py`가 `sys.path`에 `backend/`와 `backend/apps/`를 넣는다.
- **앱 등록:** `from apps.<app>.…`
- **앱 내부:** `titanic.*` 등 앱 루트 패키지명
- **공유 코어:** `core.matrix.*`
- **`from backend.…` 금지** — Docker·로컬 모두 `titanic.*` / `core.*`만 사용 (`backend.main` import 불가)

## Inbound API 디렉터리 (hexagonal 스캐폴딩)

새 앱·기능 추가 시 FastAPI 라우터는 **`adapter/inbound/api/routers/`** 에 둔다. `v1/` 디렉터리명은 사용하지 않는다.

```
adapter/inbound/api/
  routers/          # *_router.py
  schemas/          # Pydantic
  mappers/          # schema ↔ dto (선택)
  router_registry.py
```

`router_registry.py`에서 `from .routers.<name>_router import …` 로 등록한다.

## Port · UseCase — `async` 붙일까?

**I/O-bound만 `async def`. CPU-bound는 `def`.**

| 성격 | 예 | Port / UseCase |
|------|-----|----------------|
| I/O-bound | DB, HTTP, LLM, 파일 | `async def` |
| CPU-bound | Kiwi·sklearn·순수 연산 | `def` |

- CPU 작업에 `async def`를 붙이지 않는다 — 코루틴만 되고 이벤트 루프는 그대로 막힌다.
- 같은 UseCase 안에서 **둘 다 허용**한다. (예: `analyze_intent` = `def`, `introduce_myself` = `async def`)
- Kiwi 등이 무거워 루프 블로킹이 문제면 Port를 `async`로 바꾸지 말고, **호출 측(router·interactor)** 에서 `await asyncio.to_thread(use_case.analyze_intent, question)` 사용.

```python
# app/ports/input/ — 패턴 예 (titanic AndrewsArchitect)
@abstractmethod
def analyze_intent(self, question: str) -> dict[str, Any]: ...

@abstractmethod
async def introduce_myself(self, schema: ...) -> ...: ...
```

## 검증

- `uvicorn main:app --reload` (`backend/`에서)
