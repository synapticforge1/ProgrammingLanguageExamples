// Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to print bare names in ordinal order. See ATTRIBUTION.md.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.stream.Stream;

public class Main {
    public static void main(String[] args) throws IOException {
        try (Stream<Path> s = Files.list(Path.of("."))) {
            s.map(p -> p.getFileName().toString()).sorted().forEach(System.out::println);
        }
    }
}
