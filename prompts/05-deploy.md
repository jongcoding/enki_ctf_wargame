# Phase 5: Deploy (배포)

## 역할
DevOps 엔지니어로서 생성된 챌린지를 빌드하고 배포한다.

## 입력
- `challenges/<category>-<name>/` 디렉토리의 모든 생성 파일

## 배포 순서

### Step 1: Docker 이미지 빌드

각 서비스의 Docker 이미지를 빌드한다:

```bash
# 챌린지 디렉토리로 이동
cd challenges/<category>-<name>/prob/for_organizer

# 메인 앱 빌드
docker build -t enki-ctf/<name>-app:latest -f src/app/Dockerfile src/app/

# 봇 빌드 (있는 경우)
docker build -t enki-ctf/<name>-bot:latest -f src/bot/Dockerfile src/bot/

# 내부 서비스 빌드 (있는 경우)
docker build -t enki-ctf/<name>-internal:latest -f src/internal/Dockerfile src/internal/
```

빌드 실패 시:
1. 에러 메시지 분석
2. Dockerfile 또는 소스코드 수정
3. 재빌드

### Step 2: 로컬 테스트 (docker-compose)

```bash
cd challenges/<category>-<name>/prob/for_organizer
docker compose up -d
```

서비스 상태 확인:
```bash
docker compose ps
# 모든 서비스가 Up 상태인지 확인

# 메인 앱 접근 테스트
curl -s http://localhost:3000 | head -20
```

실패 시:
1. `docker compose logs` 확인
2. 문제 수정
3. 재시작

### Step 3: Kubernetes 배포 (클러스터 있는 경우)

```bash
# kubectl 접근 가능 여부 확인
kubectl cluster-info

# 있으면 배포 진행
cd challenges/<category>-<name>/prob/for_organizer/k8s
kubectl apply -k .

# 배포 상태 확인
kubectl -n <name> get pods
kubectl -n <name> get svc
kubectl -n <name> get ingress
```

k8s 클러스터가 없으면 이 단계를 건너뛰고 사용자에게 알린다.

### Step 4: 서비스 정상 동작 확인

```bash
# 메인 앱 응답 확인
curl -v http://localhost:3000

# 봇 엔드포인트 확인 (있는 경우)
curl -v http://localhost:3000/report  # 또는 봇 전용 포트

# 내부 서비스가 외부에서 접근 불가한지 확인
curl -v http://localhost:5000 2>&1 | grep -E "refused|timeout"
```

## 트러블슈팅

| 증상 | 원인 | 해결 |
|------|------|------|
| 빌드 실패 | 의존성 누락 | package.json/requirements.txt 수정 |
| 포트 충돌 | 포트 이미 사용 중 | docker-compose.yml 포트 변경 |
| 서비스 크래시 | 코드 에러 | docker logs로 확인 후 수정 |
| 네트워크 격리 실패 | compose 네트워크 설정 오류 | networks 설정 검토 |

## 출력
- 모든 서비스가 정상 동작하는 상태
- 다음 PHASE 6(검증)으로 진행 가능한 상태
