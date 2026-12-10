import java.text.Collator;
import java.util.Arrays;
import java.util.Locale;
import java.util.Objects;

/** Comparer deux chaînes en Java : == ou equals ? Exemple complet, données fictives. */
public class ComparerChaines {

    public static void main(String[] args) {
        piege();
        equalsSimple();
        majuscules();
        valeurNull();
        espaces();
        ordreAlphabetique();
        nombres();
    }

    // 1. Le piège : == compare les références (est-ce le MÊME objet ?), pas le texte
    static void piege() {
        System.out.println("--- 1. Le piège du ==");
        String attendu = "secret";
        String saisi = new String("secret");   // comme un texte lu au clavier ou dans un fichier
        String litteral = "secret";

        System.out.println("saisi == attendu         : " + (saisi == attendu));
        System.out.println("litteral == attendu      : " + (litteral == attendu));
        System.out.println("saisi.equals(attendu)    : " + saisi.equals(attendu));
    }

    // 2. La bonne méthode : equals compare le contenu, caractère par caractère
    static void equalsSimple() {
        System.out.println("--- 2. equals dans un if");
        String ville = new String("Tunis");
        if (ville.equals("Tunis")) {
            System.out.println("Ville reconnue");
        }
        if (!ville.equals("Paris")) {          // « différent de » : !a.equals(b), jamais !=
            System.out.println("Ce n'est pas Paris");
        }
    }

    // 3. Ignorer les majuscules
    static void majuscules() {
        System.out.println("--- 3. Majuscules");
        System.out.println("OUI equals oui           : " + "OUI".equals("oui"));
        System.out.println("OUI equalsIgnoreCase oui : " + "OUI".equalsIgnoreCase("oui"));
    }

    // 4. Une variable null : appeler .equals dessus plante
    static void valeurNull() {
        System.out.println("--- 4. Valeur null");
        String reponse = null;
        try {
            System.out.println(reponse.equals("oui"));
        } catch (NullPointerException e) {
            System.out.println("reponse.equals(\"oui\")    : NullPointerException");
        }
        System.out.println("\"oui\".equals(reponse)    : " + "oui".equals(reponse));
        System.out.println("Objects.equals(a, b)     : " + Objects.equals(reponse, "oui"));
    }

    // 5. Les espaces invisibles (copier-coller, saisie) : strip() les enlève au début et à la fin
    static void espaces() {
        System.out.println("--- 5. Espaces invisibles");
        String saisi = "  Tunis ";
        System.out.println("sans strip               : " + saisi.equals("Tunis"));
        System.out.println("avec strip               : " + saisi.strip().equals("Tunis"));
    }

    // 6. Trier : compareTo suit les codes Unicode, Collator suit l'alphabet français
    static void ordreAlphabetique() {
        System.out.println("--- 6. Ordre alphabétique");
        System.out.println("abricot compareTo banane : " + "abricot".compareTo("banane"));
        String[] mots = {"zèbre", "école", "Banane", "abricot"};
        Arrays.sort(mots);
        System.out.println("sort simple              : " + String.join(", ", mots));
        Arrays.sort(mots, Collator.getInstance(Locale.FRENCH));
        System.out.println("sort avec Collator       : " + String.join(", ", mots));
    }

    // 7. Même piège avec Integer : == semble marcher... jusqu'à 127
    static void nombres() {
        System.out.println("--- 7. Le même piège avec Integer");
        Integer a = 127, b = 127, c = 128, d = 128;
        System.out.println("127 == 127               : " + (a == b));
        System.out.println("128 == 128               : " + (c == d));
        System.out.println("128 equals 128           : " + c.equals(d));
    }
}
