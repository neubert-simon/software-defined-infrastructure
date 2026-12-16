package helloServer;

import com.pulumi.Context;
import com.pulumi.Pulumi;
import com.pulumi.hcloud.Server;
import server.DefaultServerConfig;

import static server.DefaultServerConfig.NAME;

public class App {
    public static void main(String[] args) {
        Pulumi.run(App::stack);
    }

    public static void stack(Context ctx) {
        new Server(
                NAME.value,
                DefaultServerConfig.defaultServerArgs().build()
        );
    }
}
