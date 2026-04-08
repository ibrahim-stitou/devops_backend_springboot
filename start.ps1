# Script de démarrage rapide pour le projet DevOps Backend

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  DevOps Backend SpringBoot" -ForegroundColor Cyan
Write-Host "  Script de démarrage rapide" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Fonction pour afficher un menu
function Show-Menu {
    Write-Host "Que voulez-vous faire ?" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "1. Build le projet" -ForegroundColor Green
    Write-Host "2. Exécuter les tests" -ForegroundColor Green
    Write-Host "3. Générer le rapport de couverture" -ForegroundColor Green
    Write-Host "4. Lancer l'application" -ForegroundColor Green
    Write-Host "5. Build l'image Docker" -ForegroundColor Green
    Write-Host "6. Démarrer avec Docker Compose" -ForegroundColor Green
    Write-Host "7. Analyse SonarQube" -ForegroundColor Green
    Write-Host "8. Tout nettoyer" -ForegroundColor Green
    Write-Host "9. Arrêter les conteneurs Docker" -ForegroundColor Green
    Write-Host "0. Quitter" -ForegroundColor Red
    Write-Host ""
}

# Fonction pour build le projet
function Build-Project {
    Write-Host "Building le projet..." -ForegroundColor Yellow
    .\gradlew.bat clean build
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Build réussi!" -ForegroundColor Green
    } else {
        Write-Host "❌ Build échoué!" -ForegroundColor Red
    }
}

# Fonction pour exécuter les tests
function Run-Tests {
    Write-Host "Exécution des tests..." -ForegroundColor Yellow
    .\gradlew.bat test
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Tests réussis!" -ForegroundColor Green
        Write-Host "Rapport disponible dans: build\reports\tests\test\index.html" -ForegroundColor Cyan
    } else {
        Write-Host "❌ Tests échoués!" -ForegroundColor Red
    }
}

# Fonction pour générer le rapport de couverture
function Generate-Coverage {
    Write-Host "Génération du rapport de couverture..." -ForegroundColor Yellow
    .\gradlew.bat test jacocoTestReport
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Rapport généré!" -ForegroundColor Green
        Write-Host "Rapport disponible dans: build\reports\jacoco\test\html\index.html" -ForegroundColor Cyan
    } else {
        Write-Host "❌ Génération échouée!" -ForegroundColor Red
    }
}

# Fonction pour lancer l'application
function Start-Application {
    Write-Host "Démarrage de l'application..." -ForegroundColor Yellow
    Write-Host "L'application sera accessible sur: http://localhost:8080" -ForegroundColor Cyan
    .\gradlew.bat bootRun
}

# Fonction pour build l'image Docker
function Build-DockerImage {
    Write-Host "Build de l'image Docker..." -ForegroundColor Yellow
    docker build -t devops-backend-springboot:latest .
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Image Docker créée!" -ForegroundColor Green
        Write-Host "Pour lancer: docker run -d -p 8080:8080 devops-backend-springboot:latest" -ForegroundColor Cyan
    } else {
        Write-Host "❌ Build Docker échoué!" -ForegroundColor Red
    }
}

# Fonction pour démarrer avec Docker Compose
function Start-DockerCompose {
    Write-Host "Démarrage avec Docker Compose..." -ForegroundColor Yellow
    docker-compose up -d
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Services démarrés!" -ForegroundColor Green
        Write-Host "Application: http://localhost:8080" -ForegroundColor Cyan
        Write-Host "SonarQube: http://localhost:9000" -ForegroundColor Cyan
    } else {
        Write-Host "❌ Démarrage échoué!" -ForegroundColor Red
    }
}

# Fonction pour l'analyse SonarQube
function Run-SonarAnalysis {
    Write-Host "Analyse SonarQube..." -ForegroundColor Yellow
    Write-Host "Assurez-vous que SonarQube est démarré sur http://localhost:9000" -ForegroundColor Cyan

    $token = Read-Host "Entrez votre token SonarQube (ou appuyez sur Entrée pour utiliser localhost sans token)"

    if ($token) {
        .\gradlew.bat sonar -Dsonar.projectKey=devops-backend-springboot -Dsonar.host.url=http://localhost:9000 -Dsonar.login=$token
    } else {
        .\gradlew.bat sonar -Dsonar.projectKey=devops-backend-springboot -Dsonar.host.url=http://localhost:9000
    }

    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Analyse réussie!" -ForegroundColor Green
        Write-Host "Voir le rapport sur: http://localhost:9000/dashboard?id=devops-backend-springboot" -ForegroundColor Cyan
    } else {
        Write-Host "❌ Analyse échouée!" -ForegroundColor Red
    }
}

# Fonction pour tout nettoyer
function Clean-All {
    Write-Host "Nettoyage..." -ForegroundColor Yellow
    .\gradlew.bat clean
    docker system prune -f
    Write-Host "✅ Nettoyage terminé!" -ForegroundColor Green
}

# Fonction pour arrêter les conteneurs
function Stop-Containers {
    Write-Host "Arrêt des conteneurs Docker..." -ForegroundColor Yellow
    docker-compose down
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Conteneurs arrêtés!" -ForegroundColor Green
    } else {
        Write-Host "❌ Échec de l'arrêt!" -ForegroundColor Red
    }
}

# Boucle principale
do {
    Show-Menu
    $choice = Read-Host "Votre choix"

    switch ($choice) {
        '1' { Build-Project }
        '2' { Run-Tests }
        '3' { Generate-Coverage }
        '4' { Start-Application }
        '5' { Build-DockerImage }
        '6' { Start-DockerCompose }
        '7' { Run-SonarAnalysis }
        '8' { Clean-All }
        '9' { Stop-Containers }
        '0' {
            Write-Host "Au revoir! 👋" -ForegroundColor Cyan
            exit
        }
        default { Write-Host "Choix invalide!" -ForegroundColor Red }
    }

    Write-Host ""
    Write-Host "Appuyez sur une touche pour continuer..." -ForegroundColor Gray
    $null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
    Clear-Host
} while ($true)

