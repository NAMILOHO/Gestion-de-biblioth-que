-- 1) Création de la base
CREATE DATABASE IF NOT EXISTS bibliotheque_esatic;
USE bibliotheque_esatic;

-- 2) Création des tables

-- Table LECTEUR
CREATE TABLE IF NOT EXISTS LECTEUR (
    Id_lecteur INT PRIMARY KEY AUTO_INCREMENT,
    Nom_lecteur VARCHAR(100) NOT NULL,
    Prenom_lecteur VARCHAR(100) NOT NULL,
    Email_lecteur VARCHAR(150) UNIQUE NOT NULL,
    Date_inscription TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Table LIVRE
CREATE TABLE IF NOT EXISTS LIVRE (
    Ref_livre VARCHAR(20) PRIMARY KEY,
    Titre_livre VARCHAR(200) NOT NULL,
    Auteur_livre VARCHAR(150) NOT NULL,
    Annee_publication YEAR NOT NULL,
    Categorie_livre VARCHAR(100) NOT NULL,
    dispo_livre BOOLEAN NOT NULL DEFAULT TRUE
);

-- Table EXEMPLAIRE
CREATE TABLE IF NOT EXISTS EXEMPLAIRE (
    Num_exemp INT PRIMARY KEY AUTO_INCREMENT,
    Ref_livre VARCHAR(20) NOT NULL,
    etat_exemp ENUM('Bon','Moyen','Mauvais') NOT NULL DEFAULT 'Bon',
    FOREIGN KEY (Ref_livre) REFERENCES LIVRE(Ref_livre) ON DELETE CASCADE
);

-- Table EMPRUNT
CREATE TABLE IF NOT EXISTS EMPRUNT (
    Id_emp INT PRIMARY KEY AUTO_INCREMENT,
    Num_exemp INT NOT NULL,
    Id_lecteur INT NOT NULL,
    date_emp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_retour_prevue DATE NOT NULL,
    date_retour_effective DATE NULL,
    FOREIGN KEY (Num_exemp) REFERENCES EXEMPLAIRE(Num_exemp) ON DELETE CASCADE,
    FOREIGN KEY (Id_lecteur) REFERENCES LECTEUR(Id_lecteur) ON DELETE CASCADE,
    CHECK (date_retour_prevue > date_emp)
);

-- Table PENALITE
CREATE TABLE IF NOT EXISTS PENALITE (
    Id_penalite INT PRIMARY KEY AUTO_INCREMENT,
    Id_lecteur INT NOT NULL,
    Montant_penal DECIMAL(10,2) NOT NULL,
    Raison_penal TEXT NOT NULL,
    date_penal DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Id_lecteur) REFERENCES LECTEUR(Id_lecteur) ON DELETE CASCADE,
    CHECK (Montant_penal >= 0)
);

-- 3) Insertion des données de test

-- Lecteurs
INSERT INTO LECTEUR (Nom_lecteur, Prenom_lecteur, Email_lecteur, Date_inscription) VALUES
('KOUASSI','Jean','jean.kouassi@esatic.edu.ci','2024-09-01'),
('TOURE','Aïcha','aicha.toure@esatic.edu.ci','2024-09-05'),
('YAO','Marcel','marcel.yao@esatic.edu.ci','2024-09-10'),
('KONE','Fatou','fatou.kone@esatic.edu.ci','2024-09-15'),
('BILE','David','david.bile@esatic.edu.ci','2024-10-01');

-- Livres
INSERT INTO LIVRE (Ref_livre,Titre_livre,Auteur_livre,Annee_publication,Categorie_livre,dispo_livre) VALUES
('LIV001','Introduction aux bases de données','SILUE Kolo',2020,'Informatique',TRUE),
('LIV002','Algorithmes et structures de données','DIALLO Ahmed',2019,'Informatique',TRUE),
('LIV003','Réseaux informatiques','KOFFI Marie',2021,'Informatique',TRUE),
('LIV004','Intelligence Artificielle','BAMBA Serge',2022,'Informatique',TRUE),
('LIV005','Gestion de projet','OUATTARA Paul',2018,'Management',TRUE),
('LIV006','Marketing digital','SANOGO Aminata',2023,'Marketing',TRUE),
('LIV007','Programmation Python','TRAORE Ismael',2021,'Informatique',FALSE),
('LIV008','Cybersécurité avancée','COULIBALY Bintou',2022,'Informatique',TRUE);

