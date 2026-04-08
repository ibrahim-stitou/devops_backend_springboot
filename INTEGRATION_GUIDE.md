# 🔗 Guide d'Intégration GitHub avec Jenkins

Ce guide vous explique comment intégrer votre projet GitHub avec Jenkins pour automatiser le processus CI/CD.

---

## 📋 Table des matières
1. [Prérequis](#prérequis)
2. [Installation de Jenkins](#installation-de-jenkins)
3. [Configuration initiale de Jenkins](#configuration-initiale-de-jenkins)
4. [Installation des plugins nécessaires](#installation-des-plugins-nécessaires)
5. [Configuration des outils globaux](#configuration-des-outils-globaux)
6. [Configuration de GitHub](#configuration-de-github)
7. [Création du webhook GitHub](#création-du-webhook-github)
8. [Création du pipeline Jenkins](#création-du-pipeline-jenkins)
9. [Configuration de SonarQube](#configuration-de-sonarqube)
10. [Configuration Docker Hub](#configuration-docker-hub)
11. [Test de l'intégration](#test-de-lintégration)
12. [Dépannage](#dépannage)

---

## 🔧 Prérequis

Avant de commencer, assurez-vous d'avoir :

- [ ] Un compte GitHub
- [ ] Un dépôt GitHub contenant ce projet
- [ ] Jenkins installé (voir section suivante)
- [ ] Docker installé sur la machine Jenkins
- [ ] Accès administrateur à Jenkins
- [ ] Un compte Docker Hub
- [ ] SonarQube installé (optionnel mais recommandé)

---

## 📥 Installation de Jenkins

### Sur Windows

1. **Télécharger Jenkins** :
   - Aller sur : https://www.jenkins.io/download/
   - Télécharger le fichier `.msi` pour Windows

2. **Installer Jenkins** :
   ```powershell
   # Exécuter le fichier .msi téléchargé
   # Suivre l'assistant d'installation
   # Port par défaut : 8080
   ```

3. **Démarrer Jenkins** :
   ```powershell
   # Jenkins démarre automatiquement comme service Windows
   # Accéder à : http://localhost:8080
   ```

4. **Débloquer Jenkins** :
   ```powershell
   # Le mot de passe initial se trouve dans :
   type "C:\Program Files\Jenkins\secrets\initialAdminPassword"
   ```

### Avec Docker (Alternative)

```powershell
docker run -d `
  --name jenkins `
  -p 8080:8080 `
  -p 50000:50000 `
  -v jenkins_home:/var/jenkins_home `
  -v /var/run/docker.sock:/var/run/docker.sock `
  jenkins/jenkins:lts
```

Récupérer le mot de passe initial :
```powershell
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```

---

## ⚙️ Configuration initiale de Jenkins

### 1. Premier démarrage

1. Ouvrir : **http://localhost:8080**
2. Entrer le **mot de passe administrateur initial**
3. Sélectionner : **Install suggested plugins**
4. Créer un compte administrateur :
   - Username : `admin`
   - Password : `votre-mot-de-passe`
   - Full name : `Votre Nom`
   - Email : `votre-email@example.com`
5. Confirmer l'URL Jenkins : `http://localhost:8080/`
6. Cliquer sur **Start using Jenkins**

---

## 🔌 Installation des plugins nécessaires

### Aller dans : **Administrer Jenkins > Plugins > Available plugins**

Installer les plugins suivants :

#### Plugins essentiels :
- [x] **Git** (normalement déjà installé)
- [x] **GitHub Integration Plugin**
- [x] **Pipeline**
- [x] **Docker Pipeline**
- [x] **Docker Plugin**

#### Plugins pour la qualité du code :
- [x] **SonarQube Scanner**
- [x] **JaCoCo**

#### Plugins pour les notifications :
- [x] **Email Extension Plugin**
- [x] **Slack Notification Plugin** (optionnel)

#### Plugins pour les rapports :
- [x] **JUnit Plugin**
- [x] **HTML Publisher**

### Installation :

1. Cocher tous les plugins nécessaires
2. Cliquer sur **Install**
3. Cocher **Restart Jenkins when installation is complete**
4. Attendre le redémarrage

---

## 🛠 Configuration des outils globaux

### Aller dans : **Administrer Jenkins > Outils**

### 1. Configuration JDK

1. Trouver la section **JDK installations**
2. Cliquer sur **Ajouter JDK**
3. Configurer :
   - Nom : `JDK17`
   - Décocher "Install automatically" si Java est déjà installé
   - JAVA_HOME : `C:\Program Files\Java\jdk-17` (ou votre chemin)
   
   OU
   
   - Cocher "Install automatically"
   - Sélectionner la version Java 17

### 2. Configuration Gradle

1. Trouver la section **Gradle installations**
2. Cliquer sur **Ajouter Gradle**
3. Configurer :
   - Nom : `Gradle8`
   - Cocher "Install automatically"
   - Version : `8.5`

### 3. Configuration Docker

1. Trouver la section **Docker installations**
2. Cliquer sur **Ajouter Docker**
3. Configurer :
   - Nom : `Docker`
   - Cocher "Install automatically"
   - Download from docker.com

### 4. Configuration SonarQube Scanner

1. Trouver la section **SonarQube Scanner installations**
2. Cliquer sur **Ajouter SonarQube Scanner**
3. Configurer :
   - Nom : `SonarQube Scanner`
   - Cocher "Install automatically"
   - Version : Latest

### Sauvegarder la configuration

---

## 🔐 Configuration de GitHub

### 1. Créer un Personal Access Token (PAT)

1. Aller sur GitHub : **Settings > Developer settings > Personal access tokens > Tokens (classic)**
2. Cliquer sur **Generate new token (classic)**
3. Configurer :
   - Note : `Jenkins CI/CD`
   - Expiration : `No expiration` (ou 90 days pour plus de sécurité)
   - Scopes :
     - [x] `repo` (tous)
     - [x] `admin:repo_hook` (pour les webhooks)
     - [x] `workflow` (pour GitHub Actions)
4. Cliquer sur **Generate token**
5. **COPIER LE TOKEN** (vous ne pourrez plus le voir après !)

### 2. Ajouter le token dans Jenkins

1. Aller dans Jenkins : **Administrer Jenkins > Credentials > System > Global credentials**
2. Cliquer sur **Add Credentials**
3. Configurer :
   - Kind : `Secret text`
   - Scope : `Global`
   - Secret : `coller-votre-token-github`
   - ID : `github-token`
   - Description : `GitHub Personal Access Token`
4. Cliquer sur **Create**

### 3. Configuration du serveur GitHub dans Jenkins

1. Aller dans : **Administrer Jenkins > Système**
2. Trouver la section **GitHub**
3. Cliquer sur **Ajouter un serveur GitHub**
4. Configurer :
   - Name : `GitHub`
   - API URL : `https://api.github.com` (par défaut)
   - Credentials : Sélectionner `github-token`
   - Cocher "Manage hooks"
5. Cliquer sur **Test connection** pour vérifier
6. Sauvegarder

---

## 🪝 Création du webhook GitHub

### Méthode automatique (recommandée)

Si vous avez configuré "Manage hooks" dans Jenkins, les webhooks seront créés automatiquement.

### Méthode manuelle

1. Aller sur votre dépôt GitHub : **Settings > Webhooks > Add webhook**
2. Configurer :
   - Payload URL : `http://votre-jenkins-url:8080/github-webhook/`
   - Content type : `application/json`
   - Secret : (laisser vide ou ajouter un secret)
   - Events :
     - [x] Just the push event
     - OU [x] Let me select individual events :
       - [x] Pushes
       - [x] Pull requests
3. Cocher **Active**
4. Cliquer sur **Add webhook**

### ⚠️ Important pour l'accès local

Si Jenkins tourne en local (localhost), GitHub ne pourra pas envoyer de webhooks.

**Solutions** :

#### Option 1 : ngrok (pour test)
```powershell
# Installer ngrok : https://ngrok.com/download
ngrok http 8080
# Utiliser l'URL fournie (ex: https://xxxx.ngrok.io) dans le webhook
```

#### Option 2 : Polling SCM
Au lieu d'un webhook, utiliser le polling dans le pipeline :
```groovy
triggers {
    pollSCM('H/5 * * * *')  // Vérifie toutes les 5 minutes
}
```

---

## 🚀 Création du pipeline Jenkins

### 1. Créer un nouveau pipeline

1. Cliquer sur **Nouveau Item**
2. Entrer le nom : `devops-backend-pipeline`
3. Sélectionner : **Pipeline**
4. Cliquer sur **OK**

### 2. Configuration générale

1. Description : `Pipeline CI/CD pour le backend DevOps Spring Boot`
2. Cocher **GitHub project**
   - Project url : `https://github.com/votre-username/devops_backend_springboot`

### 3. Configuration Build Triggers

Cocher **GitHub hook trigger for GITScm polling**

### 4. Configuration Pipeline

1. Definition : **Pipeline script from SCM**
2. SCM : **Git**
3. Repositories :
   - Repository URL : `https://github.com/votre-username/devops_backend_springboot.git`
   - Credentials : Sélectionner `github-token`
4. Branches to build :
   - Branch Specifier : `*/main` (ou `*/develop`)
5. Script Path : `Jenkinsfile`

### 5. Sauvegarder

---

## 📊 Configuration de SonarQube

### 1. Démarrer SonarQube

```powershell
# Avec Docker Compose
docker-compose up -d sonarqube sonar-db
```

Accéder à : **http://localhost:9000**

### 2. Configuration initiale de SonarQube

1. Login : `admin` / `admin`
2. Changer le mot de passe

### 3. Créer un projet dans SonarQube

1. Cliquer sur **Create Project**
2. Project key : `devops-backend-springboot`
3. Display name : `DevOps Backend SpringBoot`
4. Cliquer sur **Set Up**

### 4. Générer un token SonarQube

1. **My Account > Security > Generate Token**
2. Name : `jenkins`
3. Type : `Global Analysis Token`
4. Cliquer sur **Generate**
5. **COPIER LE TOKEN**

### 5. Ajouter le token dans Jenkins

1. **Administrer Jenkins > Credentials > System > Global credentials**
2. **Add Credentials**
3. Configurer :
   - Kind : `Secret text`
   - Scope : `Global`
   - Secret : `coller-votre-token-sonarqube`
   - ID : `sonarqube-token`
   - Description : `SonarQube Token`
4. **Create**

### 6. Configuration du serveur SonarQube dans Jenkins

1. **Administrer Jenkins > Système**
2. Trouver la section **SonarQube servers**
3. Cliquer sur **Add SonarQube**
4. Configurer :
   - Name : `SonarQube`
   - Server URL : `http://localhost:9000`
   - Server authentication token : Sélectionner `sonarqube-token`
5. Sauvegarder

---

## 🐳 Configuration Docker Hub

### 1. Ajouter les credentials Docker Hub dans Jenkins

1. **Administrer Jenkins > Credentials > System > Global credentials**
2. **Add Credentials**
3. Configurer :
   - Kind : `Username with password`
   - Scope : `Global`
   - Username : `votre-username-dockerhub`
   - Password : `votre-password-dockerhub`
   - ID : `docker-hub-credentials`
   - Description : `Docker Hub Credentials`
4. **Create**

---

## ✅ Test de l'intégration

### 1. Déclencher un build manuellement

1. Aller sur le pipeline : `devops-backend-pipeline`
2. Cliquer sur **Lancer un build**
3. Observer l'exécution dans **Console Output**

### 2. Vérifier les étapes

Le pipeline devrait exécuter :
- ✅ Checkout du code depuis GitHub
- ✅ Build avec Gradle
- ✅ Exécution des tests
- ✅ Analyse SonarQube
- ✅ Build de l'image Docker
- ✅ Push vers Docker Hub
- ✅ Déploiement (si configuré)

### 3. Test avec un commit

1. Faire un changement dans le code
2. Commit et push vers GitHub :
   ```bash
   git add .
   git commit -m "Test Jenkins integration"
   git push origin main
   ```
3. Vérifier que Jenkins détecte le push et lance automatiquement un build

### 4. Vérifier les résultats

- **Jenkins** : Build réussi ✅
- **SonarQube** : Rapport d'analyse disponible
- **Docker Hub** : Image poussée avec le bon tag
- **Email** : Notification reçue (si configuré)

---

## 🐛 Dépannage

### Problème : Jenkins ne détecte pas les commits GitHub

**Solutions** :
1. Vérifier que le webhook est bien configuré dans GitHub
2. Vérifier que Jenkins est accessible depuis Internet (utiliser ngrok pour test local)
3. Utiliser le polling SCM comme alternative

### Problème : Erreur "Permission denied" avec Docker

**Solution Windows** :
```powershell
# Ajouter l'utilisateur Jenkins au groupe docker-users
net localgroup docker-users "Jenkins" /add
# Redémarrer le service Jenkins
```

### Problème : Erreur SonarQube "Unauthorized"

**Solutions** :
1. Vérifier que le token SonarQube est valide
2. Vérifier que le serveur SonarQube est bien accessible depuis Jenkins
3. Régénérer un nouveau token si nécessaire

### Problème : Build Gradle échoue

**Solutions** :
1. Vérifier que JDK 17 est bien configuré
2. Sur Windows, utiliser `bat` au lieu de `sh` dans le Jenkinsfile :
   ```groovy
   bat './gradlew.bat clean build'
   ```
3. Vérifier que Gradle wrapper a les bonnes permissions

### Problème : Docker Hub push échoue

**Solutions** :
1. Vérifier les credentials Docker Hub dans Jenkins
2. Se connecter manuellement : `docker login`
3. Vérifier que le nom de l'image est correct (username/image:tag)

---

## 📝 Jenkinsfile pour Windows

Si vous utilisez Jenkins sur Windows, modifiez le Jenkinsfile :

```groovy
pipeline {
    agent any
    
    stages {
        stage('Build') {
            steps {
                bat '.\\gradlew.bat clean build -x test'
            }
        }
        
        stage('Test') {
            steps {
                bat '.\\gradlew.bat test'
            }
        }
        
        // ... autres stages
    }
}
```

---

## 🔄 Pipeline multibranches (optionnel)

Pour gérer plusieurs branches (main, develop, feature/*) :

1. **Nouveau Item > Multibranch Pipeline**
2. Branch Sources : **GitHub**
3. Credentials : Sélectionner `github-token`
4. Repository URL : URL de votre dépôt
5. Behaviors :
   - Discover branches
   - Discover pull requests from origin
6. Sauvegarder

Jenkins créera automatiquement un pipeline pour chaque branche !

---

## 📧 Configuration des notifications Email

1. **Administrer Jenkins > Système**
2. Section **Extended E-mail Notification** :
   - SMTP server : `smtp.gmail.com`
   - SMTP Port : `587`
   - Credentials : Ajouter email/password
   - Use TLS : ✅
3. Modifier le Jenkinsfile pour ajouter votre email

---

## 🎯 Checklist finale

Avant de mettre en production, vérifier :

- [ ] Jenkins accessible et sécurisé
- [ ] GitHub webhook configuré et fonctionnel
- [ ] Pipeline s'exécute avec succès
- [ ] Tests passent tous
- [ ] Analyse SonarQube génère un rapport
- [ ] Image Docker est créée et poussée
- [ ] Notifications configurées
- [ ] Documentation à jour
- [ ] Credentials sécurisés

---

## 📚 Ressources complémentaires

- [Jenkins Documentation](https://www.jenkins.io/doc/)
- [GitHub Webhooks](https://docs.github.com/en/developers/webhooks-and-events/webhooks)
- [Jenkins Pipeline Syntax](https://www.jenkins.io/doc/book/pipeline/syntax/)
- [SonarQube avec Jenkins](https://docs.sonarqube.org/latest/analysis/scan/sonarscanner-for-jenkins/)

---

**Félicitations ! 🎉 Votre intégration GitHub-Jenkins est maintenant complète !**

Pour toute question, consultez la documentation ou ouvrez une issue sur GitHub.

