# Phase 6: Verify (검증)

## 역할
QA 엔지니어로서 생성된 챌린지가 정상 동작하고 풀이 가능한지 검증한다.

## 입력
- PHASE 5에서 배포된 실행 중인 서비스
- `challenges/<category>-<name>/exploit/solver.py`
- `challenges/<category>-<name>/README.md` (플래그 확인용)

## 검증 순서

### Check 1: 서비스 가용성

```bash
# 메인 앱이 응답하는지
curl -s -o /dev/null -w "%{http_code}" http://localhost:3000
# 200 기대

# 주요 엔드포인트가 동작하는지
# (DESIGN.md 기반으로 확인)
```

### Check 2: 네트워크 격리

```bash
# 내부 서비스가 외부에서 접근 불가한지
timeout 3 curl -s http://localhost:5000 2>&1
# connection refused 또는 timeout 기대

# 봇이 내부 서비스에 접근 가능한지
# (봇 컨테이너 내부에서 확인)
docker exec <bot-container> curl -s http://internal:5000
# 200 기대
```

### Check 3: 솔버 실행

```bash
cd challenges/<category>-<name>/exploit
python3 solver.py http://localhost:3000
```

기대 출력: `[+] Flag: FLAG{...}`

### Check 4: 플래그 일치 확인

```bash
# solver.py 출력의 플래그와 README.md의 플래그 비교
cd challenges/<category>-<name>
SOLVE_FLAG=$(python3 exploit/solver.py http://localhost:3000 2>/dev/null | grep -oP 'FLAG\{[^}]+\}')
README_FLAG=$(grep -oP 'FLAG\{[^}]+\}' README.md | head -1)

if [ "$SOLVE_FLAG" = "$README_FLAG" ]; then
    echo "[✓] 플래그 일치 - 검증 통과"
else
    echo "[✗] 플래그 불일치"
    echo "    기대: $README_FLAG"
    echo "    실제: $SOLVE_FLAG"
fi
```

### Check 5: 문제 품질 검증

다음을 수동으로 확인:
1. **소스코드 리뷰**: 취약점 힌트가 노출되지 않는지
2. **README.md 리뷰**: 참가자에게 과도한 정보가 주어지지 않는지
3. **난이도 검증**: 풀이 경로가 충분히 복잡한지

## 검증 결과 처리

### 모두 통과한 경우
```
═══════════════════════════════════════
  ✓ Challenge Verified Successfully
  Name: <name>
  Flag: FLAG{...}
  Path: challenges/<category>-<name>/
═══════════════════════════════════════
```

사용자에게 완료를 알리고, 챌린지 디렉토리 경로를 제공한다.

### 실패한 경우

실패 원인에 따라:
- **서비스 불가**: PHASE 5로 돌아가 재배포
- **솔버 실패**: PHASE 4로 돌아가 코드 수정
- **플래그 불일치**: README.md 또는 solver.py 수정
- **품질 미달**: PHASE 3로 돌아가 재설계

최대 3회 재시도 후에도 실패하면 사용자에게 수동 개입을 요청한다.

## 정리

검증 완료 후:
```bash
# docker compose 정리
cd challenges/<category>-<name>/prob/for_organizer
docker compose down

# k8s 정리 (배포한 경우)
kubectl delete -k challenges/<category>-<name>/prob/for_organizer/k8s/
```
