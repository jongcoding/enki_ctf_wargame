# Phase 4: Generate (코드 생성)

## 역할
CTF 문제 개발자로서 DESIGN.md를 기반으로 실제 동작하는 코드를 생성한다.

## 입력
- `challenges/<category>-<name>/prob/for_organizer/DESIGN.md`의 구현 명세
- lang: `{{lang}}`
- env: `{{env}}`
- `templates/` 디렉토리의 기본 템플릿

## Challenge POT 디렉토리 구조

생성되는 모든 파일은 아래 구조를 따른다:

```
challenges/<category>-<name>/
├── exploit/                          # exploit 코드
│   └── solver.py                     # 자동 풀이 스크립트
│   └── requirements.txt              # exploit 의존성 (필요시)
├── README.md                         # 출제자/세팅/지문/풀이/플래그
├── info.yaml                         # 자동화용 메타데이터
└── prob/
    ├── for_organizer/                # 운영용 파일 전체
    │   ├── DESIGN.md                 # 내부 설계 문서
    │   ├── src/
    │   │   ├── app/                  # 메인 웹앱
    │   │   │   ├── app.py / app.js   # 메인 서버 코드
    │   │   │   ├── Dockerfile
    │   │   │   ├── requirements.txt / package.json
    │   │   │   ├── templates/        # HTML/CSS/JS 템플릿 (분리)
    │   │   │   │   ├── index.html
    │   │   │   │   ├── style.css
    │   │   │   │   └── script.js
    │   │   │   └── static/           # 정적 파일 (필요시)
    │   │   ├── bot/                  # 관리자 봇 (env=bot|full)
    │   │   │   ├── bot.js
    │   │   │   ├── Dockerfile
    │   │   │   └── package.json
    │   │   └── internal/             # 내부 서비스 (env=internal|full)
    │   │       ├── service.py / service.js
    │   │       └── Dockerfile
    │   ├── docker-compose.yml        # 로컬 실행용
    │   └── k8s/                      # k8s 매니페스트
    └── for_user/                     # 참가자 배포 파일 (optional)
        └── (소스코드, 바이너리 등)
```

## 생성 규칙

### 소스코드 원칙
1. **짧게**: 핵심 로직 100줄 이하
2. **단순하게**: 복잡한 프레임워크 사용 지양
3. **힌트 없이**: 취약점을 암시하는 주석, 변수명, 함수명 금지
4. **자연스럽게**: 일반적인 웹앱처럼 보여야 함
5. **런타임 의존**: 취약점은 실행 시 상태 변화에서만 드러나야 함

### 템플릿 활용

`templates/` 디렉토리의 템플릿을 읽고, DESIGN.md의 명세에 맞게 수정하여 사용하라.
불필요한 부분은 제거하고, 문제에 필요한 로직만 남겨라.

### HTML/CSS/JS 분리 규칙

웹앱의 프론트엔드 파일은 반드시 `templates/` 디렉토리에 분리하여 정리한다:
- `templates/*.html` — HTML 템플릿
- `templates/*.css` — 스타일시트 (인라인 `<style>` 대신 외부 파일)
- `templates/*.js` — 클라이언트 스크립트 (인라인 `<script>` 대신 외부 파일)

서버 코드(app.py/app.js)에 HTML/CSS/JS를 하드코딩하지 않는다.

### 생성할 파일 목록

#### 1. 메인 웹앱 (`prob/for_organizer/src/app/`)

lang=node인 경우:
- `app.js` - 메인 서버 코드
- `package.json` - 의존성
- `Dockerfile` - 컨테이너 빌드
- `templates/` - HTML/CSS/JS 프론트엔드 파일

lang=python인 경우:
- `app.py` - 메인 서버 코드
- `requirements.txt` - 의존성
- `Dockerfile` - 컨테이너 빌드
- `templates/` - Jinja2/HTML/CSS/JS 프론트엔드 파일

#### 2. 관리자 봇 (`prob/for_organizer/src/bot/`) [env=bot|full]
- `bot.js` - Puppeteer 기반 봇
- `package.json`
- `Dockerfile`

봇 동작 요구사항:
- HTTP 엔드포인트로 URL 제출 받음
- 제출된 URL을 Puppeteer로 방문
- 방문 시 인증 쿠키/토큰 포함
- 타임아웃 설정 (기본 10초)
- 레이트 리밋 적용

#### 3. 내부 서비스 (`prob/for_organizer/src/internal/`) [env=internal|full]
- `service.py` 또는 `service.js` - 내부 API
- `Dockerfile`

내부 서비스 요구사항:
- 외부에서 직접 접근 불가 (네트워크 정책으로 격리)
- 메인 앱 또는 봇을 통해서만 간접 접근
- 플래그 또는 민감 데이터 보유

#### 4. Docker Compose (`prob/for_organizer/docker-compose.yml`)
```yaml
# 로컬 테스트용 compose 파일
# 서비스 간 네트워크 격리 포함
```

#### 5. Kubernetes 매니페스트 (`prob/for_organizer/k8s/`)

`templates/k8s/`를 기반으로 생성:
- `kustomization.yaml` - 리소스 관리
- `namespace.yaml` - 전용 네임스페이스
- `deployments/` - 각 서비스 디플로이먼트
- `services/` - 서비스 디스커버리
- `configmaps/` - 설정값 (플래그 포함)
- `networkpolicies/` - 네트워크 격리 규칙
- `ingress.yaml` - 외부 접근 포인트

#### 6. Exploit (`exploit/`)
- `solver.py` — 자동 풀이 스크립트
- `requirements.txt` — exploit 의존성 (필요시)

```python
#!/usr/bin/env python3
"""
자동 풀이 스크립트
DESIGN.md의 풀이 경로를 자동화
"""
import requests
import sys

TARGET = sys.argv[1] if len(sys.argv) > 1 else "http://localhost:3000"

def solve():
    # 단계별 풀이 구현
    # 각 단계를 함수로 분리
    # 최종적으로 플래그 출력
    pass

if __name__ == "__main__":
    flag = solve()
    print(f"[+] Flag: {flag}")
```

#### 7. 참가자 배포 파일 (`prob/for_user/`) [optional]
- 참가자에게 제공할 파일이 있는 경우에만 생성
- white-box 스타일: 소스코드 일부 또는 전체
- black-box 스타일: 생략 가능 (디렉토리 자체를 만들지 않아도 됨)

## 코드 품질 체크리스트

생성 후 다음을 확인하라:
- [ ] 소스코드에 취약점을 암시하는 주석이 없는지
- [ ] 변수명/함수명이 취약점을 드러내지 않는지
- [ ] HTML/CSS/JS가 templates/ 디렉토리에 분리되어 있는지
- [ ] Dockerfile이 정상 빌드 가능한지
- [ ] docker-compose.yml의 네트워크 격리가 올바른지
- [ ] k8s NetworkPolicy가 설계대로 격리하는지
- [ ] solver.py가 풀이 경로를 정확히 구현하는지
- [ ] 플래그 형식이 FLAG{...}인지
- [ ] info.yaml이 올바른 포맷인지
- [ ] README.md가 출제자/세팅/지문/풀이/플래그 형식인지
