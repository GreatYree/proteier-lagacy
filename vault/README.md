# Vault — PROTEIER 지식 허브

Obsidian 메모 루트. **코딩 규칙 원본은 코드 트리**에 두고, vault는 허브·미러(심볼릭 링크)만 둔다.

## 진입

- [[vault/cloud.proteier/project-hub]] — 프로젝트 전체 개요
- [[cursorrules]] — 에이전트 코딩 규칙 (루트, `cursorrules.md` = `.cursorrules` 동일 파일)
- [[vault/frontend/overview]] — Frontend UI 허브

## 심볼릭 링크 (코드 트리와 동일 파일)

| Vault | → 코드 트리 |
|-------|-------------|
| `vault/cloud.proteier/cursorrules.md` | `cursorrules.md` → `.cursorrules` |
| `vault/cloud.proteier/.cursorrules` | `.cursorrules` |
| `vault/backend/cursorrules.md` | `backend/cursorrules.md` |
| `vault/backend/.cursorrules` | `backend/.cursorrules` |
| `vault/frontend/cursorrules.md` | `frontend/cursorrules.md` |
| `vault/frontend/.cursorrules` | `frontend/.cursorrules` |

Titanic · Project Design · Protein Design `_docs`는 코드 트리 `backend/apps/<app>/_docs/`만 사용 (vault 미러 없음).

설정: `powershell -ExecutionPolicy Bypass -File scripts\link-cursor-rules.ps1`

- **에이전트** — `.cursorrules`
- **Obsidian** — `cursorrules.md` (`.cursorrules`와 심볼릭 링크, 동일 inode)
