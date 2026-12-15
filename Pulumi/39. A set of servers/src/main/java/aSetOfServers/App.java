package aSetOfServers;

import com.pulumi.Context;
import com.pulumi.Pulumi;
import com.pulumi.dns.ARecordSet;
import com.pulumi.dns.ARecordSetArgs;
import com.pulumi.dns.Provider;
import com.pulumi.dns.ProviderArgs;
import com.pulumi.dns.inputs.ProviderUpdateArgs;
import com.pulumi.hcloud.Firewall;
import com.pulumi.hcloud.FirewallArgs;
import com.pulumi.hcloud.Server;
import com.pulumi.hcloud.ServerArgs;
import com.pulumi.hcloud.inputs.FirewallRuleArgs;
import com.pulumi.resources.CustomResourceOptions;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class App {

    private static final String[] servers = {"www", "cloud"};

    public static void main(String[] args) {
        Pulumi.run(App::stack);
    }

    public static void stack(Context ctx) {
        //region Firewall
        var firewall = new Firewall("firewall", FirewallArgs.builder()
                .name("SSH/ICMP/HTTP")
                .rules(FirewallRuleArgs.builder()
                                .direction("in")
                                .protocol("icmp")
                                .sourceIps("0.0.0.0/0", "::/0")
                                .build(),
                        FirewallRuleArgs.builder()
                                .direction("in")
                                .protocol("tcp")
                                .port("22")
                                .sourceIps("0.0.0.0/0", "::/0")
                                .build()
                        ,
                        FirewallRuleArgs.builder()
                                .direction("in")
                                .protocol("tcp")
                                .port("80")
                                .sourceIps("0.0.0.0/0", "::/0")
                                .build()
                )
                .build());
        //endregion

        Map<String, Server> serverInstances = new HashMap<>();

        for (String server : servers) {
            serverInstances.put(server, new Server(server,
                    ServerArgs.builder()
                            .name(server)
                            .image("debian-13")
                            .serverType("cx23")
                            .location("nbg1")
                            .firewallIds(firewall.id().applyValue(id -> List.of(Integer.parseInt(id))))
                            .build()
            ));
        }

        //region DNS
        var dnsProvider = new Provider("dnsProvider", ProviderArgs.builder()
                .updates(ProviderUpdateArgs.builder()
                        .server("ns1.sdi.hdm-stuttgart.cloud")
                        .keyName("g1.key.")
                        .keyAlgorithm("hmac-sha512")
                        .keySecret(ctx.config().require("DNS_SECRET"))
                        .build())
                .build()
        );

        serverInstances.forEach((server, instance) -> {
            new ARecordSet(server + "_A_record", ARecordSetArgs.builder()
                    .zone("g1.sdi.hdm-stuttgart.cloud.")
                    .name(server)
                    .addresses(instance.ipv4Address().applyValue(List::of))
                    .ttl(10D)
                    .build(),
                    CustomResourceOptions.builder()
                            .provider(dnsProvider)
                            .build());
        });
        //endregion
    }
}