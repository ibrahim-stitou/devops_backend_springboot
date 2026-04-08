# 📘 Guide Complet d'Intégration GitHub + Jenkins

## 🎯 Objectif

Ce guide vous accompagne pas à pas pour intégrer votre projet Spring Boot avec GitHub et Jenkins pour mettre en place un pipeline CI/CD complet.

---

## 📋 Checklist avant de commencer

- [ ] Java 17 installé
- [ ] Docker installé et fonctionnel
- [ ] Git installé
- [ ] Compte GitHub créé
- [ ] Jenkins installé (ou prêt à installer)
- [ ] Compte Docker Hub créé

---

## 🔵 PARTIE 1 : GitHub

### Étape 1 : Créer un dépôt GitHub

1. Aller sur https://github.com
2. Cliquer sur **New repository**
3. Configurer :
   - Repository name : `devops_backend_springboot`
   - Description : `Mini-projet DevOps avec Spring Boot`
   - Visibility : **Public** ou **Private**
   - ❌ Ne pas initialiser avec README (on en a déjà un)
4. Cliquer sur **Create repository**

### Étape 2 : Pousser le code vers GitHub

```powershell
# Dans le répertoire du projet
cd C:\laragon\www\devops_backend_springboot

# Initialiser Git (si pas déjà fait)
git init

# Ajouter le remote
git remote add origin https://github.com/VOTRE-USERNAME/devops_backend_springboot.git

# Ajouter tous les fichiers
git add .

# Premier commit
git commit -m "Initial commit - DevOps project setup"

# Pousser vers GitHub
git push -u origin main
```

Si vous avez une erreur "main doesn't exist", utilisez :
```powershell
git branch -M main
git push -u origin main
```

### Étape 3 : Créer un Personal Access Token (PAT)

1. Sur GitHub : **Avatar > Settings**
2. En bas à gauche : **Developer settings**
3. **Personal access tokens > Tokens (classic)**
4. **Generate new token (classic)**
5. Configurer :
   - Note : `Jenkins CI/CD`
   - Expiration : `90 days` ou `No expiration`
   - Scopes :
     - ✅ `repo` (tous les sous-items)
     - ✅ `admin:repo_hook` (pour les webhooks)
     - ✅ `workflow`
6. **Generate token**
7. **⚠️ COPIER LE TOKEN** (vous ne le reverrez plus !)

Exemple de token : `ghp_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx`

---

## 🟠 PARTIE 2 : Jenkins

### Étape 1 : Installer Jenkins sur Windows

#### Méthode 1 : Installeur MSI (Recommandé)

1. Télécharger : https://www.jenkins.io/download/
2. Choisir : **Windows** > **LTS** version
3. Exécuter le `.msi`
4. Suivre l'assistant :
   - Port : `8080` (par défaut)
   - Service : Installer comme service Windows
5. Jenkins démarre automatiquement

#### Méthode 2 : Docker

```powershell
docker run -d `
  --name jenkins `
  -p 8080:8080 `
  -p 50000:50000 `
  -v jenkins_home:/var/jenkins_home `
  jenkins/jenkins:lts
```

### Étape 2 : Débloquer Jenkins

1. Ouvrir : http://localhost:8080
2. Récupérer le mot de passe initial :

**Windows (MSI)** :
```powershell
type "C:\Program Files\Jenkins\secrets\initialAdminPassword"
```

**Docker** :
```powershell
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```

3. Copier/coller le mot de passe

### Étape 3 : Configuration initiale

1. **Install suggested plugins** (cliquer et attendre)
2. **Créer le premier utilisateur admin** :
   - Username : `admin`
   - Password : `admin` (ou votre choix)
   - Full name : `Votre Nom`
   - Email : `votre-email@example.com`
3. **Jenkins URL** : `http://localhost:8080/` (laisser par défaut)
4. **Start using Jenkins**

### Étape 4 : Installer les plugins nécessaires

1. **Administrer Jenkins** (Manage Jenkins) > **Plugins**
2. Onglet **Available plugins**
3. Rechercher et cocher :
   - `GitHub Integration Plugin`
   - `Docker Pipeline`
   - `Docker Plugin`
   - `SonarQube Scanner`
   - `JaCoCo`
   - `Email Extension Plugin`
4. Cliquer sur **Install** (en bas)
5. Cocher **Restart Jenkins when installation is complete**
6. Attendre le redémarrage

### Étape 5 : Configurer les outils

1. **Administrer Jenkins** > **Outils** (Tools)

#### JDK Configuration
- Section : **JDK installations**
- **Ajouter JDK**
  - Nom : `JDK17`
  - Décocher "Install automatically"
  - JAVA_HOME : `C:\Program Files\Java\jdk-17` (ajuster selon votre installation)

#### Gradle Configuration
- Section : **Gradle installations**
- **Ajouter Gradle**
  - Nom : `Gradle8`
  - Cocher "Install automatically"
  - Version : `Gradle 8.5`

