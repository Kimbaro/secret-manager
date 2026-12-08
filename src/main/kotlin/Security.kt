package lab.gateway

import com.auth0.jwt.JWT
import io.ktor.server.application.*
import io.ktor.server.auth.*
import io.ktor.server.auth.jwt.*
import io.ktor.util.*
import lab.gateway.domains.adapter.Adapter
import lab.gateway.domains.gate.ClientDirectory
import lab.gateway.domains.gate.JwtTokens
import lab.gateway.domains.gate.KvBoard
import lab.gateway.domains.gate.SigningKey
import lab.gateway.domains.gate.SshCatalog
import lab.gateway.domains.gate.SshBoard
import lab.gateway.domains.gate.SshSign
import lab.gateway.domains.gate.Wsm

val SigningKeyAttribute = AttributeKey<SigningKey>("wsm.signingKey")
val KvBoardAttribute = AttributeKey<KvBoard>("wsm.kvBoard")
val SshBoardAttribute = AttributeKey<SshBoard>("wsm.sshBoard")
val SshCatalogAttribute = AttributeKey<SshCatalog>("wsm.sshCatalog")
val WsmAttribute = AttributeKey<Wsm>("wsm.service")

fun Application.configureSecurity() {
    val signingKey = SigningKey()
    val tokens = JwtTokens(signingKey)
    val board = if (attributes.contains(KvBoardAttribute)) attributes[KvBoardAttribute] else Adapter()
    val ssh = if (attributes.contains(SshBoardAttribute)) {
        attributes[SshBoardAttribute]
    } else {
        SshBoard { SshSign.Failed }
    }
    val catalog = if (attributes.contains(SshCatalogAttribute)) attributes[SshCatalogAttribute] else SshCatalog(emptyList())
    attributes.put(SigningKeyAttribute, signingKey)
    attributes.put(WsmAttribute, Wsm(ClientDirectory(), tokens, board, ssh, catalog))
    authentication {
        jwt {
            realm = "wsm"
            verifier(
                JWT.require(signingKey.algorithm())
                    .withAudience(JwtTokens.AUDIENCE)
                    .withIssuer(JwtTokens.ISSUER)
                    .build()
            )
            validate { credential ->
                val clientId = credential.payload.subject
                if (clientId.isNullOrBlank()) null else JWTPrincipal(credential.payload)
            }
        }
    }
}
