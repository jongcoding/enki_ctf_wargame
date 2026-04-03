---
name: ctf-gen
description: "주제를 던지면 스펙 원문 직접 읽기/구현 소스 감사/패치 갭 역분석/PoC 가설 검증으로 zero-day급 취약점 클래스를 도출하고, hell 난이도 CTF 문제를 풀 파이프라인으로 자동 생성."
user_invocable: true
argument: "<theme> [--style white-box|black-box|hybrid] [--env single|bot|internal|full] [--lang node|python] [--constraints \"...\"]"
---

# CTF Challenge Generator (0-day Research Pipeline)

사용자가 제공한 주제(theme)를 기반으로, **스펙 원문 감사 → 구현 소스 분석 → 패치 갭 역분석 → PoC 가설 검증**의
증거 기반 zero-day 발굴 파이프라인을 실행하여 hell 난이도 웹해킹 CTF 문제를 자동 생성한다.

## 입력 파싱

사용자 입력에서 다음 변수를 추출하라:
- `theme`: 첫 번째 인자 (필수)
- `style`: `--style` 값 (기본: white-box)
- `env`: `--env` 값 (기본: full)
- `lang`: `--lang` 값 (기본: node)
- `constraints`: `--constraints` 값 (기본: "PortSwigger Top 10 전형 문제 제외")

## 실행 파이프라인

다음 7단계를 순서대로 실행하라. 각 단계의 상세 프롬프트는 `prompts/` 디렉토리에 있다.

---

### PHASE 0: Discover (공격 표면 정밀 정찰 + 스펙/소스 감사) ★ 핵심 단계
`prompts/00-discover.md`를 읽고 해당 프롬프트의 지시에 따라 실행하라.

이 단계가 전체 파이프라인의 품질을 결정한다. **증거 기반 발굴**이 핵심이다.

**6개 레이어 순차 실행**:
1. **공격 표면 매핑 + 스펙 URL 수집**: theme의 전체 API/기능/정책 구조화 + 분석할 스펙 특정
2. **스펙 원문 정밀 감사**: WebFetch로 스펙 원문 직접 읽고 갭 식별 (원문 인용 필수)
3. **구현 소스코드 직접 분석**: GitHub에서 소스 직접 읽고 차이 확인 (코드 인용 필수)
4. **패치 갭 분석**: 보안 패치 diff 직접 읽고 우회 경로/변종 탐색
5. **교차 기능 엣지케이스 합성**: Layer 2-4 결과를 조합하여 새 공격 프리미티브 도출
6. **실험 검증 + 신규성 확정** ★★ 가장 중요:
   - PoC를 **직접 실행**하여 동작 확인 (스케치가 아닌 실행 결과)
   - **신규성 검증 루프**: 검색 3라운드로 기존 보고 없는지 확인
   - 실험 실패 또는 기보고 → 후보 제거 → Layer 1-5로 돌아가 재탐색

**도구 사용**:
- WebSearch: 스펙 URL, 버그 트래커, 패치 커밋 검색, **신규성 검증 검색**
- WebFetch: 스펙 원문, 소스코드(GitHub raw), 패치 diff **직접 읽기**
- Bash: **PoC 실행**, Docker/k3s 환경 구축, 실험 수행
- Agent(Explore): 관련 오픈소스 코드 심층 분석

**품질 기준**: 실험 확인된 PoC 1개+ 필수, 신규성 검증 통과 1개+ 필수
**이 단계의 시간 배분**: 전체의 50% 이상 할애 (Layer 6에 최소 20%)

---

### PHASE 1: Research (교차 검증 + PoC 가설 생성 + 심화 조사)
`prompts/01-research.md`를 읽고 해당 프롬프트의 지시에 따라 실행하라.

Phase 0에서 **실험 확인 + 신규성 검증을 통과한** 후보를 심화:
- **변종 탐색**: 같은 메커니즘의 다른 경로/조건에서 추가 실험
- **신규성 2차 검증**: 악마의 대변인 관점에서 "정말 기존에 없는가?" 재확인
- **exploit 체인 설계**: 프리미티브 → flag까지 5단계+ 체인 구성
- **합성 환경 계획**: CTF 전용 환경에서 재현 방법 설계

**신규성 2차 검증에서 기보고 판명 → 즉시 제거** → Phase 0으로 돌아가 재발굴.
Novel/Variant 확정된 후보만 Phase 2로 전달.

---

### PHASE 2: Evaluate (평가)
`prompts/02-evaluate.md`를 읽고 해당 프롬프트의 지시에 따라 실행하라.
- **12개 기준** 스코어링 — Tier 1(실험확인×5 + 신규성×5 + 패치갭×3)이 총점의 48%
- **실험 미확인 또는 기보고된 후보는 총점 무관 탈락**
- Novel하지만 구현이 어려운 후보가 선택되도록 변환용이성 가중치 최소(×1)
- TOP 3 최종 추천 → 사용자 선택

