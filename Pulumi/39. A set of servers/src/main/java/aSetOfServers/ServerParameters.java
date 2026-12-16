package aSetOfServers;

import com.pulumi.core.Output;

public record ServerParameters(
        String name,
        Output<Integer> ipID,
        String cloudConfig
) {
}
