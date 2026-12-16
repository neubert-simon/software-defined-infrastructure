package server;

import com.pulumi.hcloud.ServerArgs;
import lombok.RequiredArgsConstructor;

@RequiredArgsConstructor
public enum DefaultServerConfig {
    NAME("g01"),
    IMAGE("debian-13"),
    TYPE("cx23"),  // Use cpx02 if cx23 is not available
    LOCATION("nbg1");

    public final String value;

    public static ServerArgs.Builder defaultServerArgs() {
        return ServerArgs.builder()
                .name(NAME.value)
                .image(IMAGE.value)
                .serverType(TYPE.value)
                .location(LOCATION.value);
    }
}
