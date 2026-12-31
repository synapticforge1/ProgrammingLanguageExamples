// Rosetta Code: Convert seconds to compound duration - https://rosettacode.org/wiki/Convert_seconds_to_compound_duration
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    public static void main(String[] args) {
        for (int seconds : new int[] {7259, 86400, 6000000})
            System.out.println("%7d sec = %s".formatted(seconds, duration(seconds)));
    }

    static String duration(int seconds) {
        StringBuilder string = new StringBuilder();
        if (seconds >= 604_800 /* 1 wk */) {
            string.append("%,d wk".formatted(seconds / 604_800));
            seconds %= 604_800;
        }
        if (seconds >= 86_400 /* 1 d */) {
            if (!string.isEmpty()) string.append(", ");
            string.append("%d d".formatted(seconds / 86_400));
            seconds %= 86_400;
        }
        if (seconds >= 3600 /* 1 hr */) {
            if (!string.isEmpty()) string.append(", ");
            string.append("%d hr".formatted(seconds / 3600));
            seconds %= 3600;
        }
        if (seconds >= 60 /* 1 min */) {
            if (!string.isEmpty()) string.append(", ");
            string.append("%d min".formatted(seconds / 60));
            seconds %= 60;
        }
        if (seconds > 0) {
            if (!string.isEmpty()) string.append(", ");
            string.append("%d sec".formatted(seconds));
        }
        return string.toString();
    }
}
