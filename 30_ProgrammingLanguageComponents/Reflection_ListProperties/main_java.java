// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The fields are sorted by name because Class.getDeclaredFields() does not promise an order.
import java.lang.reflect.Field;
import java.util.Arrays;
import java.util.Comparator;

public class Main {
    public int examplePublicField = 42;
    private boolean examplePrivateField = true;

    public static void main(String[] args) throws IllegalAccessException {
        Main obj = new Main();
        Class<?> clazz = obj.getClass();

        System.out.println("All public fields (including inherited):");
        Field[] pub = clazz.getFields();
        Arrays.sort(pub, Comparator.comparing(Field::getName));
        for (Field f : pub) {
            System.out.printf("%s\t%s\n", f, f.get(obj));
        }
        System.out.println();
        System.out.println("All declared fields (excluding inherited):");
        Field[] all = clazz.getDeclaredFields();
        Arrays.sort(all, Comparator.comparing(Field::getName));
        for (Field f : all) {
            f.setAccessible(true);
            System.out.printf("%s\t%s\n", f, f.get(obj));
        }
    }
}
