pipeline {
    agent any

    tools {
       go "1.27.3"
    }

    stages {
        stage('Build') {
            steps {
                dir('app') {
                    sh "go build main.go"
                }
            }
        }
    }
}