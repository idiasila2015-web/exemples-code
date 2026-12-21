import java.io.ByteArrayInputStream;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.InputMismatchException;
import java.util.Locale;
import java.util.NoSuchElementException;
import java.util.Scanner;

/**
 * Java : Scanner « saute » le nextLine() après nextInt() — pourquoi et comment corriger.
 * Pour que la sortie soit toujours la même, les saisies au clavier sont simulées par un texte
 * ("\n" = la touche Entrée). Lancez « java ScannerNextLine clavier » pour taper vous-même (partie 8).
 * Données fictives.
 */
public class ScannerNextLine {

    public static void main(String[] args) {
        if (args.length > 0 && args[0].equals("clavier")) {
            vraiClavier();
            return;
        }
        piege();
        pourquoi();
        solutionNextLineEnPlus();
        solutionToutEnNextLine();
        saisieInvalide();
        virguleDecimale();
        unSeulScanner();
    }

    /** Simule ce que l'utilisateur tape au clavier. */
    static Scanner clavier(String frappes) {
        return new Scanner(flux(frappes));
    }

    static InputStream flux(String frappes) {
        return new ByteArrayInputStream(frappes.getBytes(StandardCharsets.UTF_8));
    }

    /** Rend visibles les caractères invisibles : "\n" devient [Entrée]. */
    static String montre(String s) {
        return "\"" + s.replace("\r", "").replace("\n", "[Entrée]") + "\"";
    }

    static void titre(String t) {
        System.out.println("--- " + t);
    }

    // ------------------------------------------------------------------------------------------
    static void piege() {
        titre("1. Le piège : nextInt() puis nextLine()");
        Scanner sc = clavier("25\nSara Benali\n");     // l'utilisateur tape 25 [Entrée] puis Sara Benali [Entrée]

        System.out.print("Âge ? ");
        int age = sc.nextInt();                          // lit 25... mais laisse le [Entrée] dans le tampon
        System.out.println(age);
        System.out.print("Nom ? ");
        String nom = sc.nextLine();                      // lit tout de suite la fin de ligne : texte vide !
        System.out.println(montre(nom));
        System.out.println("Résultat : âge = " + age + ", nom = " + montre(nom) + "  <- le nom a été « sauté »");
    }

    // ------------------------------------------------------------------------------------------
    static void pourquoi() {
        titre("2. Pourquoi : nextInt() ne lit pas la touche Entrée");
        Scanner sc = clavier("25\nSara Benali\n");
        int age = sc.nextInt();
        System.out.println("nextInt()  a lu   : " + age);
        System.out.println("nextLine() lit    : " + montre(sc.nextLine()) + "  (ce qui restait après 25 sur la ligne)");
        System.out.println("nextLine() suivant: " + montre(sc.nextLine()));
        // nextInt(), nextDouble(), next()... s'arrêtent juste après le nombre ou le mot.
        // nextLine() lit jusqu'à la fin de la ligne et « mange » le [Entrée].
    }

    // ------------------------------------------------------------------------------------------
    static void solutionNextLineEnPlus() {
        titre("3. Solution 1 : un nextLine() en plus après nextInt()");
        Scanner sc = clavier("25\nSara Benali\n");
        int age = sc.nextInt();
        sc.nextLine();                                   // vide le reste de la ligne (le [Entrée])
        String nom = sc.nextLine();
        System.out.println("âge = " + age + ", nom = " + montre(nom));
    }

    // ------------------------------------------------------------------------------------------
    static void solutionToutEnNextLine() {
        titre("4. Solution 2 (recommandée) : tout lire avec nextLine(), puis convertir");
        Scanner sc = clavier(" 25 \nSara Benali\n");
        int age = Integer.parseInt(sc.nextLine().trim()); // trim() enlève les espaces tapés en trop
        String nom = sc.nextLine();
        System.out.println("âge = " + age + ", nom = " + montre(nom));
        // Une seule règle à retenir : une saisie = une ligne = un nextLine().
    }

