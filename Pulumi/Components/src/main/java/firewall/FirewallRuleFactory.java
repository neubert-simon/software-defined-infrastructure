package firewall;

import com.pulumi.hcloud.inputs.FirewallRuleArgs;

import java.util.List;
import java.util.Set;

public class FirewallRuleFactory {

    public static List<FirewallRuleArgs> createDefaultFirewallRules(Set<DefaultFirewallRule> rules) {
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

