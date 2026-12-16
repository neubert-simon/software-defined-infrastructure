package cloudInit;

import java.io.FileNotFoundException;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.Map;

public class CloudConfigFactory {

    public static String getCloudConfigFromClasspath(InputStream in, Map<String, String> interpolation) throws IOException {

        if (in == null) throw new FileNotFoundException("cloud-config.yaml");

        String cloudConfig = new String(in.readAllBytes(), StandardCharsets.UTF_8);

        for (String key : interpolation.keySet()) {
            cloudConfig = cloudConfig.replace(key, interpolation.get(key));
        }

        return cloudConfig;
    }

}
