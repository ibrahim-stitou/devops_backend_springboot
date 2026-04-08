# 🚀 DevOps Backend SpringBoot

Mini-projet DevOps pour démontrer l'intégration de GitHub Actions, Jenkins, Docker et SonarQube.

## 📋 Table des matières
- [Technologies utilisées](#-technologies-utilisées)
- [Prérequis](#-prérequis)
- [Installation et démarrage](#-installation-et-démarrage)
- [Docker](#-docker)
- [Jenkins](#-jenkins)
- [GitHub Actions](#-github-actions)
- [SonarQube](#-sonarqube)
- [API Endpoints](#-api-endpoints)
- [Tests](#-tests)

---

## 🛠 Technologies utilisées

- **Java 17**
- **Spring Boot 4.0.3**
- **Gradle 8.x**
- **Docker & Docker Compose**
- **Jenkins**
- **GitHub Actions**
- **SonarQube**
- **JaCoCo** (Code Coverage)

---

## 📦 Prérequis

Avant de commencer, assurez-vous d'avoir installé :

- Java 17 ou supérieur
- Docker et Docker Compose
- Git
- Gradle (optionnel, le wrapper est inclus)
- Jenkins (pour CI/CD local)
- Un compte GitHub
- Un compte Docker Hub (pour pousser les images)

---

## 🚀 Installation et démarrage

### 1. Cloner le projet

```bash
git clone https://github.com/votre-username/devops_backend_springboot.git
cd devops_backend_springboot
```

### 2. Build l'application (Windows)

```powershell
# Donner les permissions d'exécution (si nécessaire)
.\gradlew.bat clean build
```

### 3. Exécuter l'application localement

```powershell
.\gradlew.bat bootRun
```

L'application sera accessible sur : **http://localhost:8080**

### 4. Exécuter les tests

```powershell
.\gradlew.bat test
```

### 5. Générer le rapport de couverture de code

```powershell
.\gradlew.bat jacocoTestReport
```

Le rapport sera disponible dans : `build/reports/jacoco/test/html/index.html`

---

## 🐳 Docker

### Build l'image Docker

```powershell
docker build -t devops-backend-springboot:latest .
```

### Exécuter le conteneur

```powershell
docker run -d -p 8080:8080 --name devops-backend devops-backend-springboot:latest
```

### Arrêter et supprimer le conteneur

```powershell
docker stop devops-backend
docker rm devops-backend
```

### Utiliser Docker Compose

#### Démarrer tous les services (App + PostgreSQL + SonarQube)

```powershell
docker-compose up -d
```

#### Démarrer uniquement l'application

```powershell
docker-compose up -d app
```

#### Voir les logs

```powershell
docker-compose logs -f app
```

#### Arrêter tous les services

```powershell
docker-compose down
```

#### Arrêter et supprimer les volumes

```powershell
docker-compose down -v
```

### Pousser l'image vers Docker Hub

```powershell
# 1. Se connecter à Docker Hub
docker login

# 2. Tagger l'image
docker tag devops-backend-springboot:latest votre-username/devops-backend-springboot:latest

# 3. Pousser l'image
docker push votre-username/devops-backend-springboot:latest
```

---

## 🔧 Jenkins

### Configuration de Jenkins

1. **Installer Jenkins** : [Télécharger Jenkins](https://www.jenkins.io/download/)

2. **Installer les plugins nécessaires** :
   - Docker Pipeline
   - SonarQube Scanner
   - JaCoCo
   - Email Extension Plugin
   - Git Plugin

3. **Configurer les outils globaux** (Administrer Jenkins > Outils) :
   - **JDK 17** : Nom = `JDK17`
   - **Gradle 8** : Nom = `Gradle8`
   - **Docker** : Installer automatiquement

4. **Configurer SonarQube** (Administrer Jenkins > Système) :
   - Ajouter un serveur SonarQube
   - Nom : `SonarQube`
   - URL du serveur : `http://localhost:9000`
   - Token d'authentification : Générer depuis SonarQube

5. **Ajouter les credentials Docker Hub** :
   - Aller dans : Administrer Jenkins > Credentials
   - Ajouter : Username/Password
   - ID : `docker-hub-credentials`
   - Username : votre username Docker Hub
   - Password : votre mot de passe Docker Hub

### Créer un pipeline Jenkins

1. Nouveau Item > Pipeline
2. Nom : `devops-backend-pipeline`
3. Dans la section **Pipeline** :
   - Definition : Pipeline script from SCM
   - SCM : Git
   - Repository URL : URL de votre dépôt GitHub
   - Script Path : `Jenkinsfile`
4. Sauvegarder et Lancer le build

### Commandes Jenkins CLI (optionnel)

```powershell
# Déclencher un build
java -jar jenkins-cli.jar -s http://localhost:8080/ build devops-backend-pipeline
```

---

## ⚙️ GitHub Actions

### Configuration des Secrets GitHub

Allez dans votre dépôt GitHub : **Settings > Secrets and variables > Actions**

Ajoutez les secrets suivants :

| Secret Name | Description | Exemple |
|------------|-------------|---------|
| `DOCKER_USERNAME` | Votre username Docker Hub | `johndoe` |
| `DOCKER_PASSWORD` | Votre mot de passe Docker Hub | `********` |
| `SONAR_TOKEN` | Token d'authentification SonarQube | `squ_xxxxxxxxxxxxx` |
| `SONAR_HOST_URL` | URL de votre serveur SonarQube | `https://sonarcloud.io` |
| `SERVER_HOST` | IP du serveur de déploiement | `192.168.1.100` |
| `SERVER_USERNAME` | Username SSH du serveur | `ubuntu` |
| `SERVER_SSH_KEY` | Clé privée SSH | `-----BEGIN RSA...` |

### Workflow disponibles

Le workflow `.github/workflows/ci-cd.yml` s'exécute automatiquement sur :
- **Push** vers les branches `main` et `develop`
- **Pull Request** vers les branches `main` et `develop`
- **Manuellement** via l'onglet Actions

### Étapes du workflow

1. **Build and Test** : Compile et teste l'application
2. **SonarQube Analysis** : Analyse la qualité du code
3. **Docker Build Push** : Construit et pousse l'image Docker
4. **Deploy** : Déploie sur le serveur de production

### Déclencher manuellement le workflow

```bash
# Depuis GitHub : Actions > CI/CD Pipeline > Run workflow
```

---

## 📊 SonarQube

### Démarrer SonarQube avec Docker Compose

```powershell
docker-compose up -d sonarqube sonar-db
```

### Accéder à SonarQube

- URL : **http://localhost:9000**
- Login par défaut : `admin`
- Mot de passe par défaut : `admin` (vous devrez le changer)

### Configurer le projet dans SonarQube

1. Créer un nouveau projet :
   - Project key : `devops-backend-springboot`
   - Display name : `DevOps Backend SpringBoot`

2. Générer un token :
   - My Account > Security > Generate Token
   - Copier le token généré

3. Utiliser le token dans Jenkins ou GitHub Actions

### Analyser le projet localement

```powershell
.\gradlew.bat sonar `
  -Dsonar.projectKey=devops-backend-springboot `
  -Dsonar.host.url=http://localhost:9000 `
  -Dsonar.login=votre-token-ici
```

### Voir le rapport

Après l'analyse, le rapport sera disponible sur : **http://localhost:9000/dashboard?id=devops-backend-springboot**

---

## 🌐 API Endpoints

### Health Check

```bash
GET http://localhost:8080/api/health
```

**Réponse :**
```json
{
  "status": "UP",
  "message": "Application is running!",
  "version": "1.0.0"
}
```

### Hello World

```bash
GET http://localhost:8080/api/hello
```

**Réponse :**
```json
{
  "message": "Hello from DevOps Backend!"
}
```

### Actuator Health

```bash
GET http://localhost:8080/actuator/health
```

---

## 🧪 Tests

### Exécuter tous les tests

```powershell
.\gradlew.bat test
```

### Exécuter un test spécifique

```powershell
.\gradlew.bat test --tests DevopsBackendSpringbootApplicationTests
```

### Voir le rapport de tests

Le rapport HTML est disponible dans : `build/reports/tests/test/index.html`

### Coverage avec JaCoCo

```powershell
.\gradlew.bat jacocoTestReport
```

Rapport disponible dans : `build/reports/jacoco/test/html/index.html`

---

## 📁 Structure du projet

```
devops_backend_springboot/
├── .github/
│   └── workflows/
│       └── ci-cd.yml          # Workflow GitHub Actions
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── org/example/devops_backend_springboot/
│   │   │       ├── DevopsBackendSpringbootApplication.java
│   │   │       └── controller/
│   │   │           └── HealthController.java
│   │   └── resources/
│   │       └── application.properties
│   └── test/
│       └── java/
│           └── org/example/devops_backend_springboot/
│               └── DevopsBackendSpringbootApplicationTests.java
├── build.gradle               # Configuration Gradle
├── Dockerfile                 # Image Docker
├── docker-compose.yml         # Orchestration Docker
├── Jenkinsfile               # Pipeline Jenkins
├── sonar-project.properties  # Configuration SonarQube
├── .dockerignore             # Fichiers à ignorer dans Docker
└── README.md                 # Ce fichier
```

---

## 🔗 Ressources utiles

- [Spring Boot Documentation](https://spring.io/projects/spring-boot)
- [Docker Documentation](https://docs.docker.com/)
- [Jenkins Documentation](https://www.jenkins.io/doc/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [SonarQube Documentation](https://docs.sonarqube.org/)

---

## 📝 License

Ce projet est à des fins éducatives uniquement.

---

## 👨‍💻 Auteur

Projet DevOps - Mini-projet d'étude

---

## 🤝 Contribution

Les contributions sont les bienvenues ! N'hésitez pas à ouvrir une issue ou une pull request.

---

**Bon DevOps ! 🚀**