#### Docker Configuration
- Section : **Docker installations**
- **Ajouter Docker**
  - Nom : `Docker`
  - Cocher "Install automatically"

2. **Sauvegarder** en bas de page

### Étape 6 : Ajouter les Credentials

#### A. GitHub Token

1. **Administrer Jenkins** > **Credentials**
2. Cliquer sur **(global)** sous **Stores scoped to Jenkins**
3. **Add Credentials**
4. Configurer :
   - Kind : `Secret text`
   - Scope : `Global`
   - Secret : `Coller votre GitHub PAT`
   - ID : `github-token`
   - Description : `GitHub Personal Access Token`
5. **Create**

#### B. Docker Hub Credentials

1. Même menu : **Add Credentials**
2. Configurer :
   - Kind : `Username with password`
   - Scope : `Global`
   - Username : `votre-dockerhub-username`
   - Password : `votre-dockerhub-password`
   - ID : `docker-hub-credentials`
   - Description : `Docker Hub Credentials`
3. **Create**

### Étape 7 : Configurer GitHub Server

1. **Administrer Jenkins** > **Système** (System)
2. Descendre à **GitHub**
3. **Add GitHub Server** > **GitHub Server**
4. Configurer :
   - Name : `GitHub`
   - API URL : `https://api.github.com` (par défaut)
   - Credentials : Sélectionner `github-token`
   - ✅ Cocher "Manage hooks"
5. **Test connection** → doit afficher "Credentials verified..."
6. **Sauvegarder**

---

## 🟢 PARTIE 3 : Créer le Pipeline Jenkins

### Étape 1 : Créer le Job

1. Page d'accueil Jenkins : **Nouveau Item** (New Item)
2. Nom : `devops-backend-pipeline`
3. Type : **Pipeline**
4. **OK**

### Étape 2 : Configurer le Pipeline

#### Section General
- Description : `Pipeline CI/CD pour le backend DevOps Spring Boot`
- ✅ Cocher **GitHub project**
  - Project url : `https://github.com/VOTRE-USERNAME/devops_backend_springboot`

#### Section Build Triggers
- ✅ Cocher **GitHub hook trigger for GITScm polling**

#### Section Pipeline
1. Definition : **Pipeline script from SCM**
2. SCM : **Git**
3. Repositories :
   - Repository URL : `https://github.com/VOTRE-USERNAME/devops_backend_springboot.git`
   - Credentials : Sélectionner `github-token`
4. Branches to build :
   - Branch Specifier : `*/main`
5. Script Path : `Jenkinsfile`

### Étape 3 : Sauvegarder et tester

