// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and to work in work_java/objects.dat (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
// Main comes first in this file because the single-file launcher runs the first class it finds.
import java.io.*;

public class Main {
    static void removeAll(File f) {
        File[] kids = f.listFiles();
        if (kids != null) for (File k : kids) removeAll(k);
        f.delete();
    }

    // Windows can briefly hold a deleted file, so removal retries.
    static void removeWork(File work) throws InterruptedException {
        for (int i = 0; i < 50; i++) {
            removeAll(work);
            if (!work.exists()) return;
            Thread.sleep(20);
        }
        throw new IllegalStateException("cannot remove work_java");
    }

    public static void main(String[] args) throws InterruptedException {
        Person instance1 = new Person();
        System.out.println(instance1);

        Entity instance2 = new Entity();
        System.out.println(instance2);

        File work = new File("work_java");
        removeWork(work);
        work.mkdir();

        // Serialize
        try {
            ObjectOutput out = new ObjectOutputStream(new FileOutputStream("work_java/objects.dat")); // open ObjectOutputStream

            out.writeObject(instance1); // serialize "instance1" and "instance2" to "out"
            out.writeObject(instance2);
            out.close();
            System.out.println("Serialized...");
        } catch (IOException e) {
            System.err.println("Something screwed up while serializing");
            e.printStackTrace();
            System.exit(1);
        }

        // Deserialize
        try {
            // Warning (security): loading Java objects can run code of any class the program can reach. Only load files that this program wrote itself.
            ObjectInput in = new ObjectInputStream(new FileInputStream("work_java/objects.dat")); // open ObjectInputStream

            Object readObject1 = in.readObject(); // read two objects from "in"
            Object readObject2 = in.readObject(); // you may want to cast them to the appropriate types
            in.close();
            System.out.println("Unserialized...");

            System.out.println(readObject1);
            System.out.println(readObject2);
        } catch (IOException e) {
            System.err.println("Something screwed up while deserializing");
            e.printStackTrace();
            System.exit(1);
        } catch (ClassNotFoundException e) {
            System.err.println("Unknown class for deserialized object");
            e.printStackTrace();
            System.exit(1);
        }
        removeWork(work);
    }
}

// classes must implement java.io.Serializable in order to be serializable
class Entity implements Serializable {
    // it is recommended to hard-code serialVersionUID so changes to class
    // will not invalidate previously serialized objects
    static final long serialVersionUID = 3504465751164822571L;
    String name = "Entity";
    public String toString() { return name; }
}

class Person extends Entity implements Serializable {
    static final long serialVersionUID = -9170445713373959735L;
    Person() { name = "Cletus"; }
}
