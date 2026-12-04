package exemple;

import org.apache.jena.query.Query;
import org.apache.jena.query.QueryExecution;
import org.apache.jena.query.QueryFactory;
import org.apache.jena.query.ResultSet;
import org.apache.jena.query.ResultSetFormatter;
import org.apache.jena.rdf.model.InfModel;
import org.apache.jena.rdf.model.Model;
import org.apache.jena.rdf.model.ModelFactory;
import org.apache.jena.reasoner.Reasoner;
import org.apache.jena.reasoner.ReasonerRegistry;
import org.apache.jena.riot.RDFDataMgr;

/**
 * Premiers pas avec Apache Jena : charger une ontologie OWL, l'interroger en SPARQL,
 * puis laisser un raisonneur déduire les classes définies (Auteur, Lecteur).
 * Exemple Mondo Facto - données fictives.
 */
public class PremierPasJena {

    static final String PREFIXES = """
            PREFIX :     <http://exemple.org/bibliotheque#>
            PREFIX rdf:  <http://www.w3.org/1999/02/22-rdf-syntax-ns#>
            """;

    /** Exécute une requête SPARQL SELECT et affiche le résultat sous forme de tableau. */
    static void afficher(String titre, String requete, Model modele) {
        System.out.println("\n== " + titre + " ==");
        Query query = QueryFactory.create(PREFIXES + requete);
        try (QueryExecution qe = QueryExecution.model(modele).query(query).build()) {
            ResultSet resultats = qe.execSelect();
            // les préfixes de la requête servent aussi à raccourcir l'affichage (:Nadia au lieu de l'URI complète)
            ResultSetFormatter.out(System.out, resultats, query.getPrefixMapping());
        }
    }

    public static void main(String[] args) {
        String fichier = args.length > 0 ? args[0] : "donnees/bibliotheque.ttl";

        // 1. Charger l'ontologie (Turtle, RDF/XML, OWL... Jena devine le format grâce à l'extension)
        Model donnees = RDFDataMgr.loadModel(fichier);
        System.out.println("Triplets chargés : " + donnees.size());

        String auteurs = "SELECT ?personne WHERE { ?personne rdf:type :Auteur } ORDER BY ?personne";
        String lecteurs = "SELECT ?personne WHERE { ?personne rdf:type :Lecteur } ORDER BY ?personne";

        // 2. SPARQL sur les données brutes : personne n'est déclaré « Auteur »
        afficher("Auteurs SANS raisonneur", auteurs, donnees);

        // 3. Ajouter un raisonneur OWL : il calcule les triplets déduits
        Reasoner raisonneur = ReasonerRegistry.getOWLReasoner();
        InfModel deduit = ModelFactory.createInfModel(raisonneur, donnees);

        afficher("Auteurs AVEC raisonneur", auteurs, deduit);
        afficher("Lecteurs AVEC raisonneur", lecteurs, deduit);
        afficher("Livres (Roman est une sous-classe de Livre)",
                "SELECT ?livre WHERE { ?livre rdf:type :Livre FILTER isIRI(?livre) } ORDER BY ?livre", deduit);

        // (FILTER isIRI : on écarte les nœuds anonymes que le raisonneur crée pour ses calculs)

        // 4. Vérifier que l'ontologie est cohérente
        System.out.println("\nOntologie cohérente : " + deduit.validate().isValid());
    }
}
