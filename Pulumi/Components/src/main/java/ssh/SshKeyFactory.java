package ssh;

import com.pulumi.hcloud.SshKey;
import com.pulumi.hcloud.SshKeyArgs;
import jakarta.validation.constraints.NotBlank;
import lombok.NonNull;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

/**
 * Factory for {@link SshKey} instances.
 */
public class SshKeyFactory {

    /**
     * Creates an {@link SshKey} from a public key file.
     *
     * @param path                   Path to the public key file.
     * @param sshPublicKeyIdentifier Global identifier the resource can be used through.
     * @return The {@link SshKey} instance
     * @throws IOException if accessing the public key file fails
     */
    public static SshKey createSshKeyFromFile(@NonNull Path path, @NotBlank String sshPublicKeyIdentifier) throws IOException {
        final String content = Files.readString(path);
        return new SshKey(
                sshPublicKeyIdentifier,
                SshKeyArgs.builder()
                        .name(sshPublicKeyIdentifier).publicKey(content)
                        .build()
        );
    }
}