-- Exemplaires
INSERT INTO EXEMPLAIRE (Ref_livre,etat_exemp) VALUES
('LIV001','Bon'),('LIV001','Bon'),('LIV001','Moyen'),
('LIV002','Bon'),('LIV002','Bon'),
('LIV003','Bon'),('LIV003','Mauvais'),
('LIV004','Bon'),('LIV004','Bon'),('LIV004','Bon'),
('LIV005','Bon'),
('LIV006','Bon'),('LIV006','Moyen'),
('LIV007','Bon'),
('LIV008','Bon');

-- Emprunts
INSERT INTO EMPRUNT (Num_exemp,Id_lecteur,date_emp,date_retour_prevue,date_retour_effective) VALUES
(1,1,'2024-11-01','2024-11-15','2024-11-14'),
(4,2,'2024-11-05','2024-11-19','2024-11-18'),
(6,3,'2024-11-10','2024-11-24',NULL),
(8,1,'2024-11-15','2024-11-29',NULL),
(2,4,'2024-11-20','2024-12-04',NULL),
(9,2,'2024-12-01','2024-12-15',NULL),
(5,5,'2024-10-15','2024-10-29','2024-11-10'),
(12,3,'2024-11-01','2024-11-15','2024-11-20'),
(1,2,'2024-12-05','2024-12-19',NULL),
(10,1,'2024-12-10','2024-12-24',NULL);

-- Pénalités
INSERT INTO PENALITE (Id_lecteur, Montant_penal, Raison_penal) VALUES
(5,6000,'Retard de 12 jours sur emprunt'),
(3,2500,'Retard de 5 jours sur emprunt');

-- 4) Triggers

DELIMITER //

-- Calcul automatique des pénalités
CREATE TRIGGER calcul_penalite_retour
AFTER UPDATE ON EMPRUNT
FOR EACH ROW
BEGIN
    DECLARE jours_retard INT;
    DECLARE montant_penalite DECIMAL(10,2);

    IF NEW.date_retour_effective IS NOT NULL AND OLD.date_retour_effective IS NULL THEN
        SET jours_retard = DATEDIFF(NEW.date_retour_effective, NEW.date_retour_prevue);
        IF jours_retard > 0 THEN
            SET montant_penalite = jours_retard * 500;
            INSERT INTO PENALITE (Id_lecteur, Montant_penal, Raison_penal, date_penal)
            VALUES (NEW.Id_lecteur, montant_penalite,
                    CONCAT('Retard de ', jours_retard, ' jours sur emprunt #', NEW.Id_emp),
                    NEW.date_retour_effective);
        END IF;
    END IF;
END//

-- Mise à jour disponibilité à l'emprunt
CREATE TRIGGER maj_dispo_emprunt
AFTER INSERT ON EMPRUNT
FOR EACH ROW
BEGIN
    UPDATE LIVRE
    SET dispo_livre = FALSE
    WHERE Ref_livre = (SELECT Ref_livre FROM EXEMPLAIRE WHERE Num_exemp = NEW.Num_exemp);
END//

-- Mise à jour disponibilité au retour
CREATE TRIGGER maj_dispo_retour
AFTER UPDATE ON EMPRUNT
FOR EACH ROW
BEGIN
    DECLARE nb INT;
    DECLARE ref VARCHAR(20);

    IF NEW.date_retour_effective IS NOT NULL AND OLD.date_retour_effective IS NULL THEN
        SELECT Ref_livre INTO ref FROM EXEMPLAIRE WHERE Num_exemp = NEW.Num_exemp;
        SELECT COUNT(*) INTO nb
        FROM EMPRUNT e
        JOIN EXEMPLAIRE ex ON e.Num_exemp = ex.Num_exemp
        WHERE ex.Ref_livre = ref AND e.date_retour_effective IS NULL;

        IF nb = 0 THEN
            UPDATE LIVRE SET dispo_livre = TRUE WHERE Ref_livre = ref;
        END IF;
    END IF;
