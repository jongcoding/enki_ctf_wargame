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

디렉토리 이름은 `<category>-<name>` 형식 (예: `web-sealed-board`, `web-cache-oracle`)

```yaml
# info.yaml
name: <문제 이름>
category: <카테고리 소문자> (web, pwn, rev, crypto, ai, misc 등)
description: |+
  문제 설명

  문제 설명 2
```

내부 설계용 메타 (DESIGN.md에 기록):
```yaml
difficulty: hell
flag: FLAG{<랜덤 생성>}
author: <출제자 이름>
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
- **화이트박스 기준**: 소스를 다 봐도 genuinely hard한 실행 단계가 2개 이상인가?
- **참조 구현 보정**: 참가자가 참고할 수 있는 오픈소스가 있으면 난이도 하락 감안

**배포 모드 설계** (ShareBox 교훈):
- **단일팀**: docker-compose 원클릭 배포
- **멀티팀**: 팀별 격리 방식 결정 (per-team NS vs per-team 컨테이너)
  - 오염 방지: NS 파괴 없이 풀 수 있는 구조인가?
  - 리소스 제한: ResourceQuota, LimitRange 필요 여부
  - 자동 정리: zombie pod/PV cleanup
  - 가입 시스템: 팀 등록 시 환경 자동 생성
- **대회 플랫폼**: Dreamhack/CTFd 호환성
  - Firecracker 커널 제약 (cifs, iptables, vxlan, cgroup)
  - allow_outgoing 여부
  - 이미지 pre-download (skopeo)

### 3. 출력 파일

다음 파일들을 생성하라:

#### info.yaml (`challenges/<category>-<name>/info.yaml`)
```yaml
name: <문제 이름>
category: <카테고리 소문자>
description: |+
  <출제 지문 — 참가자에게 보이는 문제 설명>
```

#### README.md (`challenges/<category>-<name>/README.md`)

아래 형식을 **반드시** 따른다:

```markdown
# [챌린지 이름]

## 출제자
<출제자 이름>

## 문제 세팅 방법
<로컬/서버 실행 방법, docker compose 명령어, 접속 URL 등>

## 출제 지문
<참가자에게 보이는 문제 설명/스토리>
<접속 URL>

## 문제 풀이

### 1) 문제 요약
<취약점 및 환경 요약>

### 2) 공격 핵심 아이디어
<핵심 취약점과 원리 상세 설명>

### 3) 실제 공격 흐름
<Step 1, Step 2, ... 단계별 풀이>

### 4) 실행 절차
<exploit 실행 방법, 명령어>

### 5) 정리
<문제의 의의, 교훈>

## 플래그
`FLAG{...}`
```

#### DESIGN.md (`challenges/<category>-<name>/prob/for_organizer/DESIGN.md`)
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
