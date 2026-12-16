package aSetOfServers;

import com.pulumi.core.Output;

/**
 * Representation of parameters needed to create the servers for this exercise.
 * Doesn't include the firewall, since every instance applies the same firewall.
 * @param name Unique server name (uniqueness is not checked)
 * @param ipID ID of the {@link com.pulumi.hcloud.PrimaryIp} that should be assigned to the server instance
 * @param cloudConfig The <i>cloud-init</i> configuration that should be passed to the server via <i>user-data</i>
 */
public record ServerParameters(
        String name,
        Output<Integer> ipID,
        String cloudConfig
) {
}
