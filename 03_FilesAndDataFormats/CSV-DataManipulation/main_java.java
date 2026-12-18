// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to work in work_java/ on a copy of rsc/data.csv and print the result (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.FileWriter;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.List;

public class Main {
    // Windows can briefly hold a deleted file, so removal retries.
    static void removeAll(File f) {
        File[] kids = f.listFiles();
        if (kids != null) for (File k : kids) removeAll(k);
        f.delete();
    }

    static void removeWork(File work) throws InterruptedException {
        for (int i = 0; i < 50; i++) {
            removeAll(work);
            if (!work.exists()) return;
            Thread.sleep(20);
        }
        throw new IllegalStateException("cannot remove work_java");
    }

    public static void main(String[] args) throws IOException, InterruptedException {
        File work = new File("work_java");
        removeWork(work);
        work.mkdir();
        Files.copy(new File("rsc/data.csv").toPath(), new File(work, "data.csv").toPath(), StandardCopyOption.REPLACE_EXISTING);

        CSV csv = new CSV("work_java/data.csv");
        csv.sumAllRows();
        csv.write();

        try (BufferedReader reader = new BufferedReader(new FileReader("work_java/data.csv"))) {
            String line;
            while ((line = reader.readLine()) != null)
                System.out.println(line);
        }
        removeWork(work);
    }
}

class CSV {
    private final File file;
    private List<List<String>> data;

    public CSV(File file) throws IOException {
        this.file = file;
        open();
    }

    /* convenience constructor */
    public CSV(String path) throws IOException {
        this(new File(path));
    }

    public void sumAllRows() {
        appendColumn("SUM");
        int sum;
        int length;
        for (int index = 1; index < data.size(); index++) {
            sum = sum(data.get(index));
            length = data.get(index).size();
            data.get(index).set(length - 1, String.valueOf(sum));
        }
    }

    private int sum(List<String> row) {
        int sum = 0;
        for (int index = 0; index < row.size() - 1; index++)
            sum += Integer.parseInt(row.get(index));
        return sum;
    }

    private void appendColumn(String title) {
        List<String> titles = data.get(0);
        titles.add(title);
        /* append an empty cell to each row */
        for (int index = 1; index < data.size(); index++)
            data.get(index).add("");
    }

    private void open() throws IOException {
        try (BufferedReader reader = new BufferedReader(new FileReader(file))) {
            data = new ArrayList<>();
            String line;
            while ((line = reader.readLine()) != null) {
                /* using a limit of -1 will preserve trailing commas */
                data.add(new ArrayList<>(List.of(line.split(",", -1))));
            }
        }
    }

    public void write() throws IOException {
        try (FileWriter writer = new FileWriter(file)) {
            String newline = System.lineSeparator();
            for (List<String> row : data) {
                writer.write(String.join(",", row));
                writer.write(newline);
            }
            writer.flush();
        }
    }
}
