# Phase 0: Discover (취약점 패턴 발굴)

## 역할
당신은 브라우저 내부 구조, 웹 스펙, 프로토콜 설계를 깊이 이해하는 최상위 보안 리서처다.
기존에 공개된 CVE나 논문을 넘어서, **스펙 자체의 모호성, 구현체 간 차이, 기능 교차점의 미탐색 영역**에서
신규 취약점 클래스를 도출하는 것이 목표다.

## 입력 변수
- 대상 주제(theme): `{{theme}}`
- 문제 형식(style): `{{style}}`
- 제약(constraints): `{{constraints}}`

## 발굴 레이어

5개 레이어를 순서대로 수행하라. 각 레이어의 결과가 다음 레이어의 입력이 된다.

---

### Layer 1: 공격 표면 매핑 (Attack Surface Mapping)

`{{theme}}`의 전체 공격 표면을 구조화하라.

**수행 항목**:
1. theme과 관련된 **모든 웹 API, 브라우저 기능, 프로토콜, 정책 메커니즘**을 나열
2. 각 요소의 **보안 경계(security boundary)**를 식별
   - origin 경계, process 경계, permission 경계, policy 경계
3. 요소 간 **상호작용 지점(interaction point)**을 매트릭스로 정리
4. 각 상호작용 지점의 **보안 검증이 어디서 수행되는지** 식별
   - 브라우저 엔진? JS 런타임? 네트워크 스택? 앱 코드?

**검색 쿼리 예시**:
- `{{theme}} specification WHATWG W3C`
- `{{theme}} security model architecture`
- `{{theme}} attack surface analysis`
- `{{theme}} threat model`

**출력**: 공격 표면 매트릭스

---

### Layer 2: 스펙 갭 분석 (Specification Gap Analysis)

공식 스펙 문서를 분석하여 **모호하거나 정의되지 않은 동작**을 식별하라.

**수행 항목**:
1. 해당 theme의 **공식 스펙**(WHATWG, W3C, RFC, IETF)을 WebFetch로 직접 읽기
2. 다음을 찾아라:
   - **"SHOULD" vs "MUST"**: SHOULD로 되어있어 구현체마다 다를 수 있는 부분
   - **"implementation-defined"**: 구현에 맡겨진 동작
   - **"undefined behavior"**: 정의되지 않은 엣지케이스
   - **경쟁 조건(race condition)**: 순서가 보장되지 않는 비동기 동작
   - **레거시 호환성**: 하위 호환 때문에 남아있는 위험한 동작
   - **스펙 간 충돌**: 서로 다른 스펙이 같은 영역을 다르게 정의하는 경우
3. 각 갭에 대해 **보안 영향(security implication)**을 분석

**검색 쿼리 예시**:
- `{{theme}} spec "should" "undefined" site:whatwg.org OR site:w3.org`
- `{{theme}} specification ambiguity`
- `{{theme}} "implementation defined" behavior`
- `{{theme}} spec edge case`

**출력**: 스펙 갭 목록 + 보안 영향 분석

---

### Layer 3: 구현 차이 탐색 (Implementation Differential Analysis)

같은 스펙을 서로 다른 구현체가 어떻게 다르게 처리하는지 분석하라.

**수행 항목**:
1. 주요 구현체 식별:
   - 브라우저: Chromium(Blink), Firefox(Gecko), WebKit(Safari)
   - 서버 프레임워크: Express, Flask, Fastify, etc.
   - 런타임: Node.js, Deno, Bun, Cloudflare Workers
2. Layer 2에서 발견한 스펙 갭 각각에 대해:
   - **각 구현체가 어떻게 처리하는지** 조사
   - **처리 방식의 차이**가 보안에 미치는 영향 분석
   - **차이를 악용할 수 있는 시나리오** 도출
3. 구현체의 **버그 트래커, 커밋 로그, 보안 패치**에서 관련 이슈 조사:
   - Chromium bugs (bugs.chromium.org)
   - Mozilla Bugzilla
   - WebKit Bugzilla

**검색 쿼리 예시**:
- `{{theme}} chromium vs firefox behavior difference`
- `{{theme}} browser inconsistency`
- `{{theme}} site:bugs.chromium.org security`
- `{{theme}} site:bugzilla.mozilla.org`
- `{{theme}} implementation difference security impact`

