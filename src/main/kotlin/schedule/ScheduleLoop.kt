package lab.gateway.schedule

import java.time.Duration
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import lab.gateway.http.CallContext
import lab.gateway.http.HttpTrace
import org.slf4j.Logger

internal fun CoroutineScope.scheduleLoop(
    interval: Duration,
    log: Logger,
    failureMessage: String,
    block: suspend (CallContext) -> Unit,
): Job = launch {
    while (isActive) {
        val call = CallContext.background()
        try {
            block(call)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            HttpTrace.within(call) { log.warn(failureMessage) }
        }
        delay(interval.toMillis())
    }
}
