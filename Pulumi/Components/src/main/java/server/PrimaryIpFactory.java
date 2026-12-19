package server;

import com.pulumi.hcloud.PrimaryIp;
import com.pulumi.hcloud.PrimaryIpArgs;
import jakarta.validation.constraints.NotBlank;

import java.util.Map;

/**
 * Factory for {@link PrimaryIp} instances.
 * Use this factory to create IP resources in code if they are needed before server creation.
 */
public class PrimaryIpFactory {

    /**
     * Creates a new independent IPv4 resource based on a server name.
     * Uses {@code serverName} in the unique identifier.
     * <strong>Does not check uniqueness of provided sever name.</strong>
     * @param serverName The unique name of the server that the IP should be created for
     * @return The primary IPv4 for the server
     */
    public static PrimaryIp createPrimaryIPv4(@NotBlank String serverName) {
        return new PrimaryIp(serverName + "_primary-ip", PrimaryIpArgs.builder()
                .name(serverName + "_primary-ip")
                .location("nbg1")
                .type("ipv4")
                .autoDelete(true)
                .labels(Map.of("key", "value"))
                .build());
    }
}