1. **Sauvegarder**
2. **Lancer un build** (Build Now)
3. Cliquer sur le numéro du build (ex: #1)
4. **Console Output** pour voir les logs

---

## 🔗 PARTIE 4 : Configurer le Webhook GitHub

### Option A : Automatique (si "Manage hooks" activé)

Le webhook sera créé automatiquement par Jenkins.

### Option B : Manuel

1. Sur GitHub, aller dans votre dépôt
2. **Settings** > **Webhooks** > **Add webhook**
3. Configurer :
   - Payload URL : `http://VOTRE-IP-JENKINS:8080/github-webhook/`
   - Content type : `application/json`
   - Events : **Just the push event**
   - ✅ Active
4. **Add webhook**

### ⚠️ Important pour localhost

Si Jenkins est sur `localhost`, GitHub ne peut pas envoyer de webhooks.

**Solution temporaire : ngrok**

```powershell
# Installer ngrok : https://ngrok.com/download
ngrok http 8080

# Copier l'URL fournie (ex: https://xxxx.ngrok.io)
# L'utiliser dans le webhook GitHub
```

**Solution alternative : Polling**

Modifier le pipeline pour utiliser le polling au lieu du webhook :
```groovy
triggers {
    pollSCM('H/5 * * * *')  // Vérifie toutes les 5 minutes
}
```

---

## 📊 PARTIE 5 : SonarQube (Optionnel)

### Étape 1 : Démarrer SonarQube

```powershell
docker-compose up -d sonarqube sonar-db
```

Attendre 2-3 minutes, puis accéder à : http://localhost:9000

### Étape 2 : Configuration SonarQube

1. Login : `admin` / `admin`
2. Changer le mot de passe

### Étape 3 : Créer un projet

1. **Create Project** > **Manually**
2. Project key : `devops-backend-springboot`
3. Display name : `DevOps Backend SpringBoot`
4. **Set Up**
5. Choisir : **Locally**
6. **Generate Token**
   - Name : `jenkins`
   - Type : `Global Analysis Token`
   - **Generate**
   - **Copier le token**

### Étape 4 : Configurer SonarQube dans Jenkins

1. **Administrer Jenkins** > **Système**
2. Section **SonarQube servers**
3. **Add SonarQube**
4. Configurer :
   - Name : `SonarQube`
   - Server URL : `http://localhost:9000`
   - Server authentication token :
     - **Add** > **Jenkins**
     - Kind : `Secret text`
     - Secret : `Coller le token SonarQube`
     - ID : `sonarqube-token`
     - **Add**
   - Sélectionner : `sonarqube-token`
5. **Sauvegarder**

---

## ✅ PARTIE 6 : Tester l'intégration complète

### Test 1 : Build manuel

1. Aller sur le pipeline `devops-backend-pipeline`
2. **Lancer un build**
3. Vérifier que toutes les étapes passent :
   - ✅ Checkout
   - ✅ Build
   - ✅ Tests
   - ✅ SonarQube Analysis (si configuré)
   - ✅ Build Docker Image
   - ✅ Push Docker Image (si credentials OK)

### Test 2 : Build automatique via Git Push

1. Modifier un fichier du projet (ex: README.md)
2. Commit et push :
   ```powershell
   git add .
   git commit -m "Test Jenkins integration"
   git push
   ```
3. Vérifier que Jenkins détecte le push et lance un build automatiquement

### Test 3 : Vérifier les résultats

- **Jenkins** : Build #X réussi ✅
- **SonarQube** : http://localhost:9000 → Projet analysé ✅
- **Docker Hub** : Image poussée ✅

---

## 🐛 Dépannage

### Problème : Jenkins ne détecte pas les commits

**Causes possibles** :
- Webhook non configuré
- Jenkins non accessible depuis Internet
- Credentials GitHub invalides

**Solutions** :
1. Vérifier le webhook dans GitHub Settings
2. Utiliser ngrok pour rendre Jenkins accessible
3. Utiliser le polling SCM à la place

### Problème : Build Docker échoue

**Causes** :
- Docker non installé sur la machine Jenkins
- Credentials Docker Hub incorrects

**Solutions** :
```powershell
# Vérifier Docker
docker --version

# Tester login Docker Hub
docker login
```

### Problème : Tests échouent

**Solution** :
```powershell
# Tester localement d'abord
.\gradlew.bat clean test
```

### Problème : SonarQube unavailable

**Solution** :
```powershell
# Vérifier que SonarQube est démarré
docker-compose ps

# Redémarrer si nécessaire
docker-compose restart sonarqube
```

---

## 📝 Commandes de référence rapide

### Git
```powershell
git status
git add .
git commit -m "message"
git push
```

### Gradle
```powershell
.\gradlew.bat clean build
.\gradlew.bat test
.\gradlew.bat bootRun
```

### Docker
```powershell
docker-compose up -d
docker-compose logs -f
docker-compose down
```

### Jenkins CLI (optionnel)
```powershell
# Télécharger jenkins-cli.jar depuis http://localhost:8080/cli/

# Lancer un build
java -jar jenkins-cli.jar -s http://localhost:8080/ build devops-backend-pipeline
```

---

## 🎓 Résumé du workflow CI/CD

```
┌─────────────┐
│  Developer  │
│   (Vous)    │
└──────┬──────┘
       │ git push
       ▼
┌─────────────┐
│   GitHub    │
└──────┬──────┘
       │ webhook
       ▼
┌─────────────┐
│   Jenkins   │
└──────┬──────┘
       │
       ├──► Build avec Gradle
       ├──► Tests automatiques
       ├──► Analyse SonarQube
       ├──► Build Docker Image
       ├──► Push vers Docker Hub
       └──► Déploiement
```

---

## 🎯 Checklist finale

Avant de considérer le projet terminé, vérifier :

- [ ] Code poussé sur GitHub
- [ ] Jenkins opérationnel
- [ ] Pipeline Jenkins créé et fonctionnel
- [ ] Webhook GitHub configuré (ou polling activé)
- [ ] Build automatique fonctionne
- [ ] Tests passent tous
- [ ] SonarQube configuré et analyse le code
- [ ] Image Docker créée et poussée
- [ ] Documentation complète et à jour
- [ ] Credentials sécurisés

---

## 📚 Pour aller plus loin

### Améliorations possibles

1. **Multi-environnements** : Dev, Staging, Production
2. **Tests d'intégration** : Tests avec base de données réelle
3. **Monitoring** : Prometheus + Grafana
4. **Logs centralisés** : ELK Stack
5. **Kubernetes** : Déploiement avec K8s
6. **Infrastructure as Code** : Terraform pour l'infra

### Ressources

- [Jenkins Documentation](https://www.jenkins.io/doc/)
- [GitHub Actions vs Jenkins](https://resources.github.com/ci-cd/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [SonarQube Documentation](https://docs.sonarqube.org/)

---

**🎉 Félicitations ! Votre pipeline DevOps est opérationnel !**

*N'hésitez pas à consulter README.md et QUICK_START.md pour plus d'informations.*

