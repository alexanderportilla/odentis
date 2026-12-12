pipeline {
    agent {
        label 'flutter-agent'
    }

    environment {
        PATH = "/opt/flutter/bin:/opt/sonar-scanner/bin:${env.PATH}"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Dependencies') {
            steps {
                sh 'flutter pub get'
            }
        }

        stage('Static Analysis') {
            steps {
                sh 'flutter analyze'
            }
        }

        stage('Tests & Coverage') {
            steps {
                sh 'flutter test --coverage'
            }
        }

        stage('SonarQube Scan') {
            steps {
                withSonarQubeEnv('sonarqube-odentis') {
                    withCredentials([string(credentialsId: 'sonarqube-odentis-token', variable: 'SONAR_TOKEN')]) {
                        sh 'sonar-scanner -Dsonar.token="$SONAR_TOKEN"'
                    }
                }
            }
        }

        stage('Quality Gate') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                }
            }
        }
    }
}
