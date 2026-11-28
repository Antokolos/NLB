import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.List;

class CheckRuntimeVersion {
    private static final Runtime.Version MINIMUM = Runtime.Version.parse("21.0.13.1+2");
    private static final String VERSION_PROPERTY = "java.runtime.version = ";

    public static void main(String[] args) throws IOException, InterruptedException {
        var launcher = new ProcessBuilder(args[0], "-XshowSettings:properties", "-version")
                .redirectErrorStream(true);
        for (String option : List.of("JAVA_TOOL_OPTIONS", "JDK_JAVA_OPTIONS", "_JAVA_OPTIONS")) {
            launcher.environment().remove(option);
        }
        var runtime = launcher.start();
        String output = new String(runtime.getInputStream().readAllBytes(), StandardCharsets.UTF_8);
        if (runtime.waitFor() != 0) {
            throw new IOException("Не удалось запустить " + args[0] + "\n" + output);
        }
        String value = output.lines().map(String::strip)
                .filter(line -> line.startsWith(VERSION_PROPERTY))
                .map(line -> line.substring(VERSION_PROPERTY.length()))
                .findFirst().orElseThrow(() -> new IOException("Не найдена версия Java в " + args[0]));
        Runtime.Version version = Runtime.Version.parse(value);
        if (version.feature() != MINIMUM.feature() || version.pre().isPresent()
                || version.build().isEmpty() || version.compareToIgnoreOptional(MINIMUM) < 0) {
            System.err.printf("%s: обнаружена Java %s, требуется стабильная Java 21 версии %s или новее.%n",
                    args[0], version, MINIMUM);
            System.exit(1);
        }
        System.out.printf("%s: версия Java %s проверена.%n", args[0], version);
    }
}
