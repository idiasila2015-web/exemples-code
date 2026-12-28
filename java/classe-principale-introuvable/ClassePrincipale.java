import java.io.File;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

/**
 * Java : corriger « Erreur : impossible de trouver ou de charger la classe principale »
 * (en anglais : Could not find or load main class).
 *
 * Exemple Mondo Tutos (code libre, licence MIT). Aucune bibliothèque à installer. Données fictives.
 *
 * Ce programme tape à votre place de VRAIES commandes javac, java et jar dans le dossier « bac_a_sable »,
 * et affiche ce que Java répond : d'abord la commande qui échoue, puis la commande corrigée.
 * À retenir : java attend le NOM COMPLET d'une classe, et la cherche dans le CLASSPATH (-cp).
 */
public class ClassePrincipale {

    static final Path ICI = Path.of("").toAbsolutePath();
    static final Path SABLE = ICI.resolve("bac_a_sable");
    static final Path JDK = Path.of(System.getProperty("java.home"), "bin");
    static final String SEP = File.pathSeparator;      // « ; » sous Windows, « : » sous Linux et macOS

    public static void main(String[] args) throws Exception {
        preparer();

        // ------------------------------------------------------------------------------------
        titre("1. On a écrit .class après le nom");
        lancer(SABLE, "java", "Bonjour.class");         // ERREUR : « .class » ne fait pas partie du nom
        lancer(SABLE, "java", "Bonjour");               // correction : le nom de la classe, sans extension

        // ------------------------------------------------------------------------------------
        titre("2. La classe est dans un package");
        Path dossierPackage = SABLE.resolve("com").resolve("exemple");
        lancer(dossierPackage, "java", "Facture");      // ERREUR : son vrai nom est com.exemple.Facture
        lancer(SABLE, "java", "com.exemple.Facture");   // correction : depuis la RACINE, avec le nom complet

        // ------------------------------------------------------------------------------------
        titre("3. Les .class sont dans un autre dossier");
        commande(SABLE, "javac", "-encoding", "UTF-8", "-d", "sortie", "com/exemple/Facture.java");
        Path vide = Files.createDirectories(SABLE.resolve("ailleurs"));
        lancer(vide, "java", "com.exemple.Facture");    // ERREUR : rien dans le dossier courant
        lancer(vide, "java", "-cp", "../sortie", "com.exemple.Facture");   // correction : -cp dit où chercher

        // ------------------------------------------------------------------------------------
        titre("4. -cp avec une bibliothèque : le point oublié");
        lancer(SABLE, "java", "-cp", "lib/outils.jar", "Caisse");          // ERREUR : -cp REMPLACE le dossier courant
        lancer(SABLE, "java", "-cp", "." + SEP + "lib/outils.jar", "Caisse");   // correction : « . » + séparateur

        // ------------------------------------------------------------------------------------
        titre("5. Un espace dans le chemin, sans guillemets");
        lancer(SABLE, "java", "-cp", "Mes", "projets", "Bonjour");         // ERREUR : java croit lancer « projets »
        lancer(SABLE, "java", "-cp", "Mes projets", "Bonjour");            // correction : -cp "Mes projets"

        // ------------------------------------------------------------------------------------
        titre("6. java -jar : le jar ne dit pas quelle classe lancer");
        commande(SABLE, "jar", "--create", "--file", "app.jar", "-C", "sortie", ".");
        lancer(SABLE, "java", "-jar", "app.jar");       // ERREUR : pas de Main-Class dans le manifeste
        commande(SABLE, "jar", "--create", "--file", "app.jar",
                "--main-class", "com.exemple.Facture", "-C", "sortie", ".");
        lancer(SABLE, "java", "-jar", "app.jar");       // correction : --main-class à la création du jar

        // ------------------------------------------------------------------------------------
        titre("7. La cousine : la classe est trouvée, mais sans main");
        lancer(SABLE, "java", "SansMain");              // il manque public static void main(String[] args)

        System.out.println();
        System.out.println("-> Réflexe : lire le nom APRÈS « classe principale ». C'est ce que java a cherché.");
        System.out.println("   Ce n'est pas le nom de votre classe ? La commande est mal écrite (cas 1, 5).");
        System.out.println("   C'est le bon nom ? Java ne cherche pas au bon endroit (cas 2, 3, 4).");
    }

