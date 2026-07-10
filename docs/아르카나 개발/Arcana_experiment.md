# 신약 개발 AI 플랫폼 기획 제안: Dry lab to Wet lab Report

[cite_start]**목표:** 컴퓨터(Dry lab)와 실험실(Wet lab) 사이의 '죽음의 계곡(Valley of Death)'을 이어주는 통역사이자 오케스트레이터 역할의 AI 플랫폼 구축[cite: 161].
[cite_start]**방향:** 구조 기반 단백질 디자인 및 컴퓨터 기반 신약 개발(CADD) 도메인 지식을 활용한 '바이브 코딩(Vibe Coding)' 기반 파이프라인 설계[cite: 162].

---

## 1. 플랫폼의 핵심 가치 (Core Value)

* [cite_start]자연어 기반 파이프라인 설계 (Vibe Coding): 복잡한 코딩 없이 프롬프트만으로 전체 파이프라인을 생성합니다[cite: 164].
* [cite_start]Dry-Wet 언어의 통역사: 컴퓨터 생물학자의 데이터(PDB 파일, MD 시뮬레이션 결과 등)를 바탕으로, 벤치 연구자가 바로 실행할 수 있는 실험 프로토콜(SOP)을 출력합니다[cite: 165].
* [cite_start]오케스트레이터(설계자) 역할: 무거운 연산을 직접 구동하여 하드웨어(VRAM 등) 한계에 부딪히는 대신, 클러스터/클라우드에서 바로 실행할 수 있는 실행 스크립트와 매뉴얼을 생성하는 유연한 설계자로 기능합니다[cite: 166].

---

## 2. 모델 구조 및 파이프라인

* [cite_start]전체 과정은 무거운 로컬 연산 없이 프롬프트 엔지니어링과 LLM의 추론 능력에 집중하도록 설계되었습니다[cite: 167].
* [cite_start]Input (프로젝트 정의): 타겟, 모달리티(저분자 등), 제약 조건(Heavy atom 수, 실험 규모 등) 설정[cite: 168].
* [cite_start]Process 1 (Methodology): 거시적 연구 설계 (In silico 디자인 전략, 실험 검증 전략, 후보군 깔때기 예측)[cite: 169].
* [cite_start]Process 2 (Protocol): 미시적 실행 매뉴얼 (In silico 환경 구축 및 실행 스크립트 생성, 실험 프로토콜/SOP 출력)[cite: 170].

---

## 3. 타겟 모달리티 선정 및 기술적 전략

* [cite_start]MVP(최소 기능 제품) 구현을 위해 플랫폼의 첫 번째 타겟 모달리티는 **'저분자 화합물(Small Molecule) 최적화'**로 확정되었습니다[cite: 171].

### 타겟 선정 사유 (하드웨어 제약 극복)

* [cite_start]De novo 단백질 디자인의 한계: AlphaFold3, Rosetta 등의 툴은 고성능 외장 GPU와 대용량 VRAM이 필수적입니다[cite: 172]. [cite_start]8GB 수준의 VRAM으로는 의미 있는 크기의 타겟 단백질을 다룰 때 'Out of Memory (OOM)' 에러가 발생할 확률이 매우 높습니다[cite: 173].
* [cite_start]저분자 화합물 최적화의 이점: 화합물 구조 분석에 필수적인 RDKit은 CPU 친화적이서 가볍고 빠르게 동작합니다[cite: 174]. [cite_start]32GB의 넉넉한 시스템 RAM을 활용하면 방대한 화합물 데이터베이스 필터링 시 메모리 부족 현상 없이 대규모 데이터를 핸들링할 수 있습니다[cite: 175].

---

## 4. Arcana — 에이전트 시스템 설계서

* [cite_start]위의 기획을 바탕으로 신화 기반의 에이전트 아키텍처(Arcana)를 재정의했습니다[cite: 176].
* [cite_start]각 에이전트는 고유한 역할을 수행하며 Minerva의 감독 아래 하나의 파이프라인으로 통합됩니다[cite: 177].

### 🜂 Agent 1 — Hermes (헤르메스) | Project Initializer (Input)

* [cite_start]복잡한 생물학적 타겟과 사용자의 현실적 제약을 시스템의 언어로 번역하는 전령[cite: 178].
* [cite_start]사용자의 연구 목표(Target, Modality)와 제약 조건(Heavy atom 수, 실험 규모 등)을 수집하여 구조화[cite: 179].
* [cite_start]외부 데이터베이스(PDB 등)를 조회하여 기존 구조 정보, 결합 포켓, 돌연변이 정보를 요약[cite: 180].

### 🜁 Agent 2 — Chiron (케이론) | Methodology Strategist (Process 1)

* [cite_start]현실 세계의 실험적 한계를 이해하고 낭비 없는 연구 청사진(Blueprint)을 짜는 지혜의 현자[cite: 182].
* [cite_start]Hermes가 전달한 브리프를 바탕으로 거시적인 Dry/Wet lab 연구 방법론 설계[cite: 183].
* [cite_start]In silico 디자인 전략과 Wet lab 실험 검증(SPR, 세포 분석 등) 전략 수립[cite: 184].
* [cite_start]스크리닝부터 최종 검증까지 살아남을 예상 후보군 수(Funneling) 예측[cite: 185].

### 𓁢 Agent 3 — Thoth (토트) | Protocol Generator (Process 2)

* [cite_start]바이브 코딩(Vibe Coding)의 핵심 엔진으로, 추상적 계획을 실행 가능한 코드로 구현하는 기록자[cite: 186].
* [cite_start]Chiron의 방법론을 연구자가 즉시 사용할 수 있는 미시적 실행 매뉴얼(Protocol)로 변환[cite: 187].
* [cite_start]클러스터/클라우드용 MD 시뮬레이션 스크립트 및 RDKit 데이터 분석 Jupyter Notebook 자동 생성[cite: 188].
* [cite_start]Wet lab 연구자를 위한 상세한 SOP(표준 작업 지침서) 작성[cite: 189].

### 🜃 Agent 4 — Minerva (미네르바) | Orchestrator & Validator

* [cite_start]모든 과정이 무거운 로컬 연산 없이 완벽하게 조율되도록 감독하는 총사령관[cite: 190].
* [cite_start]전체 Dry에서 Wet으로 이어지는 파이프라인의 오케스트레이션[cite: 191].
* [cite_start]Thoth가 생성한 코드의 실행 가능성 및 Wet Lab 프로토콜의 환각(Hallucination) 위험 평가[cite: 192].
* [cite_start]최종 승인된 데이터를 대시보드 또는 PDF 리포트 형태로 패키징하여 사용자에게 전달[cite: 193].