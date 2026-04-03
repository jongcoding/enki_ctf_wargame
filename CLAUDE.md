# ENKI CTF Wargame Generator

## 프로젝트 개요
최신 웹 보안 연구 + 자체 취약점 패턴 발굴을 기반으로 hell 난이도 CTF 웹해킹 문제를 자동 생성하는 하네스.
`/ctf-gen <주제>` 스킬로 발굴 → 리서치 → 평가 → 설계 → 코드 생성 → k8s 배포 → 검증 풀 파이프라인 실행.

## 핵심 규칙

### 리서치 원칙 (증거 기반 zero-day 발굴)
- **증거 없는 추측 금지**: 스펙 원문 인용, 소스코드 인용, 패치 diff 분석 등 증거를 반드시 첨부
- **스펙 원문 직접 읽기**: WebFetch로 WHATWG/W3C/RFC 원문을 가져와서 SHOULD/MAY/undefined 동작 식별
- **구현 소스 직접 감사**: GitHub에서 Chromium/Firefox/Node.js 소스 파일을 직접 읽고 구현 차이 확인
- **패치 갭 역분석**: 보안 패치 diff를 읽고, 패치가 못 고친 인접 영역/우회 경로/변종을 탐색 (zero-day 핵심)
- **PoC 선행 설계**: 취약점 패턴마다 최소 PoC HTML/JS/CSS를 스케치하여 동작 가능성을 사전 검증
- 기존에 공개된 적 없는 신규 취약점 클래스(novel vulnerability class)를 도출하는 것이 최우선 목표
- 여러 기능/스펙의 교차점에서 발생하는 예측 불가능한 상호작용을 탐색

### 산출물 원칙
- 발굴된 취약점 패턴은 **반드시 CTF 전용 합성(synthetic) 환경으로만 구현**
- 실제 프로덕션 서비스에 그대로 적용 가능한 무기화된 exploit chain 작성 금지
- 특정 실제 제품의 특정 버전을 타겟팅하는 PoC 작성 금지
- 취약점 클래스의 구조적 아이디어를 차용하되, 문제 전용 장난감(toy) 환경에서 재현
- 목적은 보안 교육과 CTF 문제 기획

### 문제 설계 원칙
- 소스코드는 짧고 단순하게
- 취약점은 런타임/상태 전이에서만 드러나도록
- 정적 코드 분석만으로는 정체가 보이지 않도록
- exploit보다 환경 구성과 관찰이 중요하도록
- 브라우저/클라이언트/내부 서비스/콜백 서버가 결합되도록
- LLM이 분기 추적을 잃도록 설계
- 인간은 실험과 상태 관찰로 풀 수 있도록

### 파일 구조
- `prompts/` - 파이프라인 각 단계의 프롬프트 (Phase 0~6)
- `templates/` - 챌린지 기본 템플릿 (수정하여 사용)
- `challenges/` - 생성된 챌린지 저장 (Challenge POT 형식)
- `scripts/` - 빌드/배포/테스트 스크립트

### 챌린지 생성 시 규칙 (Challenge POT 형식)
- 디렉토리 이름은 `분야-문제명` 형식 (예: `web-sealed-board`, `web-cache-oracle`)
- 플래그 형식: `FLAG{...}`
- 산출물 디렉토리 구조:
  ```
  challenges/web-문제명/
  ├── exploit/          # exploit 코드 (solver.py 등)
  ├── README.md         # 출제자/세팅/지문/풀이/플래그
  ├── info.yaml         # 자동화용 메타데이터
  └── prob/
      ├── for_organizer/ # 운영용 파일 (소스, Docker, k8s 등)
      └── for_user/      # 참가자 배포 파일 (optional)
  ```
- `info.yaml`에 name, category, description 포함
- `README.md`에 출제자, 문제 세팅 방법, 출제 지문, 문제 풀이(writeup), 플래그 포함
- 웹앱의 HTML/CSS/JS 템플릿은 `prob/for_organizer/src/app/templates/` 에 분리하여 정리

### 코드 스타일
- 문제 소스코드: 100줄 이하 권장 (짧을수록 좋음)
- 템플릿 활용 시 불필요한 부분 제거
- 주석은 최소화 (힌트가 되면 안 됨)
