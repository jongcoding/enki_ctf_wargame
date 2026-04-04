# ENKI CTF Wargame Generator

## 프로젝트 개요
최신 보안 연구 + 자체 취약점 패턴 발굴을 기반으로 hell 난이도 CTF 문제를 자동 생성하는 하네스.
`/ctf-gen <주제>` 스킬로 발굴 → 리서치 → 평가 → 설계 → 코드 생성 → 배포 → 검증 풀 파이프라인 실행.

**대상 카테고리**: web, cloud, misc (인프라/프로토콜 포함)

## 핵심 규칙

### 리서치 원칙 (실험 기반 zero-day 발굴)
- **조사만으로 끝내지 않는다**: 스펙/소스 분석 후 반드시 **PoC를 직접 실행하여 동작을 확인**
- **기존에 없는 것만 인정**: 신규성 검증 루프(검색 3라운드)를 반드시 거치고, 기보고된 기법은 즉시 제거
- **신규성이 변환 용이성보다 항상 우선**: novel하지만 구현 어려운 것 > 알려졌지만 만들기 쉬운 것
- **스펙 원문 직접 읽기**: WebFetch로 공식 스펙 원문을 가져와서 SHOULD/MAY/undefined 동작 식별
- **구현 소스 직접 감사**: GitHub에서 소스 파일을 직접 읽고 구현 차이 확인
- **패치 갭 역분석**: 보안 패치 diff를 읽고, 패치가 못 고친 인접 영역/우회 경로/변종을 탐색
- 여러 기능/스펙의 교차점에서 발생하는 예측 불가능한 상호작용을 탐색
- **배포 환경 제약 사전 확인**: 타겟 플랫폼(Dreamhack/자체서버)의 커널/네트워크/cgroup 제약을 Phase 0에서 파악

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

### 난이도 평가 원칙 (ShareBox 경험에서 도출)
- **과대평가하지 않는다**: "hell이라고 부를 수 있는가?"를 스스로 반박
- **화이트박스 보정**: 소스 제공 시 발견 난이도=0, 실행 난이도만 평가
- **참조 구현 보정**: Impacket 등 오픈소스 참조물이 있으면 난이도 하락
- **genuinely hard한 단계 수**: 1개면 hard, 2개 이상이면 hell
- **로컬 테스트 우회**: 참가자가 자기 PC에서 먼저 디버깅 가능하면 난이도 하락

### 멀티팀 운영 원칙 (ShareBox 경험에서 도출)
- **오염 없는 설계**: NS 삭제 등 파괴적 행위 없이 풀 수 있는 구조
- **팀별 격리**: per-team namespace + RBAC + ResourceQuota
- **자동 정리**: zombie pod/PV cleanup CronJob
- **가입 시스템**: 팀 등록 시 환경 자동 생성, 사전 배포 불필요

### 배포 환경 호환성 원칙 (ShareBox 경험에서 도출)
- **커널 제약 확인**: cifs, iptables/nftables, vxlan 등 커널 모듈 필요 여부
- **cgroup v1/v2**: k3s/kind 실행에 필요한 cgroup 지원 확인
- **outgoing 네트워크**: 런타임에 이미지 pull/manifest 다운로드 필요 여부
- **iptables-legacy**: Firecracker 등 구형 커널에서 nftables 미지원 시 fallback
- **이미지 pre-download**: allow_outgoing=false 환경에서 skopeo로 빌드 시 내장
- **imagePullPolicy**: IfNotPresent 필수 (allow_outgoing=false에서 Always면 실패)

### 파일 구조
- `prompts/` - 파이프라인 각 단계의 프롬프트 (Phase 0~6)
- `templates/` - 챌린지 기본 템플릿 (수정하여 사용)
- `challenges/` - 생성된 챌린지 저장 (Challenge POT 형식)
- `scripts/` - 빌드/배포/테스트 스크립트

### 챌린지 생성 시 규칙 (Challenge POT 형식)
- 디렉토리 이름은 `분야-문제명` 형식 (예: `web-sealed-board`, `cloud-sharebox`)
- 플래그 형식: `FLAG{...}`
- 산출물 디렉토리 구조:
  ```
  challenges/<category>-<name>/
  ├── exploit/          # exploit 코드 (solver.py, smb2_responder.py 등)
  ├── README.md         # 출제자/세팅/지문/풀이/플래그
  ├── info.yaml         # 자동화용 메타데이터
  └── prob/
      ├── for_organizer/ # 운영용 파일 (소스, Docker, k8s, .env 등)
      └── for_user/      # 참가자 배포 파일 (화이트박스 소스, 가짜 플래그)
  ```
- `info.yaml`에 name, category, description 포함
- `README.md`에 출제자, 문제 세팅 방법, 출제 지문, 문제 풀이(writeup), 플래그 포함
- 웹앱의 HTML/CSS/JS 템플릿은 `prob/for_organizer/app/templates/` 에 분리하여 정리
- `.env`에 플래그 저장 (for_organizer: 진짜, for_user: 가짜)

### 코드 스타일
- 문제 소스코드: 100줄 이하 권장 (짧을수록 좋음)
- 템플릿 활용 시 불필요한 부분 제거
- 주석은 최소화 (힌트가 되면 안 됨)

### Solver 주도 개발 원칙 (ShareBox 경험에서 도출)
- **solver를 먼저 작성**하고, solver가 성공할 때까지 문제 코드를 수정
- solver 실패 = 문제 구현 버그 (환경 문제일 수도 있음)
- solver가 작동하면 그것�� exploit의 증명
- solver가 환경에 따라 다르게 동작하면 (Windows vs Linux, kind vs k3s) 환경별 분기 처리
- **debug 엔드포인트**: 개발 중 `/debug/*` 추가, 배포 시 제거
