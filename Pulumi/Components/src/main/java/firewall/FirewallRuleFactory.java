package firewall;

import com.pulumi.hcloud.inputs.FirewallRuleArgs;
import lombok.NonNull;

import java.util.List;
import java.util.Set;

/**
 * Factory for {@link FirewallRuleArgs}.
 */
public class FirewallRuleFactory {

    /**
     * Creates a list of {@link FirewallRuleArgs} with the provided default rules.
     *
     * @param rules Rules to add to the firewall arguments.
     * @return The resulting {@link List} of {@link FirewallRuleArgs}
     */
    public static List<FirewallRuleArgs> createDefaultFirewallRules(@NonNull Set<DefaultFirewallRule> rules) {
        return rules.stream().map(
                rule -> {
                    FirewallRuleArgs.Builder builder = FirewallRuleArgs.builder()
                            .direction("in")
                            .sourceIps("0.0.0.0/0", "::/0");

                    builder = rule == DefaultFirewallRule.ICMP ?
                            builder.protocol("icmp") :
                            builder.protocol("tcp").port(String.valueOf(rule.port));

                    return builder.build();
                }
        ).toList();
    }
}

