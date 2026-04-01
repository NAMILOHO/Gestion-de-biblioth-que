// =============================================
// CONFIGURATION ET CRÉATION DE LA BASE MONGODB
// =============================================

// Connexion à MongoDB et sélection de la base
db = db.getSiblingDB("bibliotheque_activites");


// INSERTION DES JOURNAUX D'ACTIVITÉS

// Collection pour les activités des lecteurs
db.activites_lecteurs.insertMany([
    {
        id_lecteur: 1,
        nom_lecteur: "KOUASSI Jean",
        type_activite: "recherche",
        timestamp: new Date("2024-11-01T10:30:00"),
        details: {
            terme_recherche: "base de données",
            nb_resultats: 12,
            duree_recherche_sec: 45
        }
    },
    {
        id_lecteur: 1,
        nom_lecteur: "KOUASSI Jean",
        type_activite: "consultation",
        timestamp: new Date("2024-11-01T10:35:00"),
        details: {
            ref_livre: "LIV001",
            titre_livre: "Introduction aux bases de données",
            page_consultee: 1,
            duree_consultation_sec: 180
        }
    },
    {
        id_lecteur: 1,
        nom_lecteur: "KOUASSI Jean",
        type_activite: "emprunt",
        timestamp: new Date("2024-11-01T10:40:00"),
        details: {
            ref_livre: "LIV001",
            num_exemp: 1,
            date_retour_prevue: new Date("2024-11-15")
        }
    },
    {
        id_lecteur: 2,
        nom_lecteur: "TOURE Aïcha",
        type_activite: "recherche",
        timestamp: new Date("2024-11-05T14:15:00"),
        details: {
            terme_recherche: "algorithmes",
            nb_resultats: 8,
            duree_recherche_sec: 30
        }
    },
    {
        id_lecteur: 2,
        nom_lecteur: "TOURE Aïcha",
        type_activite: "consultation",
        timestamp: new Date("2024-11-05T14:20:00"),
        details: {
            ref_livre: "LIV002",
            titre_livre: "Algorithmes et structures de données",
            page_consultee: 5,
            duree_consultation_sec: 240
        }
    },
    {
        id_lecteur: 2,
        nom_lecteur: "TOURE Aïcha",
        type_activite: "emprunt",
        timestamp: new Date("2024-11-05T14:30:00"),
        details: {
            ref_livre: "LIV002",
            num_exemp: 4,
            date_retour_prevue: new Date("2024-11-19")
        }
    },
    {
        id_lecteur: 3,
        nom_lecteur: "YAO Marcel",
        type_activite: "recherche",
        timestamp: new Date("2024-11-10T09:00:00"),
        details: {
            terme_recherche: "réseaux",
            nb_resultats: 5,
            duree_recherche_sec: 25
        }
    },
    {
        id_lecteur: 3,
        nom_lecteur: "YAO Marcel",
        type_activite: "consultation",
        timestamp: new Date("2024-11-10T09:10:00"),
        details: {
            ref_livre: "LIV003",
            titre_livre: "Réseaux informatiques",
            page_consultee: 3,
            duree_consultation_sec: 300
        }
    },
    {
        id_lecteur: 1,
        nom_lecteur: "KOUASSI Jean",
        type_activite: "recherche",
        timestamp: new Date("2024-11-15T11:00:00"),
        details: {
            terme_recherche: "intelligence artificielle",
            nb_resultats: 10,
            duree_recherche_sec: 50
        }
    },
    {
        id_lecteur: 1,
        nom_lecteur: "KOUASSI Jean",
        type_activite: "consultation",
        timestamp: new Date("2024-11-15T11:05:00"),
        details: {
            ref_livre: "LIV004",
            titre_livre: "Intelligence Artificielle",
            page_consultee: 8,
            duree_consultation_sec: 420
        }
    },
    {
        id_lecteur: 4,
        nom_lecteur: "KONE Fatou",
        type_activite: "clic",
        timestamp: new Date("2024-11-20T16:30:00"),
        details: {
            element_clique: "bouton_recherche",
            page_origine: "accueil"
        }
    },
    {
        id_lecteur: 4,
        nom_lecteur: "KONE Fatou",
        type_activite: "recherche",
        timestamp: new Date("2024-11-20T16:31:00"),
        details: {
            terme_recherche: "gestion projet",
            nb_resultats: 3,
            duree_recherche_sec: 20
        }
    },
    {
        id_lecteur: 5,
        nom_lecteur: "BILE David",
        type_activite: "consultation",
        timestamp: new Date("2024-10-15T10:00:00"),
        details: {
            ref_livre: "LIV002",
            titre_livre: "Algorithmes et structures de données",
            page_consultee: 12,
            duree_consultation_sec: 600
        }
    },
    {
        id_lecteur: 2,
        nom_lecteur: "TOURE Aïcha",
        type_activite: "interaction",
        timestamp: new Date("2024-12-01T13:00:00"),
        details: {
            type_interaction: "ajout_favoris",
            ref_livre: "LIV004",
            titre_livre: "Intelligence Artificielle"
        }
    },
    {
        id_lecteur: 3,
        nom_lecteur: "YAO Marcel",
        type_activite: "consultation",
        timestamp: new Date("2024-11-01T15:00:00"),
        details: {
            ref_livre: "LIV006",
            titre_livre: "Marketing digital",
            page_consultee: 7,
            duree_consultation_sec: 450
        }
    }
]);


