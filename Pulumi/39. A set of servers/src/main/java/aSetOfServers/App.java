package aSetOfServers;

import cloudInit.CloudConfigFactory;
import com.pulumi.Context;
import com.pulumi.Pulumi;
import com.pulumi.hcloud.Firewall;
import com.pulumi.hcloud.FirewallArgs;
import com.pulumi.hcloud.PrimaryIp;
import com.pulumi.hcloud.Server;
import com.pulumi.hcloud.inputs.ServerPublicNetArgs;
import dns.ARecordFactory;
import firewall.FirewallRuleFactory;
import lombok.SneakyThrows;
import server.DefaultServerConfig;
import server.PrimaryIpFactory;

import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;

import static firewall.DefaultFirewallRule.*;

public class App {

    private static final String[] servers = {"www", "cloud"}; // Make set

    public static void main(String[] args) {
        Pulumi.run(App::stack);
    }

    @SneakyThrows(IOException.class)
    public static void stack(Context ctx) {
        // Setup
        Firewall firewall = new Firewall("firewall", FirewallArgs.builder()
                .rules(FirewallRuleFactory.createDefaultFirewallRules(Set.of(SSH, ICMP, HTTP)))
                .build());

        List<ServerParameters> serverParameters = new ArrayList<>();

        for (String server : servers) {
            PrimaryIp ip = PrimaryIpFactory.createPrimaryIp(server);

            String cloudConfig = "";
            try (InputStream in = App.class.getResourceAsStream("/cloud-config.yaml")) {
                cloudConfig = CloudConfigFactory.getCloudConfigFromClasspath(
                        in,
                        Map.of("${commonName}", server + ".g1.sdi.hdm-stuttgart.cloud")
                );
            }

            serverParameters.add(new ServerParameters(server, ip.id().applyValue(Integer::parseInt), cloudConfig));
        }

        // Server Creation & DNS
        ARecordFactory recordFactory = new ARecordFactory(
                "ns1.sdi.hdm-stuttgart.cloud",
                "g1.sdi.hdm-stuttgart.cloud",
                "g1.key.",
                "hmac-sha512",
                ctx.config().require("DNS_SECRET")
        );

        serverParameters.forEach(server -> {
            var serverInstance = new Server(server.name(),
                    DefaultServerConfig.defaultServerArgs()
                            .name(server.name())
                            .firewallIds(firewall.id().applyValue(id -> List.of(Integer.parseInt(id))))
                            .publicNets(ServerPublicNetArgs.builder()
                                    .ipv4(server.ipID())
                                    .build())
                            .userData(server.cloudConfig())
                            .build()
            );
            recordFactory.createARecordSet(server.name(), serverInstance.ipv4Address());
        });

    }
}