END//

DELIMITER ;

-- 5) Requêtes d'analyse

-- 5.1 Livres disponibles
SELECT L.Ref_livre, L.Titre_livre, L.Auteur_livre, L.Categorie_livre,
       COUNT(E.Num_exemp) as Nb_exemplaires_disponibles
FROM LIVRE L
JOIN EXEMPLAIRE E ON L.Ref_livre = E.Ref_livre
WHERE L.dispo_livre = TRUE AND E.etat_exemp = 'Bon'
GROUP BY L.Ref_livre, L.Titre_livre, L.Auteur_livre, L.Categorie_livre;

-- 5.2 Historique d'un lecteur (ex: Id_lecteur = 1)
SELECT L.Nom_lecteur, L.Prenom_lecteur, LIV.Titre_livre,
       E.date_emp, E.date_retour_prevue, E.date_retour_effective,
       DATEDIFF(IFNULL(E.date_retour_effective, CURRENT_DATE), E.date_emp) as Duree_emprunt
FROM EMPRUNT E
JOIN LECTEUR L ON E.Id_lecteur = L.Id_lecteur
JOIN EXEMPLAIRE EX ON E.Num_exemp = EX.Num_exemp
JOIN LIVRE LIV ON EX.Ref_livre = LIV.Ref_livre
WHERE L.Id_lecteur = 1
ORDER BY E.date_emp DESC;

-- 5.3 Taux de rotation
SELECT L.Titre_livre, L.Categorie_livre,
       COUNT(E.Id_emp) as Nb_emprunts,
       COUNT(DISTINCT E.Id_lecteur) as Nb_lecteurs_distincts,
       ROUND(COUNT(E.Id_emp) / COUNT(DISTINCT EX.Num_exemp),2) as Taux_rotation
FROM LIVRE L
LEFT JOIN EXEMPLAIRE EX ON L.Ref_livre = EX.Ref_livre
LEFT JOIN EMPRUNT E ON EX.Num_exemp = E.Num_exemp
GROUP BY L.Ref_livre, L.Titre_livre, L.Categorie_livre
ORDER BY Taux_rotation DESC;

-- 5.4 Liste des livres en retard
SELECT L.Nom_lecteur, L.Prenom_lecteur, L.Email_lecteur,
       LIV.Titre_livre, E.date_emp, E.date_retour_prevue,
       DATEDIFF(CURRENT_DATE, E.date_retour_prevue) as Jours_retard,
       DATEDIFF(CURRENT_DATE, E.date_retour_prevue)*500 as Penalite_encourue
FROM EMPRUNT E
JOIN LECTEUR L ON E.Id_lecteur = L.Id_lecteur
JOIN EXEMPLAIRE EX ON E.Num_exemp = EX.Num_exemp
JOIN LIVRE LIV ON EX.Ref_livre = LIV.Ref_livre
WHERE E.date_retour_effective IS NULL AND E.date_retour_prevue < CURRENT_DATE
ORDER BY Jours_retard DESC;

-- 5.5 Lecteurs avec > 3 emprunts en cours
SELECT L.Id_lecteur, L.Nom_lecteur, L.Prenom_lecteur,
       COUNT(E.Id_emp) as Nb_emprunts_en_cours
FROM LECTEUR L
JOIN EMPRUNT E ON L.Id_lecteur = E.Id_lecteur
WHERE E.date_retour_effective IS NULL
GROUP BY L.Id_lecteur, L.Nom_lecteur, L.Prenom_lecteur
HAVING COUNT(E.Id_emp) > 3;