// INDEX POUR OPTIMISER LES REQUÊTES

db.activites_lecteurs.createIndex({ id_lecteur: 1, timestamp: -1 });
db.activites_lecteurs.createIndex({ type_activite: 1 });
db.activites_lecteurs.createIndex({ "details.ref_livre": 1 });
db.activites_lecteurs.createIndex({ timestamp: -1 });


// REQUÊTES DE CONSULTATION

// 1. Consulter toutes les activités d'un lecteur donné (Id_lecteur = 1)
db.activites_lecteurs.find(
    { id_lecteur: 1 }
).sort({ timestamp: -1 });

// 2. Suivre les recherches effectuées
db.activites_lecteurs.find(
    { type_activite: "recherche" },
    { 
        nom_lecteur: 1, 
        timestamp: 1, 
        "details.terme_recherche": 1, 
        "details.nb_resultats": 1 
    }
).sort({ timestamp: -1 });

// 3. Suivre les consultations de livres
db.activites_lecteurs.find(
    { type_activite: "consultation" },
    { 
        nom_lecteur: 1, 
        timestamp: 1, 
        "details.titre_livre": 1, 
        "details.duree_consultation_sec": 1 
    }
).sort({ timestamp: -1 });

// 4. Suivre tous les emprunts enregistrés
db.activites_lecteurs.find(
    { type_activite: "emprunt" },
    { 
        nom_lecteur: 1, 
        timestamp: 1, 
        "details.titre_livre": 1, 
        "details.date_retour_prevue": 1 
    }
).sort({ timestamp: -1 });


// AGRÉGATIONS AVANCÉES

// 1. Calculer le temps total de lecture d'un lecteur (Id_lecteur = 1)
db.activites_lecteurs.aggregate([
    {
        $match: {
            id_lecteur: 1,
            type_activite: "consultation"
        }
    },
    {
        $group: {
            _id: "$id_lecteur",
            nom_lecteur: { $first: "$nom_lecteur" },
            temps_total_sec: { $sum: "$details.duree_consultation_sec" },
            nb_consultations: { $sum: 1 }
        }
    },
    {
        $project: {
            _id: 0,
            nom_lecteur: 1,
            temps_total_minutes: { $divide: ["$temps_total_sec", 60] },
            temps_total_heures: { $divide: ["$temps_total_sec", 3600] },
            nb_consultations: 1
        }
    }
]);

// 2. Temps total de lecture pour tous les lecteurs
db.activites_lecteurs.aggregate([
    {
        $match: { type_activite: "consultation" }
    },
    {
        $group: {
            _id: "$id_lecteur",
            nom_lecteur: { $first: "$nom_lecteur" },
            temps_total_sec: { $sum: "$details.duree_consultation_sec" },
            nb_consultations: { $sum: 1 }
        }
    },
    {
        $project: {
            _id: 0,
            id_lecteur: "$_id",
            nom_lecteur: 1,
            temps_total_heures: { 
                $round: [{ $divide: ["$temps_total_sec", 3600] }, 2] 
            },
            nb_consultations: 1
        }
    },
    {
        $sort: { temps_total_heures: -1 }
    }
]);

// 3. Livres les plus consultés
db.activites_lecteurs.aggregate([
    {
        $match: { type_activite: "consultation" }
    },
    {
        $group: {
            _id: "$details.ref_livre",
            titre_livre: { $first: "$details.titre_livre" },
            nb_consultations: { $sum: 1 },
            nb_lecteurs_distincts: { $addToSet: "$id_lecteur" },
            duree_totale_sec: { $sum: "$details.duree_consultation_sec" }
        }
    },
    {
        $project: {
            _id: 0,
            ref_livre: "$_id",
            titre_livre: 1,
            nb_consultations: 1,
            nb_lecteurs_distincts: { $size: "$nb_lecteurs_distincts" },
            duree_moyenne_min: { 
                $round: [{ $divide: ["$duree_totale_sec", 60] }, 2] 
            }
        }
    },
    {
        $sort: { nb_consultations: -1 }
    }
]);

