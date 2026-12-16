pipeline {
    agent any

    environment {
        PATH = "/usr/local/go/bin:${env.PATH}"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Test') {
            steps {
                sh '''
                    go mod tidy
                    go test ./...'
                '''
            }
        }

        stage('Build') {
            steps {
                sh 'CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o /tmp/myapp ./app'
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    pkill -f /tmp/myapp || true
                    sleep 1
                    JENKINS_NODE_COOKIE=dontKillMe nohup /tmp/myapp </dev/null >/tmp/myapp.log 2>&1 &
                    sleep 1
                    curl -s http://localhost:4444/
                '''
            }
        }
    }
}