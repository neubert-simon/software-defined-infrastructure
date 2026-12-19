package sshKeysAndCloudInitScript;

import com.pulumi.Context;
import com.pulumi.Pulumi;
import com.pulumi.hcloud.Server;
import lombok.SneakyThrows;
import server.DefaultServerConfig;
import ssh.SshKeyFactory;

import java.io.FileNotFoundException;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Path;

import static server.DefaultServerConfig.NAME;

/**
 * Creates a simple server with the following configuration:
 * <ul>
 * <li> An authorized SSH key to log in as root </li>
 * <li> Installs and runs an nginx webserver </li>
 * </ul>
 */
public final class App {

    private static final String sshPublicKeyIdentifier = "userSshPublicKey";
    private static final String cloudConfigFile = "cloud-config.yaml";

    /**
     * Runs the pulumi stack.
     *
     * @param args Command line arguments.
     */
    public static void main(String[] args) {
        Pulumi.run(App::stack);
    }

    /**
     * Creates the infrastructure.
     *
     * @param ctx Execution context
     * @see App
     *
     */
    @SneakyThrows(IOException.class)
    public static void stack(Context ctx) {

        createSshKey(ctx);
        String cloudInitCode = getCloudInitCode();

        Server server = new Server(
                NAME.value,
                DefaultServerConfig.defaultServerArgs()
                        .sshKeys(sshPublicKeyIdentifier)
                        .userData(cloudInitCode)
                        .build()
        );

        ctx.export("server_ip", server.ipv4Address());
    }

    /**
     * Creates exactly one SSH key for a user based on the filepath in the environment variable {@code AUTHORIZED_KEY_FILE}.
     *
     * @param ctx The Pulumi execution context
     * @throws IOException if accessing the public key file fails
     */
    private static void createSshKey(Context ctx) throws IOException {
        SshKeyFactory.createSshKeyFromFile(
                Path.of(ctx.config().require("AUTHORIZED_KEY_FILE")),
                sshPublicKeyIdentifier
        );
    }

    /**
     * Retrieves the <i>cloud-init</i> configuration from the classpath.
     *
     * @return The <i>cloud-init</i> configuration as a {@link String}
     * @throws IOException if accessing the classpath resource fails
     */
    private static String getCloudInitCode() throws IOException {
        String cloudInitCode;
        try (InputStream input = App.class.getResourceAsStream("/" + cloudConfigFile)) {
            if (input == null) throw new FileNotFoundException(cloudConfigFile);
            cloudInitCode = new String(input.readAllBytes(), StandardCharsets.UTF_8);
        }
        return cloudInitCode;
    }
}

