pipeline {

    agent any

    tools {
        jdk 'JDK21'
        maven 'Maven3'
    }

    triggers {
        pollSCM('H/5 * * * *')
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Compile') {
            steps {
                bat 'mvn clean compile'
            }
        }

        stage('Execute TestNG Tests') {
            steps {
                bat 'mvn verify'
            }
        }

        stage('Generate SonarQube Test Report') {
            steps {
                bat 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File convert-test-results.ps1'
            }
        }

        stage('Package Application') {
            steps {
                bat 'mvn package -DskipTests'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('LocalSonarQube') {
                    bat 'mvn org.sonarsource.scanner.maven:sonar-maven-plugin:5.9.0.7382:sonar -Dsonar.projectKey=devTestOps-assignment-pipeline'
                }
            }
        }

        stage('Quality Gate') {
            steps {
                withSonarQubeEnv('LocalSonarQube') {
                    timeout(time: 10, unit: 'MINUTES') {
                        bat 'powershell.exe -NoProfile -NonInteractive -File check-quality-gate.ps1'
                    }
                }
            }
        }
    }

    post {

        always {
            junit 'target/surefire-reports/TEST-*.xml'

        testNG(
            reportFilenamePattern:
                'target/surefire-reports/testng-results.xml'
        )
        }

        success {
            echo 'DevTestOps Pipeline Completed Successfully'
        }

        failure {
            echo 'DevTestOps Pipeline Failed'
        }
    }
}