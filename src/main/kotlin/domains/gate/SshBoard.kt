package lab.gateway.domains.gate

fun interface SshBoard {
    fun cached(target: String): SshSign
}
