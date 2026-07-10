# Titanic API 프로젝트 가이드 (Cursor AI 참조용)

본 문서는 프로젝트의 초기 상태와 핵심 구조를 Cursor AI가 학습하고 기억하도록 돕기 위해 작성되었습니다.

## 1. 프로젝트 개요
이 프로젝트는 FastAPI를 기반으로 한 Titanic 데이터 관리 API입니다. 메인 엔트리포인트는 `james.py`이며, 데이터 처리 로직은 `apps.titanic.app.walter` 모듈에서 관리합니다.

## 2. 파일 구조 (Core)
```text
project_root/
├── james.py               # FastAPI 앱 초기화 및 라우팅 (Main)
└── apps/
    └── titanic/
        └── app/
            └── walter.py  # Walter 클래스 및 데이터 로직 포함