// 4. Termes de recherche les plus fréquents
db.activites_lecteurs.aggregate([
    {
        $match: { type_activite: "recherche" }
    },
    {
        $group: {
            _id: "$details.terme_recherche",
            nb_recherches: { $sum: 1 },
            nb_resultats_moyen: { $avg: "$details.nb_resultats" }
        }
    },
    {
        $project: {
            _id: 0,
            terme_recherche: "$_id",
            nb_recherches: 1,
            nb_resultats_moyen: { $round: ["$nb_resultats_moyen", 0] }
        }
    },
    {
        $sort: { nb_recherches: -1 }
    }
]);

// 5. Activités par type
db.activites_lecteurs.aggregate([
    {
        $group: {
            _id: "$type_activite",
            count: { $sum: 1 }
        }
    },
    {
        $project: {
            _id: 0,
            type_activite: "$_id",
            nombre_activites: "$count"
        }
    },
    {
        $sort: { nombre_activites: -1 }
    }
]);

// 6. Activités par lecteur
db.activites_lecteurs.aggregate([
    {
        $group: {
            _id: "$id_lecteur",
            nom_lecteur: { $first: "$nom_lecteur" },
            nb_total_activites: { $sum: 1 },
            types_activites: { $addToSet: "$type_activite" }
        }
    },
    {
        $project: {
            _id: 0,
            id_lecteur: "$_id",
            nom_lecteur: 1,
            nb_total_activites: 1,
            types_activites: 1
        }
    },
    {
        $sort: { nb_total_activites: -1 }
    }
]);

// 7. Recommandations basées sur les consultations récentes
db.activites_lecteurs.aggregate([
    {
        $match: { 
            type_activite: "consultation",
            timestamp: { $gte: new Date("2024-11-01") }
        }
    },
    {
        $group: {
            _id: "$details.ref_livre",
            titre_livre: { $first: "$details.titre_livre" },
            nb_consultations: { $sum: 1 },
            derniere_consultation: { $max: "$timestamp" }
        }
    },
    {
        $project: {
            _id: 0,
            ref_livre: "$_id",
            titre_livre: 1,
            nb_consultations: 1,
            derniere_consultation: 1
        }
    },
    {
        $sort: { nb_consultations: -1 }
    },
    {
        $limit: 5
    }
]);

// 8. Analyse du comportement de navigation d'un lecteur
db.activites_lecteurs.aggregate([
    {
        $match: { id_lecteur: 1 }
    },
    {
        $group: {
            _id: {
                type_activite: "$type_activite",
                jour: { $dateToString: { format: "%Y-%m-%d", date: "$timestamp" } }
            },
            nombre: { $sum: 1 }
        }
    },
    {
        $sort: { "_id.jour": 1, "_id.type_activite": 1 }
    },
    {
        $project: {
            _id: 0,
            jour: "$_id.jour",
            type_activite: "$_id.type_activite",
            nombre_activites: "$nombre"
        }
    }
]);

// 9. Statistiques globales de la bibliothèque
db.activites_lecteurs.aggregate([
    {
        $facet: {
            total_activites: [
                { $count: "total" }
            ],
            activites_par_type: [
                { $group: { _id: "$type_activite", count: { $sum: 1 } } },
                { $sort: { count: -1 } }
            ],
            lecteurs_actifs: [
                { $group: { _id: "$id_lecteur" } },
                { $count: "total_lecteurs" }
            ],
            activites_recentes: [
                { $match: { timestamp: { $gte: new Date("2024-11-01") } } },
                { $count: "total_recent" }
            ]
        }
    }
]);

// 10. Parcours d'un lecteur (séquence d'activités)
db.activites_lecteurs.find(
    { id_lecteur: 2 },
    { 
        _id: 0,
        type_activite: 1, 
        timestamp: 1, 
        details: 1 
    }
).sort({ timestamp: 1 });


// MISE À JOUR ET SUPPRESSION

// Exemple: Ajouter une nouvelle activité
db.activites_lecteurs.insertOne({
    id_lecteur: 1,
    nom_lecteur: "KOUASSI Jean",
    type_activite: "interaction",
    timestamp: new Date(),
    details: {
        type_interaction: "commentaire",
        ref_livre: "LIV001",
        commentaire: "Très bon livre sur les bases de données"
    }
});

// Exemple: Supprimer les activités anciennes (plus de 2 ans)
db.activites_lecteurs.deleteMany({
    timestamp: { $lt: new Date("2022-01-01") }
});
