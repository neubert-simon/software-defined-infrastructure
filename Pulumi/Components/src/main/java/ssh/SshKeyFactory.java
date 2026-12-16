package ssh;

import com.pulumi.hcloud.SshKey;
import com.pulumi.hcloud.SshKeyArgs;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

public class SshKeyFactory {
    public static SshKey createSshKeyFromFile(Path path, String sshPublicKeyIdentifier) throws IOException {
        final String content = Files.readString(path);
        return new SshKey(
                sshPublicKeyIdentifier,
                SshKeyArgs.builder()
                        .name(sshPublicKeyIdentifier).publicKey(content)
                        .build()
        );
    }
}
