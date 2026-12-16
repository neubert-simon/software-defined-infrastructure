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

public class App {
    private static final String sshPublicKeyIdentifier = "userSshPublicKey";

    public static void main(String[] args) {
        Pulumi.run(App::stack);
    }

    @SneakyThrows(IOException.class)
    public static void stack(Context ctx) {

        // SSH Key
        SshKeyFactory.createSshKeyFromFile(
                Path.of(ctx.config().require("AUTHORIZED_KEY_FILE")),
                sshPublicKeyIdentifier
        );

        // Cloud-Init
        String cloudInitCode;
        try (InputStream input = App.class.getResourceAsStream("/cloud-config.yaml")) {
            if (input == null) throw new FileNotFoundException("cloud-config.yaml");
            cloudInitCode = new String(input.readAllBytes(), StandardCharsets.UTF_8);
        }

        // Server
        Server server = new Server(
                NAME.value,
                DefaultServerConfig.defaultServerArgs()
                        .sshKeys(sshPublicKeyIdentifier)
                        .userData(cloudInitCode)
                        .build()
        );

        System.out.println(server.ipv4Address());
    }
}