import java.util.List;
import java.util.Map;

/**
 * Java : comprendre et corriger « Exception in thread "main" ».
 * Chaque cas provoque une vraie exception, l'attrape et affiche sa trace (pile d'appels),
 * puis montre la correction. Données fictives.
 *
 *   java -cp classes TraceErreurs          -> les 5 cas expliqués
 *   java -cp classes TraceErreurs plante   -> le programme plante pour de vrai (message « Exception in thread "main" »)
 */
public class TraceErreurs {

    // Données fictives : prix des articles d'une petite boutique
    static final Map<String, Integer> PRIX = Map.of("cahier", 3, "stylo", 1, "agenda", 9);

    public static void main(String[] args) {
        if (args.length > 0 && args[0].equals("plante")) {
            System.out.println("Le programme va planter sans try/catch :");
            String code = null;
            System.out.println(code.length());    // ligne 21 : NullPointerException non attrapée
        }
        cas1NullPointer();
        cas2Args(args);
        cas3Nombre();
        cas4DivisionParZero();
        cas5CausedBy();
    }

    // Affiche la trace comme Java le ferait, mais sur la sortie normale pour garder l'ordre des lignes
    static void montrer(Exception e) {
        System.out.println("Exception in thread \"main\" " + e);
        for (StackTraceElement ligne : e.getStackTrace()) {
            System.out.println("\tat " + ligne);
        }
        if (e.getCause() != null) {
            System.out.println("Caused by: " + e.getCause());
            for (StackTraceElement ligne : e.getCause().getStackTrace()) {
                boolean notreCode = ligne.getClassName().equals("TraceErreurs");
                System.out.println("\tat " + ligne + (notreCode ? "  <- 1re ligne de NOTRE code : la vraie origine" : ""));
                if (notreCode) break;           // la suite de la pile a déjà été affichée plus haut
            }
        }
    }

    // 1. NullPointerException : une variable vaut null et on appelle une méthode dessus
    static void cas1NullPointer() {
        System.out.println("--- 1. NullPointerException");
        try {
            String article = chercherArticle("gomme");   // n'existe pas -> null
            System.out.println(article.toUpperCase());
        } catch (NullPointerException e) {
            montrer(e);
        }
        // Correction : tester null AVANT d'utiliser la variable
        String article = chercherArticle("gomme");
        System.out.println("Correction : " + (article == null ? "article introuvable" : article.toUpperCase()));
    }

    static String chercherArticle(String nom) {
        return PRIX.containsKey(nom) ? nom : null;
    }

    // 2. ArrayIndexOutOfBoundsException : args[0] alors qu'aucun argument n'a été donné
    static void cas2Args(String[] args) {
        System.out.println("--- 2. ArrayIndexOutOfBoundsException (args[0])");
        String[] vide = {};                              // comme args quand on lance « java TraceErreurs » sans argument
        try {
            System.out.println("Fichier : " + vide[0]);
        } catch (ArrayIndexOutOfBoundsException e) {
            montrer(e);
        }
        // Correction : vérifier la longueur avant de lire
        String fichier = vide.length > 0 ? vide[0] : "commandes.txt";
        System.out.println("Correction : fichier utilisé = " + fichier);
    }

    // 3. NumberFormatException : le texte n'est pas un nombre (espace, virgule, lettre)
    static void cas3Nombre() {
        System.out.println("--- 3. NumberFormatException");
        String saisie = "12 ";                           // espace en trop, typique d'une saisie au clavier
        try {
            int quantite = Integer.parseInt(saisie);
            System.out.println(quantite);
        } catch (NumberFormatException e) {
            montrer(e);
        }
        // Correction : enlever les espaces, et prévoir le cas d'un texte invalide
        for (String s : List.of("12 ", "3,5", "abc")) {
            try {
                System.out.println("Correction : \"" + s + "\" -> " + Integer.parseInt(s.strip()));
            } catch (NumberFormatException e) {
                System.out.println("Correction : \"" + s + "\" refusé, demander une nouvelle saisie");
            }
        }
    }

    // 4. ArithmeticException : division entière par zéro
    static void cas4DivisionParZero() {
        System.out.println("--- 4. ArithmeticException");
        int total = 27, nbClients = 0;
        try {
            System.out.println(total / nbClients);
        } catch (ArithmeticException e) {
            montrer(e);
        }
        System.out.println("Correction : " + (nbClients == 0 ? "aucun client, pas de moyenne" : total / nbClients));
    }

    // 5. « Caused by » : une exception en enveloppe une autre ; la vraie cause est la DERNIÈRE
    static void cas5CausedBy() {
        System.out.println("--- 5. Caused by");
        try {
            chargerCommande("quatre");
        } catch (IllegalStateException e) {
            montrer(e);
        }
    }

    static void chargerCommande(String quantite) {
        try {
            Integer.parseInt(quantite);
        } catch (NumberFormatException e) {
            throw new IllegalStateException("Commande illisible", e);   // on garde la cause
        }
    }
}
