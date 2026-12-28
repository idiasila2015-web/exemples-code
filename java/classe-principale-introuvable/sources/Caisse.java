// Ce programme utilise la bibliothèque lib/outils.jar.
import outils.Tva;

public class Caisse {
    public static void main(String[] args) {
        System.out.println("100 HT = " + Tva.ttc(100) + " TTC");
    }
}