---

### PHASE 3: Design (설계)
`prompts/03-design.md`를 읽고 해당 프롬프트의 지시에 따라 실행하라.
- 선택된 후보를 CTF 문제로 상세 설계
- `challenges/<category>-<name>/README.md` 생성 (출제자/세팅/지문/풀이/플래그)
- `challenges/<category>-<name>/info.yaml` 생성 (자동화용 메타데이터)
- `challenges/<category>-<name>/prob/for_organizer/DESIGN.md` 생성 (내부 설계 문서)

---

### PHASE 4: Generate (코드 생성)
`prompts/04-generate.md`를 읽고 해당 프롬프트의 지시에 따라 실행하라.
- `templates/`의 기본 템플릿을 기반으로 소스코드 생성
- 문제 웹앱, admin bot, 내부 서비스 코드를 `prob/for_organizer/`에 작성
- HTML/CSS/JS는 `prob/for_organizer/src/app/templates/`에 분리
- k8s 매니페스트 및 docker-compose.yml 생성
- exploit 디렉토리에 솔버 스크립트(solver.py) 작성
- 참가자 배포 파일을 `prob/for_user/`에 배치

---

### PHASE 5: Deploy (배포)
`prompts/05-deploy.md`를 읽고 해당 프롬프트의 지시에 따라 실행하라.
- Docker 이미지 빌드
- docker-compose로 로컬 테스트 환경 구동
- (k8s 클러스터 있을 경우) k8s 배포

---

### PHASE 6: Verify (검증)
`prompts/06-verify.md`를 읽고 해당 프롬프트의 지시에 따라 실행하라.
- 서비스 정상 동작 확인
- solve.py 실행하여 플래그 획득 검증
- 실패 시 PHASE 4로 돌아가 수정

---

## 파이프라인 흐름도

```
[사용자: /ctf-gen <theme>]
         │
         ▼
┌─────────────────────────────────────┐
│ PHASE 0: Discover                    │
│ 스펙 갭 → 구현 차이 → 엣지케이스     │
│ → 신규 취약점 클래스 도출             │  ← 전체의 40%
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│ PHASE 1: Research                    │
│ 기존 연구 교차검증 + 2026 최신 조사   │
│ → 후보 10개 (신규성순 정렬)           │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│ PHASE 2: Evaluate                    │
│ 12개 기준 스코어링                    │
│ → TOP 3 제시 → 사용자 선택           │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│ PHASE 3: Design                      │
│ 선택된 후보 → CTF 문제 상세 설계      │
│ → DESIGN.md, README.md, SOLUTION.md  │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│ PHASE 4: Generate                    │
│ 소스코드 + k8s + 솔버 생성           │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│ PHASE 5: Deploy                      │
│ Docker 빌드 → 배포                   │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│ PHASE 6: Verify                      │
│ 솔버 실행 → 플래그 검증              │
│ 실패 시 → PHASE 4 재시도             │
└─────────────────────────────────────┘
```

## 산출물 체크리스트 (Challenge POT 형식)

파이프라인 완료 시 다음 파일이 모두 존재해야 한다:

```
challenges/<category>-<name>/
├── exploit/                    ✓ exploit 코드
│   └── solver.py               ✓ 자동 풀이
├── README.md                   ✓ 출제자/세팅/지문/풀이/플래그
├── info.yaml                   ✓ 자동화용 메타데이터
└── prob/
    ├── for_organizer/          ✓ 운영용 파일
    │   ├── DESIGN.md           ✓ 발굴 과정 + 리서치 + 설계
    │   ├── src/
    │   │   ├── app/            ✓ 메인 웹앱
    │   │   │   └── templates/  ✓ HTML/CSS/JS 템플릿
    │   │   ├── bot/            ✓ 관리자 봇 (env=bot|full)
    │   │   └── internal/       ✓ 내부 서비스 (env=internal|full)
    │   ├── k8s/                ✓ k8s 매니페스트
    │   └── docker-compose.yml  ✓ 로컬 실행용
    └── for_user/               ✓ 참가자 배포 파일 (optional)
```

## 핵심 원칙

1. **증거 기반 발굴**: 추측이 아닌 스펙 원문 인용, 소스 코드 인용, 패치 diff 분석에 기반
2. **산출물은 CTF 전용**: 발굴된 패턴은 합성(synthetic) 환경으로만 구현
3. **zero-day급 신규성**: 패치 갭 우회, 미보고 스펙 갭, 구현 차이 변종을 최우선으로 추구
4. **PoC 선행 검증**: 문제 설계 전에 최소 PoC 스케치로 동작 가능성을 확인
5. **소스 최소화**: 문제 핵심 코드는 100줄 이하
6. **힌트 비노출**: 소스코드에 취약점 암시하는 주석/변수명 금지
7. **플래그 형식**: `FLAG{...}` 고정
