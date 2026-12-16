// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data (subleqCode.txt). See ATTRIBUTION.md.
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.Scanner;

public class Main {

    public static void main(String[] args) throws Exception {
        // subleqCode.txt: the number of words, then the words
        int[] mem = Arrays.stream(Files.readString(Path.of("subleqCode.txt")).trim().split("\\s+"))
            .skip(1).mapToInt(Integer::parseInt).toArray();

        Scanner input = new Scanner(System.in);
        int instructionPointer = 0;

        do {
            int a = mem[instructionPointer];
            int b = mem[instructionPointer + 1];

            if (a == -1) {
                mem[b] = input.nextInt();

            } else if (b == -1) {
                System.out.printf("%c", (char) mem[a]);

            } else {

                mem[b] -= mem[a];
                if (mem[b] < 1) {
                    instructionPointer = mem[instructionPointer + 2];
                    continue;
                }
            }

            instructionPointer += 3;

        } while (instructionPointer >= 0);
        System.out.flush();
    }
}
