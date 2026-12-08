path "secret/metadata/*" { capabilities = ["create", "read", "update", "delete", "list"] }
path "secret/data/*"     { capabilities = ["create", "read", "update", "delete", "list"] }
path "pki_int/issue/*"   { capabilities = ["create", "update"] }
path "ssh/sign/*"        { capabilities = ["create", "update"] }
