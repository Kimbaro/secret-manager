ui = true
disable_mlock = true

listener "tcp" {
  address       = "0.0.0.0:8200"
  tls_cert_file = "/vault/tls/vault-b.crt"
  tls_key_file  = "/vault/tls/vault-b.key"
}

storage "raft" {
  path = "/vault/data"
  node_id = "vault-b"
}

api_addr     = "https://127.0.0.1:8210"
cluster_addr = "https://127.0.0.1:8211"
