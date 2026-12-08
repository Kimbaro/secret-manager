#!/bin/sh
# 한 Vault 노드에 KV, Cert Auth, PKI, SSH를 올린다. VAULT_TOKEN 이 필요하다.
set -eu
POLICY_NAME=gateway
CA_CERT="${CA_CERT:-/vault/tls/vault-ca.crt}"

vault policy write "$POLICY_NAME" /vault/config/policy.hcl

vault secrets enable -path=secret kv-v2 || true
vault kv put secret/app-db id=demo-user pw=demo-pass

vault secrets enable -path=pki_int pki || true
vault secrets tune -max-lease-ttl=87600h pki_int
ca_bundle=$(mktemp)
cat "$CA_CERT" "${CA_KEY:-./certs/ca.key}" > "$ca_bundle"
vault write pki_int/config/ca pem_bundle=@"$ca_bundle" || true
rm -f "$ca_bundle"
vault write pki_int/roles/gateway \
  allowed_domains=gateway-01 allow_bare_domains=true enforce_hostnames=false \
  client_flag=true server_flag=false key_type=rsa key_bits=2048 ttl=31536000 max_ttl=31536000

vault auth enable -path=cert cert || true
vault write auth/cert/certs/gateway \
  display_name=gateway certificate=@"$CA_CERT" \
  allowed_common_names=gateway-01 token_policies=gateway token_ttl=1h token_max_ttl=1h

vault secrets enable -path=ssh ssh || true
vault write ssh/config/ca generate_signing_key=true || true
vault write ssh/roles/app-ssh key_type=ca allow_user_certificates=true \
  allow_host_certificates=false allowed_users=app default_user=app ttl=10m max_ttl=10m
echo done