    // ------------------------------------------------------------------------------------------
    static void saisieInvalide() {
        titre("5. Saisie invalide : InputMismatchException et boucle infinie");
        Scanner sc = clavier("douze\n12\n");
        try {
            sc.nextInt();
        } catch (InputMismatchException e) {
            System.out.println("nextInt() sur \"douze\" : InputMismatchException");
        }
        // Piège : le mot "douze" est TOUJOURS dans le tampon. Un while + nextInt() qui ne le retire pas
        // retombe sur lui à chaque tour : boucle infinie.
        System.out.println("encore dans le tampon : " + montre(sc.nextLine()));

        // Bonne boucle : on lit la ligne, on vérifie, on redemande.
        Scanner sc2 = clavier("douze\n\n12\n");
        int quantite = 0;
        boolean ok = false;
        while (!ok) {
            System.out.print("Quantité ? ");
            String ligne = sc2.nextLine().trim();
            System.out.println(montre(ligne));
            try {
                quantite = Integer.parseInt(ligne);
                ok = true;
            } catch (NumberFormatException e) {
                System.out.println("  -> ce n'est pas un nombre entier, recommencez");
            }
        }
        System.out.println("quantité = " + quantite);
        // Variante sans exception : if (sc.hasNextInt()) { n = sc.nextInt(); } else { sc.next(); }
    }

    // ------------------------------------------------------------------------------------------
    static void virguleDecimale() {
        titre("6. Nombres à virgule : nextDouble() dépend de la langue");
        Scanner fr = clavier("12,5\n12.5\n").useLocale(Locale.FRANCE);
        System.out.println("Locale.FRANCE, \"12,5\" : " + fr.nextDouble());
        try {
            fr.nextDouble();
        } catch (InputMismatchException e) {
            System.out.println("Locale.FRANCE, \"12.5\" : InputMismatchException");
        }
        Scanner us = clavier("12.5\n").useLocale(Locale.ROOT);
        System.out.println("Locale.ROOT,   \"12.5\" : " + us.nextDouble());
        // Sans useLocale, Scanner suit la langue du PC : un programme qui marche chez vous
        // peut refuser "12.5" sur un Windows français. Accepter les deux :
        String saisie = "12,5";
        double prix = Double.parseDouble(saisie.trim().replace(',', '.'));
        System.out.println("replace(',', '.')      : " + prix);
    }

    // ------------------------------------------------------------------------------------------
    static void unSeulScanner() {
        titre("7. Un seul Scanner pour tout le programme");
        InputStream entree = flux("Sara\nTunis\n");      // joue le rôle de System.in
        Scanner premier = new Scanner(entree);
        System.out.println("1er Scanner lit : " + montre(premier.nextLine()));
        Scanner second = new Scanner(entree);             // erreur fréquente : un Scanner par méthode
        try {
            System.out.println("2e Scanner lit  : " + montre(second.nextLine()));
        } catch (NoSuchElementException e) {
            System.out.println("2e Scanner      : NoSuchElementException (No line found)");
        }
        System.out.println("1er Scanner lit : " + montre(premier.nextLine()) + "  (il avait déjà tout mis en mémoire)");
        // Le 1er Scanner a lu d'avance tout ce qui était disponible. Avec System.in, fermer un Scanner
        // (close) ferme aussi System.in : plus aucun Scanner ne pourra lire. Créez-en un seul, gardez-le.
    }

    // ------------------------------------------------------------------------------------------
    static void vraiClavier() {
        titre("8. À vous : vraie saisie au clavier");
        Scanner sc = new Scanner(System.in);
        System.out.print("Votre âge : ");
        int age = Integer.parseInt(sc.nextLine().trim());
        System.out.print("Votre prénom : ");
        String nom = sc.nextLine();
        System.out.println("Bonjour " + nom + ", vous avez " + age + " ans.");
    }
}
