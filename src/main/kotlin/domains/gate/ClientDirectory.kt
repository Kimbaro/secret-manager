package lab.gateway.domains.gate

class ClientDirectory(
    private val ids: Set<String> = setOf("demo"),
) {
    fun isRegistered(clientId: String): Boolean = clientId in ids
}