    /** Copie les sources dans bac_a_sable, puis les compile avec de vraies commandes javac et jar. */
    static void preparer() throws Exception {
        Path sources = ICI.resolve("sources");
        List<Path> fichiers;
        try (var flux = Files.walk(sources)) {
            fichiers = flux.filter(Files::isRegularFile).toList();
        }
        for (Path f : fichiers) {
            Path cible = SABLE.resolve(sources.relativize(f).toString());
            Files.createDirectories(cible.getParent());
            Files.copy(f, cible, StandardCopyOption.REPLACE_EXISTING);
        }
        Files.createDirectories(SABLE.resolve("lib"));
        executer(SABLE, "javac", "-encoding", "UTF-8", "-d", "biblio", "outils/Tva.java");
        executer(SABLE, "jar", "--create", "--file", "lib/outils.jar", "-C", "biblio", ".");
        executer(SABLE, "javac", "-encoding", "UTF-8", "-cp", "lib/outils.jar",
                "Bonjour.java", "SansMain.java", "Caisse.java", "com/exemple/Facture.java");
        executer(SABLE, "javac", "-encoding", "UTF-8", "-d", "Mes projets", "Bonjour.java");
    }

    /** Affiche puis lance une commande java, et montre sa réponse. */
    static void lancer(Path dossier, String... cmd) throws Exception {
        afficher(dossier, cmd);
        List<String> complet = new ArrayList<>(Arrays.asList(cmd));
        // Options ajoutées sans les afficher : messages en français et accents corrects sur tous les PC.
        complet.addAll(1, List.of("-Duser.language=fr", "-Dstdout.encoding=UTF-8",
                "-Dstderr.encoding=UTF-8", "-Dfile.encoding=UTF-8"));
        String[] lignes = executer(dossier, complet.toArray(new String[0])).strip().split("\\R");
        for (String l : lignes) {
            System.out.println("   " + l);
        }
    }

    /** Affiche puis lance une commande de préparation (javac, jar) qui doit réussir. */
    static void commande(Path dossier, String... cmd) throws Exception {
        afficher(dossier, cmd);
        executer(dossier, cmd);
    }

    static void afficher(Path dossier, String... cmd) {
        List<String> mots = new ArrayList<>();
        for (String m : cmd) {
            mots.add(m.contains(" ") || m.contains(";") ? "\"" + m + "\"" : m);
        }
        String ou = ICI.relativize(dossier).toString().replace('\\', '/');
        System.out.println(ou + "> " + String.join(" ", mots));
    }

    /** Lance le programme du JDK (java, javac, jar) et renvoie tout ce qu'il a écrit. */
    static String executer(Path dossier, String... cmd) throws Exception {
        List<String> reel = new ArrayList<>(Arrays.asList(cmd));
        reel.set(0, JDK.resolve(cmd[0]).toString());
        ProcessBuilder pb = new ProcessBuilder(reel).directory(dossier.toFile()).redirectErrorStream(true);
        pb.environment().remove("CLASSPATH");           // une variable CLASSPATH du PC fausserait la démonstration
        Process p = pb.start();
        String texte = new String(p.getInputStream().readAllBytes(), StandardCharsets.UTF_8);
        if (p.waitFor() != 0 && !cmd[0].equals("java")) {
            throw new IllegalStateException(String.join(" ", cmd) + "\n" + texte);
        }
        return texte;
    }

    static void titre(String texte) {
        System.out.println();
        System.out.println("--- " + texte);
    }
}
