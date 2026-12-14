// Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
// Transliterated from main_py.py.
import java.math.BigInteger;

public class Main {
    public static void main(String[] args) {
        // Publicly shared prime (p) and generator (g)
        BigInteger p = BigInteger.valueOf(23);
        BigInteger g = BigInteger.valueOf(5);

        // Alice's private key (a) and public key (A = g^a mod p)
        BigInteger aPrivate = BigInteger.valueOf(6);
        BigInteger aPublic = g.modPow(aPrivate, p);

        // Bob's private key (b) and public key (B = g^b mod p)
        BigInteger bPrivate = BigInteger.valueOf(15);
        BigInteger bPublic = g.modPow(bPrivate, p);

        // Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
        BigInteger aliceSecret = bPublic.modPow(aPrivate, p);
        BigInteger bobSecret = aPublic.modPow(bPrivate, p);

        System.out.println("Alice's Secret: " + aliceSecret);
        System.out.println("Bob's Secret: " + bobSecret);
    }
}
