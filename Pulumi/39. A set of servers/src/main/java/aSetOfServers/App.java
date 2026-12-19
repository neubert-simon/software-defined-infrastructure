package aSetOfServers;

import cloudInit.CloudConfigFactory;
import com.pulumi.Context;
import com.pulumi.Pulumi;
import com.pulumi.hcloud.Firewall;
import com.pulumi.hcloud.FirewallArgs;
import com.pulumi.hcloud.Server;
import com.pulumi.hcloud.inputs.ServerPublicNetArgs;
import dns.ARecordFactory;
import firewall.DefaultFirewallRule;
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

/**
 * Creates multiple servers based on a list of names.
 * Each server has the following:
 * <ul>
 *     <li> A firewall whitelisting SSH, ICMP and HTTP packets </li>
 *     <li> A DNS entry in a user provided zone </li>
 *     <li> A webserver server a webpage displaying the common name via HTTP </li>
 * </ul>
 */
public final class App {

    private static final Set<String> servers = Set.of("www", "cloud");
    private static final String cloudConfigFile = "cloud-config.yaml";

    /**
     * Runs the Pulumi stack.
     *
     * @param args The command line arguments.
     */
    public static void main(String[] args) {
        Pulumi.run(App::stack);
    }

    /**
     * Creates the infrastructure.
     *
     * @param ctx The execution context
     * @see App
     */
    @SneakyThrows(IOException.class)
    public static void stack(Context ctx) {
        // Setup
        Firewall firewall = createFirewall(Set.of(SSH, ICMP, HTTP));
        List<ServerParameters> serverParameters = createServerParameters(
                ctx.config().require("DNS_ZONE")
        );
        ARecordFactory recordFactory = createRecordFactory(ctx);

        // Servers
        for (ServerParameters parameters : serverParameters) {
            ctx.export(parameters.name() + "_ip",
                    createServerInstance(parameters, firewall).ipv4Address()
            );
            recordFactory.createARecordSet(parameters.name(), parameters.ip().ipAddress());
        }
    }

    /**
     * Creates the server instance based on the provided parameters.
     *
     * @param parameters The configuration parameters for the server
     * @param firewall   The common firewall
     * @return The created server instance
     */
    private static Server createServerInstance(ServerParameters parameters, Firewall firewall) {
        return new Server(parameters.name(),
                DefaultServerConfig.defaultServerArgs()
                        .name(parameters.name())
                        .firewallIds(firewall.id().applyValue(id -> List.of(Integer.parseInt(id))))
                        .publicNets(ServerPublicNetArgs.builder()
                                .ipv4(parameters.ip().id().applyValue(Integer::parseInt))
                                .build())
                        .userData(parameters.cloudConfig())
                        .build()
        );
    }

    /**
     * Creates an {@link ARecordFactory} to allow creation of DNS records.
     *
     * @param ctx The execution context
     * @return The {@link ARecordFactory} instance
     */
    private static ARecordFactory createRecordFactory(Context ctx) {
        var cfg = ctx.config();
        return new ARecordFactory(
                cfg.require("DNS_SERVER"),
                cfg.require("DNS_ZONE"),
                cfg.require("DNS_KEY_NAME"),
                cfg.require("DNS_KEY_ALGORITHM"),
                ctx.config().require("DNS_SECRET")
        );
    }

    /**
     * Creates the {@link ServerParameters} needed to create the {@link Server} instances from the {@code server} list of names.
     *
     * @return The list of {@link ServerParameters}
     * @throws IOException if accessing the classpath <i>cloud-init</i> configuration fails
     */
    private static List<ServerParameters> createServerParameters(String zone) throws IOException {
        List<ServerParameters> serverParameters = new ArrayList<>();

        for (String server : servers) {
            String cloudConfig;
            try (InputStream in = App.class.getResourceAsStream("/" + cloudConfigFile)) {
                assert in != null;
                cloudConfig = CloudConfigFactory.getCloudConfigFromClasspath(
                        in, Map.of("${commonName}", server + "." + zone)
                );
            }
            serverParameters.add(new ServerParameters(
                    server, PrimaryIpFactory.createPrimaryIPv4(server), cloudConfig
            ));
        }

        return serverParameters;
    }

    /**
     * Creates a firewall using {@link DefaultFirewallRule}.
     *
     * @param rules The set of {@link DefaultFirewallRule} to apply
     * @return The firewall instance
     */
    private static Firewall createFirewall(Set<DefaultFirewallRule> rules) {
        return new Firewall("firewall", FirewallArgs.builder()
                .rules(FirewallRuleFactory.createDefaultFirewallRules(rules))
                .build());
    }
}