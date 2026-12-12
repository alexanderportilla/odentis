pipeline {
    agent any

    stages {
        stage('Install dependencies') {
            steps {
                sh 'flutter pub get'
            }
        }

        stage('Analyze and test') {
            steps {
                sh 'flutter analyze'
                sh 'flutter test --coverage'
            }
        }

        stage('SonarQube analysis') {
            steps {
                withSonarQubeEnv('SonarQube') {
                    sh 'sonar-scanner'
                }
            }
        }
    }
}
