package sshKeysAndCloudInitScript;

import com.pulumi.Context;
import com.pulumi.Pulumi;
import com.pulumi.hcloud.Server;
import com.pulumi.hcloud.ServerArgs;
import com.pulumi.hcloud.SshKey;
import com.pulumi.hcloud.SshKeyArgs;

import java.io.FileNotFoundException;
import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

public class App {
    private static final String sshPublicKeyIdentifier = "userSshPublicKey";

    public static void main(String[] args) {
        Pulumi.run(App::stack);
    }

    public static void stack(Context ctx) {

        System.out.println("hello");

        try {
            final String content = Files.readString(Path.of(ctx.config().require("AUTHORIZED_KEY_FILE")));
            new SshKey(sshPublicKeyIdentifier, SshKeyArgs.builder()
                    .name(sshPublicKeyIdentifier).publicKey(content)
                    .build()
            );
        } catch (IOException e) {
            System.err.println("Public key file inaccessible.");
            throw new UncheckedIOException("Public key file inaccessible.", e);
        }

        String cloudInitCode;
        try (InputStream input = App.class.getResourceAsStream("/cloud-config.yaml")) {
            if (input == null) throw new FileNotFoundException("cloud-config.yaml");
            cloudInitCode = new String(input.readAllBytes(), StandardCharsets.UTF_8);
            System.out.println(cloudInitCode);
        } catch (IOException e) {
            System.err.println("Cloud-init config inaccessible.");
            throw new UncheckedIOException("Public key file inaccessible.", e);
        }

        var server = new Server(
                "g01",
                ServerArgs.builder()
                        .name("g01")
                        .image("debian-13")
                        .serverType("cx23")
                        .location("nbg1")
                        .userData(cloudInitCode)
                        .sshKeys(sshPublicKeyIdentifier)
                        .build()
        );
    }
}