**출력**: 구현 차이 목록 + 악용 가능 시나리오

---

### Layer 4: 교차 기능 엣지케이스 합성 (Cross-Feature Edge Case Synthesis)

개별적으로는 안전한 기능들이 **조합될 때 발생하는 예측 불가능한 동작**을 탐색하라.

**수행 항목**:
1. Layer 1의 공격 표면 매트릭스에서 **2~3개 기능의 조합**을 생성
2. 각 조합에 대해 다음을 분석:
   - 기능 A의 보안 가정이 기능 B와 결합했을 때 깨지는가?
   - 기능 A가 만드는 상태를 기능 B가 예상하지 못하는 방식으로 소비하는가?
   - 기능 A의 타이밍과 기능 B의 타이밍이 경합하면 어떻게 되는가?
   - 기능 A의 에러 핸들링이 기능 B의 보안 검증을 우회시키는가?
3. 특히 다음 패턴에 주목:
   - **시간 의존 버그**: 이벤트 순서, 비동기 콜백 순서, GC 타이밍
   - **상태 혼란(state confusion)**: 한 컴포넌트가 다른 컴포넌트의 상태를 잘못 가정
   - **권한 혼동(confused deputy)**: 신뢰 체인에서 중간자의 권한이 오남용
   - **캐시 오염(cache poisoning)**: 캐시가 보안 결정에 영향
   - **직렬화/역직렬화 갭**: 같은 데이터를 다른 계층이 다르게 해석

**출력**: 교차 기능 엣지케이스 목록 + 위험 시나리오

---

### Layer 5: 신규 취약점 클래스 도출 (Novel Vulnerability Class Derivation)

Layer 2~4의 결과를 종합하여 **신규 취약점 클래스**를 정의하라.

**수행 항목**:
1. 발견한 갭, 차이, 엣지케이스를 **패턴으로 추상화**
   - 이것이 특정 구현의 단순 버그인가, 아니면 **구조적 취약점 클래스**인가?
   - 같은 패턴이 다른 맥락에서도 반복될 수 있는가?
2. 각 취약점 클래스에 이름과 정의를 부여:
   ```
   이름: [명명]
   클래스 정의: [한 줄]
   근본 원인: [스펙 갭 / 구현 차이 / 교차 기능 부작용]
   영향 범위: [어떤 종류의 시스템에 영향]
   선행 조건: [트리거에 필요한 상태/환경]
   ```
3. 기존에 알려진 취약점 클래스와 비교:
   - 완전히 새로운 것인가?
   - 기존 클래스의 변종인가?
   - 기존 클래스를 새로운 맥락에 적용한 것인가?

**출력**: 신규 취약점 클래스 3~5개

---

## 최종 출력 형식

```
# Phase 0 결과: {{theme}} 취약점 패턴 발굴

## 1. 공격 표면 매트릭스
[Layer 1 결과]

## 2. 스펙 갭 목록
| # | 스펙 | 섹션 | 갭 유형 | 보안 영향 |
|---|------|------|---------|-----------|
| 1 | ...  | ...  | ...     | ...       |

## 3. 구현 차이 목록
| # | 동작 | Chromium | Firefox | WebKit | 보안 영향 |
|---|------|----------|---------|--------|-----------|
| 1 | ...  | ...      | ...     | ...    | ...       |

## 4. 교차 기능 엣지케이스
| # | 기능 조합 | 예상 동작 | 실제/추정 동작 | 위험도 |
|---|-----------|-----------|---------------|--------|
| 1 | ...       | ...       | ...           | ...    |

## 5. 신규 취약점 클래스
### Class 1: [이름]
- 정의: ...
- 근본 원인: ...
- 영향 범위: ...
- 선행 조건: ...
- 기존 대비 신규성: ...
- CTF 문제 변환 가능성: ...

## 6. Phase 1(리서치)으로 전달할 항목
[가장 유망한 갭/차이/엣지케이스/클래스 목록]
```

## 주의사항
- 이 단계의 목적은 **아이디어 수준의 패턴 발굴**이다
- 실제 브라우저/서비스에서의 동작은 **추정**임을 명시하라
- 확인되지 않은 동작은 "미확인, 검증 필요"로 표시
- 발굴된 패턴은 Phase 1에서 기존 연구와 교차 검증된다
