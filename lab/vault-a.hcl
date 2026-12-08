ui = true
disable_mlock = true

listener "tcp" {
  address       = "0.0.0.0:8200"
  tls_cert_file = "/vault/tls/vault-a.crt"
  tls_key_file  = "/vault/tls/vault-a.key"
}

storage "raft" {
  path = "/vault/data"
  node_id = "vault-a"
}

api_addr     = "https://127.0.0.1:8200"
cluster_addr = "https://127.0.0.1:8201"
