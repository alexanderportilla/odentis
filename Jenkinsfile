pipeline {
    agent {
        label 'jenkins-agent' // Ajusta este label al que usa restaurante-smart-jenkins-agent en tu Jenkins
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
                withSonarQubeEnv('SonarQubeLocal') {
                    sh 'sonar-scanner'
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
