package dns;

import com.pulumi.core.Output;
import com.pulumi.dns.ARecordSet;
import com.pulumi.dns.ARecordSetArgs;
import com.pulumi.dns.Provider;
import com.pulumi.dns.ProviderArgs;
import com.pulumi.dns.inputs.ProviderUpdateArgs;
import com.pulumi.resources.CustomResourceOptions;
import jakarta.validation.constraints.NotBlank;

import java.util.List;

/**
 * Factory for A records ({@link ARecordSet} instances).
 */
public class ARecordFactory {

    private final String zone;
    private final Provider provider;

    /**
     * Constructs the factory instance.
     * Instantiates a DNS {@link Provider} that will be used for record creation.
     *
     * @param server       The DNS server
     * @param zone         The zone entries should be registered to
     * @param keyName      The name of the DNS key
     * @param keyAlgorithm The algorithm used to create the DNS key
     * @param keySecret    The DNS secret that should be used to create DNS entries
     */
    public ARecordFactory(@NotBlank String server, @NotBlank String zone,
                          @NotBlank String keyName, @NotBlank String keyAlgorithm,
                          @NotBlank String keySecret) {
        this.zone = zone;
        this.provider = new Provider(
                "dnsProvider",
                ProviderArgs.builder()
                        .updates(ProviderUpdateArgs.builder()
                                .server(server)
                                .keyName(keyName)
                                .keyAlgorithm(keyAlgorithm)
                                .keySecret(keySecret)
                                .build())
                        .build()
        );
    }

    /**
     * Creates an A-record.
     *
     * @param serverName The name of the server that a record is being registered for.
     *                   Will be used in creation of the common name.
     * @param ipv4       The IPv4 address.
     * @return The {@link ARecordSet} instance
     */
    public ARecordSet createARecordSet(String serverName, Output<String> ipv4) {
        return new ARecordSet(serverName + "_A_record", ARecordSetArgs.builder()
                .zone(this.zone + ".")
                .name(serverName)
                .addresses(ipv4.applyValue(List::of))
                .ttl(10D)
                .build(),
                CustomResourceOptions.builder()
                        .provider(this.provider)
                        .build());
    }
}