#!/bin/sh
# 로컬 테스트용 CA, Vault 서버 인증서, 게이트웨이 클라이언트 인증서.
set -eu
OUT="${1:-./certs}"
mkdir -p "$OUT"
cd "$OUT"
umask 077

openssl genrsa -out ca.key 4096
openssl req -x509 -new -nodes -key ca.key -sha256 -days 3650 \
  -subj "/CN=Secret Gateway Lab CA" -out vault-ca.crt

server() {
  name="$1"
  cat > "$name.ext" << EOF
basicConstraints=CA:FALSE
keyUsage=digitalSignature,keyEncipherment
extendedKeyUsage=serverAuth
subjectAltName=DNS:localhost,IP:127.0.0.1
EOF
  openssl genrsa -out "$name.key" 2048
  openssl req -new -key "$name.key" -subj "/CN=$name" -out "$name.csr"
  openssl x509 -req -in "$name.csr" -CA vault-ca.crt -CAkey ca.key -CAcreateserial \
    -out "$name.crt" -days 825 -sha256 -extfile "$name.ext"
  rm -f "$name.csr" "$name.ext"
}

server vault-a
server vault-b

cat > client.ext << 'EOF'
basicConstraints=CA:FALSE
keyUsage=digitalSignature
extendedKeyUsage=clientAuth
subjectAltName=DNS:gateway-01
EOF
openssl genrsa -out my-key.pem 2048
openssl req -new -key my-key.pem -subj "/CN=gateway-01" -out client.csr
openssl x509 -req -in client.csr -CA vault-ca.crt -CAkey ca.key -CAcreateserial \
  -out my-cert.pem -days 825 -sha256 -extfile client.ext
rm -f client.csr client.ext ca.srl
echo "wrote $OUT"
