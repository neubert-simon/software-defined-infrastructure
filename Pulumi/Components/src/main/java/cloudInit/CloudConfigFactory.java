package cloudInit;

import java.io.FileNotFoundException;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.Map;

/**
 * Factory for <i>cloud-init</i> configurations.
 */
public class CloudConfigFactory {

    /**
     * Creates a <i>cloud-init</i> configurations from an {@link InputStream} and interpolates variables.
     * Assumes a {@link String} can be read from the bytes of the {@link InputStream}.
     *
     * @param in            The {@link InputStream} to convert into a {@link String}
     * @param interpolation {@link Map} of variables and their values that should be interpolated
     * @return The <i>cloud-init</i> configuration as {@link String}
     * @throws IOException if parsing the {@link InputStream} fails
     */
    public static String getCloudConfigFromClasspath(InputStream in, Map<String, String> interpolation) throws IOException {

        if (in == null) throw new FileNotFoundException("cloud-config.yaml");

        String cloudConfig = new String(in.readAllBytes(), StandardCharsets.UTF_8);

        for (String key : interpolation.keySet()) {
            cloudConfig = cloudConfig.replace(key, interpolation.get(key));
        }

        return cloudConfig;
    }

}
