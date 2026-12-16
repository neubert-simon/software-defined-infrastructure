package dns;

import com.pulumi.core.Output;
import com.pulumi.dns.ARecordSet;
import com.pulumi.dns.ARecordSetArgs;
import com.pulumi.dns.Provider;
import com.pulumi.dns.ProviderArgs;
import com.pulumi.dns.inputs.ProviderUpdateArgs;
import com.pulumi.resources.CustomResourceOptions;

import java.util.List;

public class ARecordFactory {

    private final String zone;
    private final Provider provider;

    public ARecordFactory(String server, String zone, String keyName, String keyAlgorithm, String keySecret) {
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
