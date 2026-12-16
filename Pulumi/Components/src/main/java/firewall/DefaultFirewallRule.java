package firewall;

import lombok.Getter;
import lombok.RequiredArgsConstructor;

import javax.annotation.Nullable;

@RequiredArgsConstructor
@Getter
public enum DefaultFirewallRule {
    SSH(22),
    ICMP(null),
    HTTP(80),
    HTTPS(443);

    public final @Nullable Integer port;
}
