package helloServer;

import com.pulumi.Context;
import com.pulumi.Pulumi;
import com.pulumi.hcloud.Server;
import server.DefaultServerConfig;

import static server.DefaultServerConfig.NAME;

/**
 * Creates a simple server using the default configuration pulled from {@link DefaultServerConfig}.
 */
public final class App {

    /**
     * Runs the pulumi stack.
     *
     * @param args Command line arguments.
     */
    public static void main(String[] args) {
        Pulumi.run(App::stack);
    }

    /**
     * Creates the server.
     *
     * @param ctx Execution context
     */
    public static void stack(Context ctx) {
        new Server(
                NAME.value,
                DefaultServerConfig.defaultServerArgs().build()
        );
    }
}
