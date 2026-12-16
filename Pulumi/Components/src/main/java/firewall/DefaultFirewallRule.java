package firewall;

import lombok.Getter;
import lombok.RequiredArgsConstructor;

import javax.annotation.Nullable;

/**
 * Default firewall rules.
 */
@RequiredArgsConstructor
@Getter
public enum DefaultFirewallRule {
    SSH(22),
    ICMP(null),
    HTTP(80),
    HTTPS(443);

    /**
     * Port the firewall should allow traffic through.
     * Can be null in case the connection is not handled through TCP (e.g. ICMP).
     */
    public final @Nullable Integer port;
}
