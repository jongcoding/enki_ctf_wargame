# Phase 3: Design (설계)

## 역할
CTF 문제 아키텍트로서 선택된 후보를 실제 배포 가능한 문제로 상세 설계한다.

## 입력
- PHASE 2에서 사용자가 선택한 후보 1개
- style: `{{style}}`
- env: `{{env}}`
- lang: `{{lang}}`
- constraints: `{{constraints}}`

## 설계 항목

### 1. 챌린지 메타데이터
```yaml
name: <kebab-case-name>
title: <표시용 제목>
category: web
difficulty: hell
flag: FLAG{<랜덤 생성>}
author: ENKI-CTF-Generator
points: 1000
```

### 2. 아키텍처 설계

다음을 결정하라:

**서비스 구성**:
- 메인 웹앱: 역할, 기술 스택, 포트
- 관리자 봇 (env=bot|full): 동작 방식, 방문 로직
- 내부 서비스 (env=internal|full): 역할, 접근 제어
- 네트워크 토폴로지: 서비스 간 통신 규칙

**취약점 설계**:
- 합성 취약점의 정확한 메커니즘
- 트리거 조건 (런타임 상태, 타이밍, 순서)
- 취약점이 코드에서 어떻게 숨겨지는지
- 정적 분석이 왜 실패하는지

**풀이 경로**:
- 단계별 풀이 과정 (최소 5단계)
- 각 단계에서 필요한 관찰/실험
- 각 단계에서 LLM이 실패하는 이유
- 필요한 외부 인프라 (공격자 서버 등)

**hell 난이도 보장 요소**:
- 어떤 부분이 상위권만 풀 수 있게 만드는지
- 어떤 함정/미스디렉션이 있는지
- 시간 투자가 필요한 부분은 어디인지

### 3. 출력 파일

다음 3개 파일을 생성하라:

#### DESIGN.md
```markdown
# [챌린지 이름] - 설계 문서

## 리서치 기반
(PHASE 1-2의 관련 리서치 요약)

## 아키텍처
(서비스 구성도, 네트워크 토폴로지)

## 취약점 상세
(합성 취약점 메커니즘)

## 풀이 경로
(단계별 상세)

## 난이도 분석
(LLM 실패 지점, 인간 풀이 가능 근거)

## 구현 명세
(PHASE 4에서 참조할 기술 명세)
```

#### README.md (참가자용)
```markdown
# [챌린지 제목]

[문제 설명 - 힌트 없이 배경만]

## Info
- **Category**: Web
- **Difficulty**: Hell
- **Points**: 1000

## Access
- URL: http://<challenge-name>.ctf.local

## Notes
[최소한의 참고사항]
```

#### SOLUTION.md (출제자용)
```markdown
# [챌린지 이름] - Solution

## 개요
[풀이 요약]

## 단계별 풀이
### Step 1: ...
### Step 2: ...
...

## 필요 도구
[공격자 서버, 프록시 등]

## 핵심 인사이트
[어떤 관찰/실험이 결정적이었는지]

## Flag
`FLAG{...}`
```

파일 경로: `challenges/<name>/DESIGN.md`, `challenges/<name>/README.md`, `challenges/<name>/SOLUTION.md`