-- 5.6 Nombre de livres empruntés par catégorie
SELECT LIV.Categorie_livre,
       COUNT(DISTINCT LIV.Ref_livre) as Nb_livres_distincts,
       COUNT(E.Id_emp) as Nb_emprunts_total
FROM LIVRE LIV
LEFT JOIN EXEMPLAIRE EX ON LIV.Ref_livre = EX.Ref_livre
LEFT JOIN EMPRUNT E ON EX.Num_exemp = E.Num_exemp
GROUP BY LIV.Categorie_livre
ORDER BY Nb_emprunts_total DESC;

-- 5.7 Pénalités cumulées par lecteur
SELECT L.Id_lecteur, L.Nom_lecteur, L.Prenom_lecteur,
       COUNT(P.Id_penalite) as Nb_penalites,
       SUM(P.Montant_penal) as Total_penalites
FROM LECTEUR L
LEFT JOIN PENALITE P ON L.Id_lecteur = P.Id_lecteur
GROUP BY L.Id_lecteur, L.Nom_lecteur, L.Prenom_lecteur
HAVING SUM(P.Montant_penal) > 0
ORDER BY Total_penalites DESC;

-- 5.8 Livres jamais empruntés
SELECT L.Ref_livre, L.Titre_livre, L.Auteur_livre, L.Categorie_livre
FROM LIVRE L
LEFT JOIN EXEMPLAIRE EX ON L.Ref_livre = EX.Ref_livre
LEFT JOIN EMPRUNT E ON EX.Num_exemp = E.Num_exemp
WHERE E.Id_emp IS NULL
GROUP BY L.Ref_livre, L.Titre_livre, L.Auteur_livre, L.Categorie_livre;

-- 5.9 Livre le plus emprunté
SELECT L.Titre_livre, L.Auteur_livre, L.Categorie_livre,
       COUNT(E.Id_emp) as Nb_emprunts
FROM LIVRE L
JOIN EXEMPLAIRE EX ON L.Ref_livre = EX.Ref_livre
JOIN EMPRUNT E ON EX.Num_exemp = E.Num_exemp
GROUP BY L.Ref_livre, L.Titre_livre, L.Auteur_livre, L.Categorie_livre
ORDER BY Nb_emprunts DESC
LIMIT 1;

-- 5.10 Recommandations pour un lecteur (ex: Id_lecteur = 1)
SELECT LIV.Titre_livre, LIV.Auteur_livre, LIV.Categorie_livre,
       COUNT(E2.Id_emp) AS Popularite
FROM LIVRE LIV
JOIN EXEMPLAIRE EX ON LIV.Ref_livre = EX.Ref_livre
LEFT JOIN EMPRUNT E2 ON EX.Num_exemp = E2.Num_exemp
WHERE LIV.Categorie_livre = (
    -- On sélectionne la catégorie préférée du lecteur 1
    SELECT cat_pref
    FROM (
        SELECT LIV2.Categorie_livre AS cat_pref, COUNT(*) AS nb
        FROM EMPRUNT E
        JOIN EXEMPLAIRE EX2 ON E.Num_exemp = EX2.Num_exemp
        JOIN LIVRE LIV2 ON EX2.Ref_livre = LIV2.Ref_livre
        WHERE E.Id_lecteur = 1
        GROUP BY LIV2.Categorie_livre
        ORDER BY nb DESC
        LIMIT 1
    ) AS t
)
AND LIV.Ref_livre NOT IN (
    SELECT LIV3.Ref_livre
    FROM EMPRUNT E3
    JOIN EXEMPLAIRE EX3 ON E3.Num_exemp = EX3.Num_exemp
    JOIN LIVRE LIV3 ON EX3.Ref_livre = LIV3.Ref_livre
    WHERE E3.Id_lecteur = 1
)
AND LIV.dispo_livre = TRUE
GROUP BY LIV.Ref_livre, LIV.Titre_livre, LIV.Auteur_livre, LIV.Categorie_livre
ORDER BY Popularite DESC
LIMIT 5;


