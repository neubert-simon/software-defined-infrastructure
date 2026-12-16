package server;

import com.pulumi.hcloud.ServerArgs;
import lombok.RequiredArgsConstructor;

/**
 * Enum providing default server configuration values.
 * Simplified default value access to avoid having to store them in e.g. environment variables.
 */
@RequiredArgsConstructor
public enum DefaultServerConfig {
    NAME("g01"),
    IMAGE("debian-13"),
    TYPE("cx23"),  // Use cpx02 if cx23 is not available
    LOCATION("nbg1");

    public final String value;

    /**
     * Create a {@link ServerArgs.Builder} instance with the default values already set.
     * @return The {@link ServerArgs.Builder} instance with default server arguments
     */
    public static ServerArgs.Builder defaultServerArgs() {
        return ServerArgs.builder()
                .name(NAME.value)
                .image(IMAGE.value)
                .serverType(TYPE.value)
                .location(LOCATION.value);
    }
}
