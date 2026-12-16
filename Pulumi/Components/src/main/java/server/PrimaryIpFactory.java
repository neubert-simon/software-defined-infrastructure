package server;

import com.pulumi.hcloud.PrimaryIp;
import com.pulumi.hcloud.PrimaryIpArgs;

import java.util.Map;

public class PrimaryIpFactory {

    public static PrimaryIp createPrimaryIp(String serverName) {
        return new PrimaryIp(serverName + "_primary-ip", PrimaryIpArgs.builder()
                .name(serverName + "_primary-ip")
                .location("nbg1")
                .type("ipv4")
                .autoDelete(true)
                .labels(Map.of("key", "value"))
                .build());
    }

}
