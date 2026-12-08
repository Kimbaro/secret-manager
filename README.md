# Vault 연동을 통한 Secret Zero 아키텍처

시크릿 게이트웨이다. 클라이언트는 Vault를 직접 호출하지 않는다. Vault 토큰과 클라이언트 인증서는 게이트웨이만 가진다. 계정정보와 SSH 사용자 인증서는 힙 캐시에 두고, 클라이언트 HTTP는 그 캐시를 본다.

설명은 [docs/architecture.md](docs/architecture.md)이다.

## 구성

| 구간 | 역할 |
|---|---|
| 클라이언트 | HTTP `8080`, JWT. 등록 Client ID는 `demo` |
| 시크릿 게이트웨이 | Kotlin, JDK 21, Ktor CIO. API, HMEM, 스케줄러 |
| Vault | 로컬 Docker 두 노드 `127.0.0.1:8200`, `127.0.0.1:8210` |

## 시연

인증서는 저장소에 넣지 않는다. 로컬에서 만든다.

```sh
sh lab/gen-certs.sh lab/certs
cp lab/certs/vault-ca.crt lab/certs/my-cert.pem lab/certs/my-key.pem certs/
```

```sh
docker compose -f lab/docker-compose.yml up -d
```

각 컨테이너에서 `vault operator init`과 `vault operator unseal`을 한 뒤, 루트 토큰으로 엔진을 올린다.

```sh
docker exec -e VAULT_TOKEN -e VAULT_ADDR=https://127.0.0.1:8200 -e VAULT_CACERT=/vault/tls/vault-ca.crt \
  -e CA_CERT=/vault/tls/vault-ca.crt -e CA_KEY=/vault/tls/ca.key \
  vault-a sh /vault/config/setup-engines.sh
```

`setup-engines.sh`는 이미지 안에 없다. 실행 전에 컨테이너로 복사하거나, 호스트의 `vault` CLI로 `https://127.0.0.1:8200`에 같은 스크립트를 돌린다. `vault-b`에도 같은 작업을 한다. 두 노드는 Raft가 따로다.

게이트웨이:

```sh
./gradlew run
```

호출 예는 `demo/client.http`이다. Swagger는 `/swagger`이다.

## 테스트

```sh
./gradlew test
```
