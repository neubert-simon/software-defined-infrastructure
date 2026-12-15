package sshKeysAndCloudInitScript;

import com.pulumi.Context;
import com.pulumi.Pulumi;
import com.pulumi.hcloud.Server;
import com.pulumi.hcloud.ServerArgs;

public class App {
    public static void main(String[] args) {
        Pulumi.run(App::stack);
    }

    public static void stack(Context ctx) {

        var server = new Server(
                "g01",
                ServerArgs.builder()
                        .name("g01")
                        .image("debian-13")
                        .serverType("cx23")
                        .location("nbg1")
                        .build()
        );
    }
}
